-- Устанавливаем схему
SET search_path TO service_center, public;

-- 1. Сотрудники (5 записей). Сотрудник с id=5 не будет иметь заказов.
INSERT INTO employees (full_name, position) VALUES
('Иванов Иван', 'Старший мастер'),
('Петров Петр', 'Мастер по ноутбукам'),
('Сидоров Сидор', 'Мастер по смартфонам'),
('Смирнова Анна', 'Приемщик'),
('Безработный Борис', 'Стажер'); 

-- 2. Услуги (10 записей)
INSERT INTO services (service_name, current_price) VALUES
('Замена экрана', 5000.00),
('Чистка от пыли', 1500.00),
('Замена термопасты', 1000.00),
('Установка Windows', 2000.00),
('Ремонт разъема питания', 2500.00),
('Восстановление данных', 4000.00),
('Замена аккумулятора', 3000.00),
('Прошивка BIOS', 1800.00),
('Диагностика', 500.00),
('Замена клавиатуры', 3500.00);

-- 3. Клиенты (20 записей). Клиент с id=20 не будет иметь заказов.
INSERT INTO clients (full_name, phone, email) VALUES
('Алексей Смирнов', '+79001112233', 'alex@mail.ru'),
('Мария Иванова', '+79002223344', 'maria@yandex.ru'),
('Дмитрий Козлов', '+79003334455', 'dmitry@gmail.com'),
('Елена Попова', '+79004445566', 'elena@mail.ru'),
('Сергей Соколов', '+79005556677', 'sergey@mail.ru'),
('Ольга Лебедева', '+79006667788', 'olga@yandex.ru'),
('Андрей Новиков', '+79007778899', 'andrey@gmail.com'),
('Татьяна Морозова', '+79008889900', 'tanya@mail.ru'),
('Максим Волков', '+79009990011', 'max@mail.ru'),
('Анна Соловьева', '+79011112222', 'anna@yandex.ru'),
('Игорь Васильев', '+79012223333', 'igor@gmail.com'),
('Екатерина Зайцева', '+79013334444', 'kate@mail.ru'),
('Павел Павлов', '+79014445555', 'pavel@mail.ru'),
('Наталья Семенова', '+79015556666', 'natasha@yandex.ru'),
('Роман Голубев', '+79016667777', 'roman@gmail.com'),
('Ирина Виноградова', '+79017778888', 'ira@mail.ru'),
('Владимир Богданов', '+79018889999', 'vova@mail.ru'),
('Светлана Воробьева', '+79019990000', 'sveta@yandex.ru'),
('Артем Федоров', '+79021112233', 'artem@gmail.com'),
('Клиент Без Заказов', '+79022223344', 'noorders@mail.ru');

-- 4. Устройства (30 записей). У некоторых клиентов по 2-3 устройства. У 20-го клиента нет устройств.
INSERT INTO devices (client_id, device_type, model, serial_number) VALUES
(1, 'Ноутбук', 'Lenovo IdeaPad', 'SN-LEN-001'), (1, 'Смартфон', 'Samsung A50', 'SN-SAM-001'),
(2, 'Ноутбук', 'HP Pavilion', 'SN-HP-001'), (3, 'ПК', 'Собранный', 'SN-PC-001'),
(3, 'Смартфон', 'iPhone 11', 'SN-IPH-001'), (4, 'Планшет', 'iPad Air', 'SN-IPD-001'),
(5, 'Ноутбук', 'Asus ROG', 'SN-ASU-001'), (6, 'Смартфон', 'Xiaomi Redmi', 'SN-XIA-001'),
(7, 'ПК', 'Acer', 'SN-ACE-001'), (8, 'Ноутбук', 'MacBook Pro', 'SN-MAC-001'),
(9, 'Смартфон', 'Google Pixel', 'SN-GOO-001'), (10, 'Ноутбук', 'Dell XPS', 'SN-DEL-001'),
(11, 'ПК', 'Геймерский', 'SN-PC-002'), (12, 'Смартфон', 'Huawei P30', 'SN-HUA-001'),
(13, 'Ноутбук', 'Acer Aspire', 'SN-ACE-002'), (14, 'Планшет', 'Samsung Tab', 'SN-SAM-002'),
(15, 'Смартфон', 'iPhone 13', 'SN-IPH-002'), (16, 'Ноутбук', 'MSI', 'SN-MSI-001'),
(17, 'ПК', 'Офисный', 'SN-PC-003'), (18, 'Смартфон', 'Nokia', 'SN-NOK-001'),
(19, 'Ноутбук', 'Sony VAIO', 'SN-SON-001'), (2, 'ПК', 'Старый ПК', 'SN-PC-004'),
(4, 'Ноутбук', 'Toshiba', 'SN-TOS-001'), (5, 'Планшет', 'Lenovo Tab', 'SN-LEN-002'),
(7, 'Смартфон', 'Realme', 'SN-REA-001'), (10, 'ПК', 'Сервер', 'SN-SRV-001'),
(12, 'Ноутбук', 'Fujitsu', 'SN-FUJ-001'), (15, 'ПК', 'Моноблок', 'SN-MON-001'),
(18, 'Ноутбук', 'Packard Bell', 'SN-PAC-001'), (1, 'Планшет', 'Huawei MatePad', 'SN-HUA-002');

-- 5. Заказы (50 записей). 
-- Используем generate_series для быстроты и добавим разные статусы, включая просроченные.
INSERT INTO orders (device_id, employee_id, received_date, planned_completion_date, actual_completion_date, status)
SELECT 
    (i % 30) + 1 AS device_id,  -- Привязка к устройствам 1-30
    (i % 4) + 1 AS employee_id, -- Привязка к сотрудникам 1-4 (5-й останется без заказов)
    CURRENT_DATE - (i * 2) AS received_date,
    CASE 
        WHEN i % 5 = 0 THEN NULL -- Плановая дата неизвестна
        ELSE CURRENT_DATE - (i * 2) + 3 -- Плановая дата через 3 дня
    END AS planned_completion_date,
    CASE 
        WHEN i % 3 = 0 THEN CURRENT_DATE - (i * 2) + 2 -- Фактическая дата (для завершенных)
        ELSE NULL
    END AS actual_completion_date,
    CASE 
        WHEN i % 4 = 0 THEN 'completed'
        WHEN i % 4 = 1 THEN 'accepted'
        WHEN i % 4 = 2 THEN 'in_progress'
        ELSE 'cancelled'
    END AS status
FROM generate_series(1, 50) AS i;

-- Искусственно делаем несколько заказов просроченными (плановая дата в прошлом, а статус не завершен)
UPDATE orders 
SET planned_completion_date = CURRENT_DATE - 10, status = 'in_progress' 
WHERE id IN (2, 6, 10, 14);

-- 6. Позиции заказов (100 записей).
-- На каждый заказ по 2 услуги (50 * 2 = 100).
-- Для разнообразия в некоторых заказах услуга повторяется (quantity = 2).
INSERT INTO order_items (order_id, service_id, quantity, price_at_order)
SELECT 
    o.id AS order_id,
    (o.id % 10) + 1 AS service_id,
    CASE WHEN o.id % 7 = 0 THEN 2 ELSE 1 END AS quantity, -- Иногда берем 2 штуки
    s.current_price AS price_at_order
FROM orders o
JOIN services s ON s.id = ((o.id % 10) + 1)
UNION ALL
SELECT 
    o.id AS order_id,
    ((o.id + 5) % 10) + 1 AS service_id,
    1 AS quantity,
    s.current_price AS price_at_order
FROM orders o
JOIN services s ON s.id = (((o.id + 5) % 10) + 1);