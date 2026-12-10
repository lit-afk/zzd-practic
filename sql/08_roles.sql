SET search_path TO service_center, public;

-- 1. Создаем две прикладные роли (LOGIN позволяет подключаться)
CREATE ROLE sc_operator WITH LOGIN PASSWORD 'CHANGE_ME_LOCALLY';
CREATE ROLE sc_viewer WITH LOGIN PASSWORD 'CHANGE_ME_LOCALLY';

-- 2. Даем базовые права на использование схемы
GRANT USAGE ON SCHEMA service_center TO sc_operator, sc_viewer;

-- 3. Наблюдатель (Viewer): только чтение (SELECT) всех таблиц
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_viewer;

-- 4. Оператор (Operator): чтение всех таблиц
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO sc_operator;

-- 5. Оператор: может вставлять и обновлять заказы и позиции (без DELETE и DDL)
GRANT INSERT, UPDATE ON orders, order_items TO sc_operator;

-- 6. Оператору нужны права на последовательности (чтобы генерировались ID)
GRANT USAGE ON SEQUENCE orders_id_seq, order_items_id_seq TO sc_operator;


-- ==========================================
-- ПРОВЕРКИ ПРАВ (ТЕСТЫ A10-A11)
-- Выполняйте их по очереди в DBeaver для проверки
-- ==========================================

-- Тест 1: Наблюдатель пытается удалить (Должна быть ОШИБКА)
/*
SET ROLE sc_viewer;
DELETE FROM orders WHERE id = 1; 
RESET ROLE;
*/

-- Тест 2: Оператор пытается удалить (Должна быть ОШИБКА)
/*
SET ROLE sc_operator;
DELETE FROM orders WHERE id = 1; 
RESET ROLE;
*/

-- Тест 3: Оператор меняет статус (Должно РАБОТАТЬ)
/*
SET ROLE sc_operator;
UPDATE orders SET status = 'in_progress' WHERE id = 1; 
RESET ROLE;
*/