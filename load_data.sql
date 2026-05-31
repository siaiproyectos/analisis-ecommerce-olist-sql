-- =====================================================================
-- CARGA DE DATOS: Brazilian E-Commerce (Olist)
-- =====================================================================
-- Descripción: Carga los 9 archivos CSV del dataset Olist en las tablas
-- definidas en schema.sql, usando el comando COPY de PostgreSQL (mucho
-- más rápido y robusto que un INSERT por fila o que el wizard de DBeaver).
--
-- IMPORTANTE: Antes de ejecutar, ajusta las rutas de los archivos según
-- la ubicación donde tengas los CSV en tu sistema. Usa "/" (barra normal)
-- incluso en Windows.
--
-- Dataset original: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
-- =====================================================================

-- Vaciar las tablas si tienen datos previos (descomenta si necesitas reiniciar)
-- TRUNCATE TABLE customers, sellers, products, orders, order_items,
--                order_payments, order_reviews, geolocation, product_category_translation;

-- Cargar product_category_translation (71 filas - tabla de mapeo)
COPY product_category_translation
FROM '/ruta/a/tus/csv/product_category_name_translation.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar sellers (~3.095 filas)
COPY sellers
FROM '/ruta/a/tus/csv/olist_sellers_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar products (~32.951 filas)
COPY products
FROM '/ruta/a/tus/csv/olist_products_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar customers (~99.441 filas)
COPY customers
FROM '/ruta/a/tus/csv/olist_customers_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar orders (~99.441 filas)
COPY orders
FROM '/ruta/a/tus/csv/olist_orders_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar order_items (~112.650 filas)
COPY order_items
FROM '/ruta/a/tus/csv/olist_order_items_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar order_payments (~103.886 filas)
COPY order_payments
FROM '/ruta/a/tus/csv/olist_order_payments_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar order_reviews (~99.224 filas)
COPY order_reviews
FROM '/ruta/a/tus/csv/olist_order_reviews_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Cargar geolocation (~1.000.163 filas - la más pesada, puede tardar)
COPY geolocation
FROM '/ruta/a/tus/csv/olist_geolocation_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- =====================================================================
-- VERIFICACIÓN: Conteo de filas por tabla
-- =====================================================================
-- Ejecuta este SELECT después de cargar para confirmar que todo cargó OK.
-- Los conteos esperados están en el README.

SELECT 'customers' AS "Tabla", COUNT(*) AS "Filas" FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
ORDER BY "Tabla";
