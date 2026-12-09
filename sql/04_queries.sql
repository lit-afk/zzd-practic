SET search_path TO service_center, public;

-- Q01: Получить активные заказы за заданный период с сортировкой по дате.
-- (Берем статус 'accepted' за последний месяц)
SELECT id, received_date, status 
FROM orders 
WHERE status = 'accepted' AND received_date >= CURRENT_DATE - INTERVAL '1 month'
ORDER BY received_date DESC;

-- Q02: Найти клиента или устройство по части наименования/имени (ILIKE).
SELECT 'Клиент' AS type, full_name AS name FROM clients WHERE full_name ILIKE '%Алекс%'
UNION ALL
SELECT 'Устройство' AS type, model AS name FROM devices WHERE model ILIKE '%Ноутбук%';

-- Q03: Вывести заказы с данными клиента, устройства и ответственного сотрудника (JOIN >= 3 таблиц).
SELECT o.id AS order_id, c.full_name AS client, d.model AS device, e.full_name AS employee, o.status
FROM orders o
JOIN devices d ON o.device_id = d.id
JOIN clients c ON d.client_id = c.id
LEFT JOIN employees e ON o.employee_id = e.id
LIMIT 10;

-- Q04: Вывести всех клиентов, включая тех, у кого нет заказов, с количеством заказов.
SELECT c.full_name, COUNT(o.id) AS total_orders
FROM clients c
LEFT JOIN devices d ON c.id = d.client_id
LEFT JOIN orders o ON d.id = o.device_id
GROUP BY c.id, c.full_name
ORDER BY total_orders ASC;

-- Q05: Рассчитать стоимость каждого заказа с учётом количества и цены позиций.
SELECT o.id AS order_id, SUM(oi.quantity * oi.price_at_order) AS total_cost
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id
ORDER BY total_cost DESC
LIMIT 5;

-- Q06: Найти сотрудников, обработавших не менее заданного количества завершённых заказов.
SELECT e.full_name, COUNT(o.id) AS completed_orders
FROM employees e
JOIN orders o ON e.id = o.employee_id
WHERE o.status = 'completed'
GROUP BY e.id, e.full_name
HAVING COUNT(o.id) >= 2; -- Ищем тех, у кого >= 2 завершенных

-- Q07: Найти заказы, стоимость которых превышает среднюю стоимость заказов с позициями (Подзапрос/CTE).
WITH OrderCosts AS (
    SELECT order_id, SUM(quantity * price_at_order) AS total
    FROM order_items
    GROUP BY order_id
)
SELECT * FROM OrderCosts
WHERE total > (SELECT AVG(total) FROM OrderCosts);

-- Q08: Вывести просроченные незавершённые заказы.
SELECT id, planned_completion_date, status
FROM orders
WHERE planned_completion_date < CURRENT_DATE 
  AND status NOT IN ('completed', 'cancelled');

-- Q09: Сформировать список наиболее востребованных услуг с ограничением количества строк.
SELECT s.service_name, SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN services s ON oi.service_id = s.id
GROUP BY s.id, s.service_name
ORDER BY total_sold DESC
LIMIT 3;

-- Q10: Сформировать сводку по заказам за выбранный месяц: количество по статусам и стоимость завершённых.
SELECT 
    COUNT(CASE WHEN status = 'accepted' THEN 1 END) AS accepted_count,
    COUNT(CASE WHEN status = 'in_progress' THEN 1 END) AS in_progress_count,
    COUNT(CASE WHEN status = 'completed' THEN 1 END) AS completed_count,
    COUNT(CASE WHEN status = 'cancelled' THEN 1 END) AS cancelled_count,
    SUM(CASE WHEN status = 'completed' THEN (SELECT SUM(quantity * price_at_order) FROM order_items WHERE order_id = orders.id) ELSE 0 END) AS completed_total_cost
FROM orders
WHERE received_date >= DATE_TRUNC('month', CURRENT_DATE);