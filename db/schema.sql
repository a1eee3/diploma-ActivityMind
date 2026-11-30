-- ActivityMind: деректер қоры (SQLite)
-- Іске қосу: sqlite3 diploma.db < db/schema.sql
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS recommendations;
DROP TABLE IF EXISTS ai_analyses;
DROP TABLE IF EXISTS habit_logs;
DROP TABLE IF EXISTS habits;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS activity_tags;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS activities;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id            INTEGER      PRIMARY KEY AUTOINCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at    DATE         NOT NULL
);

CREATE TABLE categories (
    id            INTEGER     PRIMARY KEY AUTOINCREMENT,
    user_id       INTEGER     NOT NULL,
    name          VARCHAR(50) NOT NULL,
    is_productive INTEGER     NOT NULL DEFAULT 1 CHECK (is_productive IN (0, 1)),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE activities (
    id            INTEGER      PRIMARY KEY AUTOINCREMENT,
    user_id       INTEGER      NOT NULL,
    category_id   INTEGER      NOT NULL,
    title         VARCHAR(150) NOT NULL,
    activity_date DATE         NOT NULL,
    duration_min  INTEGER      NOT NULL CHECK (duration_min > 0),
    FOREIGN KEY (user_id)     REFERENCES users(id)      ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE tags (
    id   INTEGER     PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- M:N байланыс: activities <-> tags
CREATE TABLE activity_tags (
    activity_id INTEGER NOT NULL,
    tag_id      INTEGER NOT NULL,
    PRIMARY KEY (activity_id, tag_id),
    FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id)      REFERENCES tags(id)       ON DELETE CASCADE
);

CREATE TABLE habits (
    id              INTEGER      PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER      NOT NULL,
    name            VARCHAR(100) NOT NULL,
    target_per_week INTEGER      NOT NULL CHECK (target_per_week BETWEEN 1 AND 7),
    created_at      DATE         NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE habit_logs (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    habit_id INTEGER NOT NULL,
    log_date DATE    NOT NULL,
    is_done  INTEGER NOT NULL DEFAULT 1 CHECK (is_done IN (0, 1)),
    UNIQUE (habit_id, log_date),
    FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE
);

CREATE TABLE tasks (
    id          INTEGER      PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER      NOT NULL,
    category_id INTEGER,
    title       VARCHAR(150) NOT NULL,
    due_date    DATE         NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'todo'
                CHECK (status IN ('todo', 'in_progress', 'done')),
    FOREIGN KEY (user_id)     REFERENCES users(id)      ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE ai_analyses (
    id                 INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id            INTEGER NOT NULL,
    period_start       DATE    NOT NULL,
    period_end         DATE    NOT NULL,
    productivity_score INTEGER NOT NULL CHECK (productivity_score BETWEEN 0 AND 100),
    summary            TEXT    NOT NULL,
    created_at         DATE    NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE recommendations (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    analysis_id INTEGER NOT NULL,
    habit_id    INTEGER,
    text        TEXT    NOT NULL,
    priority    INTEGER NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3),
    is_read     INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0, 1)),
    FOREIGN KEY (analysis_id) REFERENCES ai_analyses(id) ON DELETE CASCADE,
    FOREIGN KEY (habit_id)    REFERENCES habits(id)      ON DELETE SET NULL
);

-- ===================== ТЕСТ ЖАЗБАЛАР =====================
INSERT INTO users (full_name, email, password_hash, created_at) VALUES
('Әлижан Ғалымжанұлы', 'alizhan@example.kz', 'hash1', '2026-09-01'),
('Айгерім Сейтқызы',   'aigerim@example.kz', 'hash2', '2026-09-03'),
('Данияр Бекұлы',      'daniyar@example.kz', 'hash3', '2026-09-10'),
('Мадина Қасымова',    'madina@example.kz',  'hash4', '2026-09-15'),
('Ерлан Нұрлыбеков',   'erlan@example.kz',   'hash5', '2026-10-01');

INSERT INTO categories (user_id, name, is_productive) VALUES
(1, 'Оқу',             1),
(1, 'Әлеуметтік желі', 0),
(1, 'Спорт',           1),
(2, 'Жұмыс',           1),
(2, 'Ойын',            0);

INSERT INTO activities (user_id, category_id, title, activity_date, duration_min) VALUES
(1, 1, 'Laravel курсы',     '2026-11-24', 120),
(1, 2, 'Instagram',         '2026-11-24',  95),
(1, 3, 'Жүгіру',            '2026-11-25',  40),
(1, 1, 'Диплом жазу',       '2026-11-26', 150),
(2, 4, 'Фриланс тапсырысы', '2026-11-26', 180);

INSERT INTO tags (name) VALUES
('терең жұмыс'), ('алаңдату'), ('денсаулық'), ('міндетті'), ('демалыс');

INSERT INTO activity_tags (activity_id, tag_id) VALUES
(1, 1), (1, 4), (2, 2), (3, 3), (4, 1);

INSERT INTO habits (user_id, name, target_per_week, created_at) VALUES
(1, 'Таңертең жүгіру',                 4, '2026-10-01'),
(1, 'Күніне 2 сағат оқу',              6, '2026-10-01'),
(1, 'Түнгі 23:00-ден кейін телефонсыз', 7, '2026-10-05'),
(2, 'Су ішу',                          7, '2026-10-10'),
(3, 'Кітап оқу',                       5, '2026-10-12');

INSERT INTO habit_logs (habit_id, log_date, is_done) VALUES
(1, '2026-11-23', 1),
(1, '2026-11-24', 0),
(1, '2026-11-25', 1),
(2, '2026-11-24', 1),
(2, '2026-11-25', 1);

INSERT INTO tasks (user_id, category_id, title, due_date, status) VALUES
(1, 1, 'Қорғауға слайд дайындау',  '2026-12-05', 'in_progress'),
(1, 1, 'ER диаграмма жасау',       '2026-11-29', 'done'),
(1, 1, 'Figma прототипі',          '2026-12-06', 'todo'),
(2, 4, 'Клиентке есеп жіберу',     '2026-11-27', 'todo'),
(1, 3, 'Спортзалға абонемент алу', '2026-11-20', 'todo');

INSERT INTO ai_analyses (user_id, period_start, period_end, productivity_score, summary, created_at) VALUES
(1, '2026-11-01', '2026-11-07', 58, 'Әлеуметтік желіге көп уақыт кетті',        '2026-11-08'),
(1, '2026-11-08', '2026-11-14', 64, 'Оқу уақыты артты',                          '2026-11-15'),
(1, '2026-11-15', '2026-11-21', 71, 'Тұрақты режим қалыптасып келеді',          '2026-11-22'),
(2, '2026-11-15', '2026-11-21', 80, 'Жұмыс пен демалыс тең',                     '2026-11-22'),
(3, '2026-11-15', '2026-11-21', 49, 'Түнгі белсенділік өнімділікті төмендетеді', '2026-11-22');

INSERT INTO recommendations (analysis_id, habit_id, text, priority, is_read) VALUES
(3, 2,    'Оқуды таңертеңгі уақытқа ауыстырыңыз',                     1, 0),
(3, 3,    'Түнгі 23:00-ден кейін телефонды қолданбаңыз',               1, 0),
(3, 1,    'Жүгіруді аптасына 4 күнге жеткізіңіз',                      2, 1),
(2, NULL, 'Әлеуметтік желіге күніне 1 сағаттан артық жұмсамаңыз',      2, 1),
(4, 4,    'Су ішу еске салғышын қосыңыз',                              3, 0);
