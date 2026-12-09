SET search_path TO service_center, public;

-- D01: Создать заказ и связанные позиции услуг в одной транзакции с COMMIT.
BEGIN;
-- Создаем сам заказ
INSERT INTO orders (device_id, employee_id, received_date, status) 
VALUES (1, 1, CURRENT_DATE, 'accepted') RETURNING id AS new_order_id;
-- (Запомните ID, который вернется, например, 51. Подставьте его в следующий запрос)
-- Создаем позиции заказа (например, для заказа с id=51)
INSERT INTO order_items (order_id, service_id, quantity, price_at_order) 
VALUES (51, 1, 1, 5000.00), (51, 2, 2, 1500.00);
COMMIT;
-- Если вы выполнили это, заказ и позиции сохранились навсегда.

-- D02: Изменить статус заказа и связанные с завершением поля.
UPDATE orders 
SET status = 'completed', actual_completion_date = CURRENT_DATE 
WHERE id = 51;

-- D03: Удалить специально добавленную тестовую запись (с соблюдением целостности).
-- Сначала удаляем позиции (т.к. при создании таблицы стоит CASCADE для order_items)
DELETE FROM order_items WHERE order_id = 51;
DELETE FROM orders WHERE id = 51;

-- D04: Выполнить изменение в транзакции с ROLLBACK и подтвердить, что данные сохранились.
BEGIN;
-- Пытаемся изменить имя клиента
UPDATE clients SET full_name = 'Тестовое Имя' WHERE id = 1;
-- Проверяем (внутри транзакции имя изменилось)
SELECT full_name FROM clients WHERE id = 1;
-- Отменяем транзакцию!
ROLLBACK;
-- Проверяем (снова старое имя)
SELECT full_name FROM clients WHERE id = 1;