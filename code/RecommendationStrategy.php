<?php
// Strategy үлгісі: ұсыныс қалыптастыру алгоритмін ауыстыруға болады.

namespace App\Recommendation;

/** Strategy интерфейсі */
interface RecommendationStrategy
{
    /**
     * @param array $activities  пайдаланушының белсенділік жазбалары
     * @return array             ұсыныстар тізімі
     */
    public function generate(array $activities): array;
}

/** 1-стратегия: қарапайым ережелер бойынша */
class RuleBasedStrategy implements RecommendationStrategy
{
    public function generate(array $activities): array
    {
        // TODO: мысалы, әлеуметтік желі күніне 60 минуттан асса -> ескерту
        return [];
    }
}

/** 2-стратегия: Python ЖИ талдау модулі арқылы */
class AiStrategy implements RecommendationStrategy
{
    public function __construct(private string $aiModuleUrl) {}

    public function generate(array $activities): array
    {
        // TODO: HTTP/JSON сұрау: POST {aiModuleUrl}/analyze
        return [];
    }
}

/** Context: стратегияны пайдаланады, нақты алгоритмді білмейді */
class RecommendationService
{
    public function __construct(private RecommendationStrategy $strategy) {}

    public function setStrategy(RecommendationStrategy $strategy): void
    {
        $this->strategy = $strategy;
    }

    public function getRecommendations(array $activities): array
    {
        return $this->strategy->generate($activities);
    }
}
