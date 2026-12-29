<?php

namespace Tests\Functional\Contexts;

use App\Models\Chunk;
use App\Models\Collection;
use App\Models\File;
use Behat\Behat\Context\Context;
use Behat\Step\Given;
use Illuminate\Support\Facades\Auth;
use Tests\Functional\Support\Variables;

final class FileContext implements Context
{
    #[Given('a collection exists')]
    public function createCollection(): void
    {
        $this->storeCollection(Collection::factory()->create());
    }

    #[Given('a collection named :name exists')]
    public function createNamedCollection(string $name): void
    {
        $this->storeCollection(Collection::factory()->create(['name' => $name]));
    }

    #[Given('a deleted collection exists')]
    public function createDeletedCollection(): void
    {
        $this->storeCollection(Collection::factory()->deleted()->create());
    }

    #[Given('a private collection exists for the current user')]
    public function createPrivateCollection(): void
    {
        $this->storeCollection(Collection::factory()->private()->create());
    }

    #[Given(':count files exist in the collection')]
    public function createFiles(string $count): void
    {
        $collection = Collection::findOrFail(Variables::get('collection_id'));

        File::factory((int) $count)
            ->forCollection($collection)
            ->create(['created_by' => Auth::id()]);
    }

    #[Given(':count deleted files exist in the collection')]
    public function createDeletedFiles(string $count): void
    {
        $collection = Collection::findOrFail(Variables::get('collection_id'));

        File::factory((int) $count)
            ->forCollection($collection)
            ->deleted()
            ->create(['created_by' => Auth::id()]);
    }

    #[Given(':count embedded files exist in the collection')]
    public function createEmbeddedFiles(string $count): void
    {
        $collection = Collection::findOrFail(Variables::get('collection_id'));

        File::factory((int) $count)
            ->forCollection($collection)
            ->embedded()
            ->create(['created_by' => Auth::id()]);
    }

    #[Given('a file exists in the collection with name :name, extension :extension and size :size')]
    public function createFileWithDetails(string $name, string $extension, string $size): void
    {
        $collection = Collection::findOrFail(Variables::get('collection_id'));

        $file = File::factory()
            ->forCollection($collection)
            ->create([
                'name_normalized' => $name,
                'extension' => $extension,
                'size' => (int) $size,
                'created_by' => Auth::id(),
            ]);

        Variables::set('file_id', $file->id);
    }

    #[Given('the collection has a file')]
    public function createFileInCollection(): void
    {
        $collection = Collection::findOrFail(Variables::get('collection_id'));
        $file = File::factory()
            ->forCollection($collection)
            ->create(['created_by' => Auth::id()]);

        Variables::set('file_id', $file->id);
    }

    #[Given('a chunk exists in the file with text :text')]
    public function createChunk(string $text): void
    {
        $file = File::findOrFail(Variables::get('file_id'));
        $chunk = Chunk::factory()->forFile($file)->create([
            'text' => $text,
            'created_by' => Auth::id(),
        ]);

        Variables::set('chunk_id', $chunk->id);
    }

    #[Given('a chunk exists in the file with page :page and text :text')]
    public function createChunkWithPage(string $page, string $text): void
    {
        $file = File::findOrFail(Variables::get('file_id'));
        $chunk = Chunk::factory()->forFile($file)->create([
            'page' => (int) $page,
            'text' => $text,
            'created_by' => Auth::id(),
        ]);

        Variables::set('chunk_id', $chunk->id);
    }

    #[Given('I remember the collection id as :name')]
    public function rememberCollectionId(string $name): void
    {
        Variables::set($name, Variables::get('collection_id'));
    }

    #[Given('I remember the last chunk id as :name')]
    public function rememberChunkId(string $name): void
    {
        Variables::set($name, Variables::get('chunk_id'));
    }

    private function storeCollection(Collection $collection): void
    {
        Variables::set('collection_id', $collection->id);
        Variables::set('collection_name', $collection->name);
    }
}
