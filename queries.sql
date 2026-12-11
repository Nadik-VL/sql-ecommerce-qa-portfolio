-- База данных E-Commerce: таблицы users, orders, order_items, products

-- 1. Проверка целостности: поиск "висячих" заказов без существующего пользователя (LEFT JOIN)
SELECT o.order_id, o.user_id, o.created_at
FROM orders o
LEFT JOIN users u ON o.user_id = u.user_id
WHERE u.user_id IS NULL;

-- 2. Поиск дубликатов email при регистрации пользователей (GROUP BY + HAVING)
SELECT email, COUNT(*) AS duplicates_count
FROM users
GROUP BY email
HAVING COUNT(*) > 1;

-- 3. Сверка итоговой суммы заказа с реальной стоимостью позиций в корзине (Агрегация + JOIN)
SELECT 
    o.order_id,
    o.total_amount AS recorded_total,
    SUM(oi.quantity * oi.unit_price) AS calculated_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> SUM(oi.quantity * oi.unit_price);

-- 4. Поиск пользователей, которые зарегистрировались, но не сделали ни одного заказа за последние 30 дней
SELECT u.user_id, u.email, u.created_at
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
WHERE o.order_id IS NULL
  AND u.created_at >= CURRENT_DATE - INTERVAL '30 days';

-- 5. Топ-3 самых продаваемых товара по выручке с помощью оконной функции (DENSE_RANK)
SELECT product_id, total_revenue, sales_rank
FROM (
    SELECT 
        product_id,
        SUM(quantity * unit_price) AS total_revenue,
        DENSE_RANK() OVER (ORDER BY SUM(quantity * unit_price) DESC) AS sales_rank
    FROM order_items
    GROUP BY product_id
) ranked_products
WHERE sales_rank <= 3;

-- 6. Валидация бизнес-логики: поиск товаров с отрицательным остатком или нулевой ценой
SELECT product_id, title, price, stock_quantity
FROM products
WHERE price <= 0 OR stock_quantity < 0;
