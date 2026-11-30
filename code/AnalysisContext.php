<?php

namespace App\Analysis;

// AnalysisController осы класты қолданады; нақты алгоритм сырттан беріледі
class AnalysisContext
{
    public function __construct(private AnalysisStrategy $strategy) {}

    public function setStrategy(AnalysisStrategy $strategy): void
    {
        $this->strategy = $strategy;
    }

    public function run(array $activities): array
    {
        return $this->strategy->analyze($activities);
    }
}
