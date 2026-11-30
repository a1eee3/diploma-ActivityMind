<?php

namespace App\Analysis;

use Illuminate\Support\Facades\Http;

// Python ЖИ модуліне HTTP/JSON сұрау жіберіп талдайды (жазбалар жеткілікті болғанда)
class AiAnalysisStrategy implements AnalysisStrategy
{
    public function analyze(array $activities): array
    {
        $response = Http::timeout(10)->post(config('services.ai.url') . '/analyze', [
            'activities' => $activities,
        ]);

        return $response->successful() ? $response->json('recommendations') : [];
    }
}
