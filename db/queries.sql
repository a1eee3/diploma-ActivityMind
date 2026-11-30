-- ActivityMind: негізгі сұраулар (SQLite)
-- Іске қосу: sqlite3 diploma.db < db/queries.sql

-- Прецедент: Белсенділік статистикасы мен графиктерін көру
-- (категория бойынша жұмсалған уақыт, JOIN + GROUP BY)
SELECT c.name AS category, SUM(a.duration_min) AS total_min
FROM activities a
JOIN categories c ON c.id = a.category_id
WHERE a.user_id = 1
  AND a.activity_date BETWEEN '2026-11-24' AND '2026-11-30'
GROUP BY c.name
ORDER BY total_min DESC;

-- Прецедент: Әдеттерді қадағалау (әр әдеттің орындалу саны, JOIN + GROUP BY)
SELECT h.name, h.target_per_week, COUNT(l.id) AS done_count
FROM habits h
LEFT JOIN habit_logs l ON l.habit_id = h.id AND l.is_done = 1
WHERE h.user_id = 1
GROUP BY h.id, h.name, h.target_per_week;

-- Прецедент: Тапсырмаларды қадағалау (мерзімі өткен орындалмаған тапсырмалар)
SELECT id, title, due_date, status
FROM tasks
WHERE user_id = 1
  AND status <> 'done'
  AND due_date < '2026-11-30'
ORDER BY due_date;

-- Прецедент: Жеке ұсыныстар алу (соңғы ЖИ талдауының ұсыныстары, JOIN)
SELECT r.text, r.priority, an.productivity_score
FROM recommendations r
JOIN ai_analyses an ON an.id = r.analysis_id
WHERE an.user_id = 1
  AND an.id = (SELECT MAX(id) FROM ai_analyses WHERE user_id = 1)
ORDER BY r.priority;

-- Прецедент: Белсенділікті тег бойынша талдау (M:N кесте арқылы JOIN)
SELECT t.name AS tag, a.title, a.duration_min
FROM activity_tags atg
JOIN activities a ON a.id = atg.activity_id
JOIN tags t       ON t.id = atg.tag_id
WHERE a.user_id = 1
ORDER BY t.name;

-- Прецедент: Өнімділік динамикасын көру (орташа балл, GROUP BY)
SELECT user_id, ROUND(AVG(productivity_score), 1) AS avg_score, COUNT(*) AS analyses_count
FROM ai_analyses
GROUP BY user_id
ORDER BY avg_score DESC;
