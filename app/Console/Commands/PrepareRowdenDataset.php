<?php

namespace App\Console\Commands;

use App\AgentSquad\Assistants\ChunkAssistant;
use App\AgentSquad\Vectors\FileVectorStore;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\File;

class PrepareRowdenDataset extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'rowden:prepare {input} {output}';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Convert https://huggingface.co/datasets/Rowden/CybersecurityQAA to a list of chunks.';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $in = $this->argument('input');
        $out = $this->argument('output');

        if (file_exists($in) && is_dir($out)) {

            $vectors = new FileVectorStore($out);

            collect(json_decode(File::get($in), true))
                ->map(fn(array $item) => $item['vars'])
                ->filter(fn(array $item) => $item['reviewed_by_human'] === 'TRUE' && $item['reviewed_by_expert'] === 'TRUE')
                ->each(function (array $item) use ($vectors): void {
                    $question = $item['question'];
                    $answer = $item['answer'];
                    $source = $item['sourceURL'];
                    $vector = ChunkAssistant::use()
                        ->withChunk($question)
                        ->vector([
                            'answer' => $answer,
                            'source' => $source,
                        ]);
                    $vectors->addVector($vector);
                });

            cywise_pack_files($out, '*.vectors', "rowden_cybersecurityqaa");
        }
    }
}
