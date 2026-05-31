-- =====================================================================
-- ESQUEMA DE BASE DE DATOS: Brazilian E-Commerce (Olist)
-- =====================================================================
-- Descripción: Estructura de tablas para el análisis del dataset público
-- de e-commerce brasileño Olist (~100.000 órdenes entre 2016 y 2018).
-- Motor: PostgreSQL 14+
-- Autor: Sebastián Alarcón
-- =====================================================================

-- Tabla: customers
-- Información de los clientes que realizaron compras.
CREATE TABLE customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);

-- Tabla: geolocation
-- Coordenadas geográficas asociadas a códigos postales (zip code).
CREATE TABLE geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat NUMERIC,
    geolocation_lng NUMERIC,
    geolocation_city TEXT,
    geolocation_state TEXT
);

-- Tabla: sellers
-- Información de los vendedores registrados en la plataforma.
CREATE TABLE sellers (
    seller_id TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);

-- Tabla: products
-- Catálogo de productos con sus características físicas y categoría.
CREATE TABLE products (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_name_lenght NUMERIC,
    product_description_lenght NUMERIC,
    product_photos_qty NUMERIC,
    product_weight_g NUMERIC,
    product_length_cm NUMERIC,
    product_height_cm NUMERIC,
    product_width_cm NUMERIC
);

-- Tabla: orders
-- Órdenes/pedidos realizados, con sus estados y timestamps clave.
CREATE TABLE orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

-- Tabla: order_items
-- Detalle de los ítems dentro de cada orden (una orden puede tener varios).
CREATE TABLE order_items (
    order_id TEXT,
    order_item_id INTEGER,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TIMESTAMP,
    price NUMERIC,
    freight_value NUMERIC
);

-- Tabla: order_payments
-- Información de pagos por orden (tipo, cuotas, valor).
CREATE TABLE order_payments (
    order_id TEXT,
    payment_sequential INTEGER,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value NUMERIC
);

-- Tabla: order_reviews
-- Reseñas y calificaciones dejadas por los clientes.
CREATE TABLE order_reviews (
    review_id TEXT,
    order_id TEXT,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- Tabla: product_category_translation
-- Traducción de los nombres de categorías de portugués a inglés.
CREATE TABLE product_category_translation (
    product_category_name TEXT,
    product_category_name_english TEXT
);
