SET search_path TO service_center, public;

-- Генерируем 10 000 заказов (с id с 51 по 10050)
INSERT INTO orders (device_id, employee_id, received_date, planned_completion_date, actual_completion_date, status)
SELECT 
    (i % 30) + 1, 
    (i % 4) + 1, 
    CURRENT_DATE - (i % 365), -- Разные даты за последний год
    CURRENT_DATE - (i % 365) + 7, 
    CASE WHEN i % 3 = 0 THEN CURRENT_DATE - (i % 365) + 5 ELSE NULL END,
    CASE 
        WHEN i % 4 = 0 THEN 'completed'
        WHEN i % 4 = 1 THEN 'accepted'
        WHEN i % 4 = 2 THEN 'in_progress'
        ELSE 'cancelled'
    END
FROM generate_series(1, 10000) AS i;

-- Генерируем позиции для этих новых заказов (по одной на каждый заказ)
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT 
    o.id, 
    (o.id % 10) + 1, 
    1, 
    s.current_price
FROM orders o
JOIN services s ON s.id = ((o.id % 10) + 1)
WHERE o.id > 50;