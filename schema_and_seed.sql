-- Создание таблиц E-Commerce (PostgreSQL)
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL
);

-- Наполнение тестовыми данными (включая дефекты для проверки автозапросами)
INSERT INTO users (user_id, email, created_at) VALUES
(1, 'emily@example.com', CURRENT_DATE - INTERVAL '40 days'),
(2, 'michael@example.com', CURRENT_DATE - INTERVAL '10 days'),
(3, 'emily@example.com', CURRENT_DATE - INTERVAL '5 days'), -- Баг для запроса №2: дубликат email
(4, 'new_user@example.com', CURRENT_DATE - INTERVAL '2 days'); -- Для запроса №4: новый без заказов

INSERT INTO products (product_id, title, price, stock_quantity) VALUES
(101, 'iPhone 15', 999.00, 15),
(102, 'AirPods Pro', 249.00, 30),
(103, 'MacBook Air', 1299.00, 5),
(104, 'Broken Cable', 0.00, -3); -- Баг для запроса №6: нулевая цена и отрицательный остаток

INSERT INTO orders (order_id, user_id, total_amount, created_at) VALUES
(501, 1, 1248.00, CURRENT_DATE - INTERVAL '20 days'), -- Корректная сумма (999 + 249)
(502, 2, 500.00, CURRENT_DATE - INTERVAL '5 days'),   -- Баг для запроса №3: в чеке 500, по факту 249
(503, 999, 1299.00, CURRENT_DATE - INTERVAL '1 day'); -- Баг для запроса №1: несуществующий user_id 999

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(501, 101, 1, 999.00),
(501, 102, 1, 249.00),
(502, 102, 1, 249.00),
(503, 103, 1, 1299.00);
