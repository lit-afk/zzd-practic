SET search_path TO service_center, public;

-- I01: Индекс для внешнего ключа (ускоряет JOIN)
-- Применяется в Запросе 2 (соединение orders и devices)
CREATE INDEX idx_orders_device_id ON orders(device_id);

-- I02: Индекс для поля, используемого в условии поиска по дате
-- Применяется в Запросе 1 (поиск по received_date)
CREATE INDEX idx_orders_received_date ON orders(received_date);

-- I03: Составной индекс (фильтрация по статусу + сортировка по дате)
-- Идеально для Запроса 1 (WHERE status... ORDER BY received_date)
CREATE INDEX idx_orders_status_date ON orders(status, received_date);

-- Обновляем статистику для планировщика
ANALYZE;
