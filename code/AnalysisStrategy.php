<?php

namespace App\Analysis;

// Strategy паттерні: талдау алгоритмінің ортақ интерфейсі
interface AnalysisStrategy
{
    /**
     * @param array $activities пайдаланушы белсенділіктері
     * @return array ұсыныстар тізімі: [['type' => ..., 'text' => ...], ...]
     */
    public function analyze(array $activities): array;
}
