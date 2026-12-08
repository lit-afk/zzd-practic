# Словарь данных

## 1. Таблица `clients` (Клиенты)
* **id** (SERIAL, PK): Уникальный идентификатор.
* **full_name** (VARCHAR, NOT NULL): ФИО.
* **phone** (VARCHAR, UNIQUE, NOT NULL): Телефон.
* **email** (VARCHAR, UNIQUE): Почта.
* **created_at** (TIMESTAMP): Дата регистрации.

## 2. Таблица `devices` (Устройства)
* **id** (SERIAL, PK): Идентификатор.
* **client_id** (INT, FK -> clients.id, NOT NULL): Владелец.
* **device_type** (VARCHAR, NOT NULL): Тип (ноутбук и т.д.).
* **model** (VARCHAR, NOT NULL): Модель.
* **serial_number** (VARCHAR, UNIQUE): Серийный номер.

## 3. Таблица `employees` (Сотрудники)
* **id** (SERIAL, PK): Идентификатор.
* **full_name** (VARCHAR, NOT NULL): ФИО.
* **position** (VARCHAR, NOT NULL): Должность.

## 4. Таблица `services` (Услуги)
* **id** (SERIAL, PK): Идентификатор.
* **service_name** (VARCHAR, NOT NULL): Название.
* **current_price** (NUMERIC, NOT NULL, CHECK >= 0): Цена.

## 5. Таблица `orders` (Заказы)
* **id** (SERIAL, PK): Идентификатор.
* **device_id** (INT, FK -> devices.id, NOT NULL): Устройство.
* **employee_id** (INT, FK -> employees.id): Ответственный.
* **received_date** (DATE, NOT NULL): Дата приема.
* **planned_completion_date** (DATE): Плановая дата.
* **actual_completion_date** (DATE): Факт дата.
* **status** (VARCHAR, NOT NULL, CHECK IN (...)): Статус заказа.

## 6. Таблица `order_items` (Позиции заказов)
* **id** (SERIAL, PK): Идентификатор.
* **order_id** (INT, FK -> orders.id, NOT NULL): Заказ.
* **service_id** (INT, FK -> services.id, NOT NULL): Услуга.
* **quantity** (INT, NOT NULL, CHECK > 0): Количество.
* **price_at_order** (NUMERIC, NOT NULL, CHECK >= 0): Цена на момент заказа.