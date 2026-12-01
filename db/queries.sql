-- Состояние этапов и полнота двух демонстрационных брифов.
SELECT id, order_id, status FROM stages ORDER BY id;
SELECT id, audience, budget, deadline FROM orders ORDER BY id;

-- Для S1 две обязательные задачи используют один материал M1. Берём версию V2.
SELECT DISTINCT ON (m.id) m.id AS material_id, v.id AS latest_version, v.review_status
FROM tasks t
JOIN task_materials tm ON tm.task_id = t.id
JOIN materials m ON m.id = tm.material_id
LEFT JOIN material_versions v ON v.material_id = m.id
WHERE t.stage_id = 'S1' AND t.required
ORDER BY m.id, v.number DESC;

-- Три препятствия для S2 видны по состояниям T3, V3 и CM2.
SELECT t.id AS task_id, t.status, v.id AS version_id, v.review_status, c.id AS open_comment
FROM tasks t
JOIN task_materials tm ON tm.task_id = t.id
LEFT JOIN LATERAL (
    SELECT id, review_status FROM material_versions
    WHERE material_id = tm.material_id ORDER BY number DESC LIMIT 1
) v ON true
LEFT JOIN comments c ON c.version_id = v.id AND c.status = 'open'
WHERE t.stage_id = 'S2' AND t.required;

-- На контрольную дату ожидаются T5 (2 дня), T3 (1 день).
SELECT t.id, s.order_id, DATE '2026-10-31' - t.deadline AS days_overdue
FROM tasks t JOIN stages s ON s.id = t.stage_id JOIN orders o ON o.id = s.order_id
WHERE t.status IN ('todo', 'in_progress') AND o.status NOT IN ('completed','cancelled')
  AND t.deadline < DATE '2026-10-31'
ORDER BY t.deadline, t.id;
