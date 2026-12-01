BEGIN;

INSERT INTO clients (id, name, contact) VALUES
    ('C1', 'Музей «Город»', 'office@museum.example'),
    ('C2', 'Бренд «Сфера»', 'office@sfera.example');

INSERT INTO orders (id, client_id, title, goal, audience, format, contact, budget, deadline, status) VALUES
    ('O1', 'C1', 'Интерактивная инсталляция «История города»', 'Познакомить посетителей с историей района', 'Посетители музея от 12 лет', 'Интерактивная инсталляция', 'curator@museum.example', 350000, '2026-11-03', 'in_progress'),
    ('O2', 'C2', 'Виртуальный шоурум новой коллекции', 'Презентовать новую коллекцию', NULL, 'Виртуальный шоурум', 'marketing@sfera.example', 180000, NULL, 'new');

INSERT INTO employees (id, name, specialty) VALUES
    ('E1', 'Анна Орлова', 'Дизайн'),
    ('E2', 'Илья Соколов', 'Разработка'),
    ('E3', 'Олег Миронов', 'Управление проектами');

INSERT INTO order_members (order_id, employee_id, project_role) VALUES
    ('O1', 'E1', 'Дизайнер'),
    ('O1', 'E2', 'Разработчик'),
    ('O1', 'E3', 'Менеджер'),
    ('O2', 'E1', 'Дизайнер'),
    ('O2', 'E3', 'Менеджер');

INSERT INTO stages (id, order_id, name, status) VALUES
    ('S1', 'O1', 'Подготовка концепции', 'in_progress'),
    ('S2', 'O1', 'Производство инсталляции', 'in_progress'),
    ('S3', 'O2', 'Уточнение брифа', 'planned');

INSERT INTO materials (id, stage_id, name) VALUES
    ('M1', 'S1', 'Презентация концепции'),
    ('M2', 'S2', 'Интерактивный прототип'),
    ('M3', 'S3', 'Уточнённый бриф');

INSERT INTO material_versions (id, material_id, number, url, review_status) VALUES
    ('V1', 'M1', 1, 'https://files.example/concept-v1.pdf', 'passed'),
    ('V2', 'M1', 2, 'https://files.example/concept-v2.pdf', 'passed'),
    ('V3', 'M2', 1, 'https://files.example/prototype-v1.zip', 'failed');

INSERT INTO comments (id, version_id, text, status) VALUES
    ('CM1', 'V1', 'Уточнить цветовую палитру', 'resolved'),
    ('CM2', 'V3', 'Кнопка запуска не реагирует на нажатие', 'open');

INSERT INTO tasks (id, stage_id, employee_id, title, deadline, status, required, comment_id) VALUES
    ('T1', 'S1', 'E1', 'Подготовить концепцию', '2026-10-25', 'done', TRUE, NULL),
    ('T2', 'S1', 'E2', 'Оценить техническую реализуемость', '2026-10-26', 'done', TRUE, NULL),
    ('T3', 'S2', 'E2', 'Исправить интерактивный прототип', '2026-10-30', 'in_progress', TRUE, 'CM2'),
    ('T4', 'S2', 'E1', 'Подготовить дополнительную анимацию', '2026-10-31', 'todo', FALSE, NULL),
    ('T5', 'S3', 'E3', 'Уточнить аудиторию и срок', '2026-10-29', 'todo', TRUE, NULL);

INSERT INTO task_materials (task_id, material_id) VALUES
    ('T1', 'M1'),
    ('T2', 'M1'),
    ('T3', 'M2'),
    ('T5', 'M3');

INSERT INTO approvals (id, version_id, decision, decided_on) VALUES
    ('A1', 'V1', 'changes_requested', '2026-10-24');

COMMIT;
