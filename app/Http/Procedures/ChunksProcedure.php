<?php

namespace App\Http\Procedures;

use App\Http\Requests\JsonRpcRequest;
use App\Models\Chunk;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Sajya\Server\Attributes\RpcMethod;
use Sajya\Server\Procedure;

class ChunksProcedure extends Procedure
{
    public static string $name = 'chunks';

    #[RpcMethod(
        description: "Delete a single chunk.",
        params: [
            'chunk_id' => 'The chunk id.',
        ],
        result: [
            "msg" => "A success message.",
        ]
    )]
    public function delete(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'chunk_id' => 'required|integer|exists:cb_chunks,id',
        ]);

        /** @var User $user */
        $user = $request->user();
        /** @var Chunk $chunk */
        $chunk = $this->accessibleChunksQuery($user)
            ->where('cb_chunks.id', '=', $params['chunk_id'])
            ->first();

        if (!isset($chunk)) {
            throw new \Exception("The chunk cannot be found.");
        }

        $chunk->is_deleted = true;
        $chunk->save();

        return [
            "msg" => "Your chunk will be deleted soon!"
        ];
    }

    #[RpcMethod(
        description: "Update an existing chunk.",
        params: [
            'chunk_id' => 'The chunk id.',
            'value' => 'The new chunk value.',
        ],
        result: [
            "msg" => "A success message.",
        ]
    )]
    public function update(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'chunk_id' => 'required|integer|exists:cb_chunks,id',
            'value' => 'required|string|min:0|max:5000',
        ]);

        /** @var User $user */
        $user = $request->user();
        /** @var Chunk $chunk */
        $chunk = $this->accessibleChunksQuery($user)
            ->where('cb_chunks.id', '=', $params['chunk_id'])
            ->first();

        if (!isset($chunk)) {
            throw new \Exception("The chunk cannot be found.");
        }

        // Remove index entries and vectors
        $chunk->unsearchable();
        $chunk->vectors()->delete();

        // Update chunk
        $chunk->text = $params['value'];
        $chunk->is_embedded = false;
        $chunk->is_deleted = false;
        $chunk->save();

        return [
            "msg" => "Your chunk will be updated soon!"
        ];
    }

    #[RpcMethod(
        description: "List all chunks visible to the current tenant user.",
        params: [
            'page' => 'The page number (optional, default 1).',
            'page_size' => 'The page size (optional, default 25).',
            'collection' => 'The collection name (optional).',
            'file' => 'The file name (optional).',
        ],
        result: [
            "page" => "The current page number.",
            "page_size" => "The page size.",
            "nb_pages" => "The total number of pages.",
            "collection" => 'The collection name (if any).',
            "file" => 'The file name (if any).',
            "chunks" => "A list of chunks.",
        ]
    )]
    public function list(JsonRpcRequest $request): array
    {
        $params = $request->validate([
            'page' => ['nullable', 'integer', 'min:1'],
            'page_size' => ['nullable', 'integer', 'min:1', 'max:100'],
            'collection' => ['nullable', 'string', 'min:1', 'max:100'],
            'file' => ['nullable', 'string', 'min:1', 'max:100'],
        ]);
        $page = $params['page'] ?? 1;
        $pageSize = $params['page_size'] ?? 25;
        $collection = $params['collection'] ?? null;
        $file = $params['file'] ?? null;

        /** @var User $user */
        $user = $request->user();
        $query = $this->accessibleChunksQuery($user);

        if (!empty($collection)) {
            $query->where('cb_collections.name', $collection);
        }
        if (!empty($file)) {
            $query->where('cb_files.name_normalized', $file);
        }

        $nbPages = (int) ceil((clone $query)->count() / $pageSize);
        $chunks = $query
            ->orderBy('cb_collections.name')
            ->orderBy('cb_files.name')
            ->orderBy('cb_chunks.page')
            ->orderBy('cb_chunks.id')
            ->forPage($page <= 0 ? 1 : $page, $pageSize <= 0 ? 25 : $pageSize)
            ->get();

        return [
            "page" => $page,
            "page_size" => $pageSize,
            "nb_pages" => $nbPages,
            "collection" => $collection,
            "file" => $file,
            "chunks" => $chunks,
        ];
    }

    private function accessibleChunksQuery(User $user): Builder
    {
        return Chunk::query()
            ->select('cb_chunks.*')
            ->join('cb_collections', 'cb_collections.id', 'cb_chunks.collection_id')
            ->join('cb_files', 'cb_files.id', 'cb_chunks.file_id')
            ->where('cb_chunks.is_deleted', false)
            ->where('cb_collections.is_deleted', false)
            ->where(function (Builder $query) use ($user): void {
                $query->where('cb_collections.name', "privcol{$user->id}")
                    ->orWhere('cb_collections.name', 'not like', "privcol%");
            });
    }
}
