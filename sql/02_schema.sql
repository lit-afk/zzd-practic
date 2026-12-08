-- Создание пользовательской схемы
CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

-- 1. Клиенты
CREATE TABLE clients (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Устройства
CREATE TABLE devices (
    id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    device_type VARCHAR(50) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(50) UNIQUE
);

-- 3. Сотрудники
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL
);

-- 4. Услуги
CREATE TABLE services (
    id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    current_price NUMERIC(10,2) NOT NULL,
    CONSTRAINT chk_service_price CHECK (current_price >= 0)
);

-- 5. Заказы
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    device_id INT NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    employee_id INT REFERENCES employees(id) ON DELETE SET NULL,
    received_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_completion_date DATE,
    actual_completion_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'accepted',
    
    CONSTRAINT chk_order_status CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    CONSTRAINT chk_planned_date CHECK (planned_completion_date >= received_date),
    CONSTRAINT chk_actual_date CHECK (actual_completion_date >= received_date)
);

-- 6. Позиции заказов (Связь M:N)
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    service_id INT NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
    quantity INT NOT NULL,
    price_at_order NUMERIC(10,2) NOT NULL,
    
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_price_at_order CHECK (price_at_order >= 0)
);