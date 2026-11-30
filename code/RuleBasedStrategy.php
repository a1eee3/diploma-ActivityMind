<?php

namespace App\Analysis;

// Қарапайым ережелер арқылы талдау: ЖИ модулі қолжетімсіз болғанда резерв
class RuleBasedStrategy implements AnalysisStrategy
{
    public function analyze(array $activities): array
    {
        $total = array_sum(array_column($activities, 'duration_min'));
        $unproductive = 0;
        foreach ($activities as $a) {
            if (!$a['is_productive']) {
                $unproductive += $a['duration_min'];
            }
        }

        $result = [];
        if ($total > 0 && $unproductive / $total > 0.3) {
            $result[] = [
                'type' => 'time_limit',
                'text' => 'Өнімсіз әрекеттерге кететін уақыт 30%-дан асты, оны азайтыңыз.',
            ];
        }
        return $result;
    }
}
