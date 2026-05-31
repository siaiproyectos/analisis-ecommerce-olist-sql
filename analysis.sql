-- =====================================================================
-- ANÁLISIS DE DATOS: Brazilian E-Commerce (Olist)
-- =====================================================================
-- Descripción: Conjunto de 8 consultas SQL que responden preguntas
-- clave de negocio sobre el dataset Olist. Cada consulta está pensada
-- para entregar información directamente accionable.
--
-- Técnicas aplicadas:
--   - Agregaciones (SUM, AVG, COUNT)
--   - JOINs entre múltiples tablas
--   - CTEs (Common Table Expressions)
--   - Funciones de ventana (Window Functions)
--   - Expresiones CASE para categorización
--   - Manejo de fechas y timestamps
--
-- Autor: Sebastián Alarcón
-- =====================================================================


-- =====================================================================
-- Q1: Top 10 categorías por revenue y volumen de ventas
-- =====================================================================
-- Pregunta de negocio: ¿Qué categorías generan más ingresos? ¿Cuáles
-- venden más unidades? ¿El ticket promedio es alto o bajo en cada una?
-- Útil para: estrategia comercial, decisiones de inventario y marketing.

SELECT
    COALESCE(pct.product_category_name_english, p.product_category_name, 'sin_categoria') AS categoria_en,
    CASE COALESCE(pct.product_category_name_english, p.product_category_name, 'sin_categoria')
        WHEN 'health_beauty' THEN 'Salud y belleza'
        WHEN 'watches_gifts' THEN 'Relojes y regalos'
        WHEN 'bed_bath_table' THEN 'Cama, baño y mesa'
        WHEN 'sports_leisure' THEN 'Deportes y ocio'
        WHEN 'computers_accessories' THEN 'Computadores y accesorios'
        WHEN 'furniture_decor' THEN 'Muebles y decoración'
        WHEN 'cool_stuff' THEN 'Productos novedosos'
        WHEN 'housewares' THEN 'Artículos para el hogar'
        WHEN 'auto' THEN 'Automotriz'
        WHEN 'garden_tools' THEN 'Herramientas de jardín'
        WHEN 'toys' THEN 'Juguetes'
        WHEN 'baby' THEN 'Bebés'
        WHEN 'perfumery' THEN 'Perfumería'
        WHEN 'telephony' THEN 'Telefonía'
        WHEN 'electronics' THEN 'Electrónica'
        WHEN 'fashion_bags_accessories' THEN 'Moda: bolsos y accesorios'
        WHEN 'office_furniture' THEN 'Muebles de oficina'
        WHEN 'stationery' THEN 'Papelería'
        WHEN 'pet_shop' THEN 'Mascotas'
        WHEN 'consoles_games' THEN 'Consolas y videojuegos'
        ELSE COALESCE(pct.product_category_name_english, p.product_category_name, 'sin_categoria')
    END AS categoria_es,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS items_vendidos,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue_total,
    ROUND(AVG(oi.price)::numeric, 2) AS precio_promedio
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN product_category_translation pct
    ON p.product_category_name = pct.product_category_name
GROUP BY
    COALESCE(pct.product_category_name_english, p.product_category_name, 'sin_categoria')
ORDER BY revenue_total DESC
LIMIT 10;


-- =====================================================================
-- Q2: Evolución mensual de ventas, pedidos y ticket promedio
-- =====================================================================
-- Pregunta de negocio: ¿Cómo crecen las ventas mes a mes? ¿Hay
-- estacionalidad? ¿El ticket promedio sube o baja con el tiempo?
-- Útil para: detectar tendencias, planificar campañas, proyectar revenue.

SELECT
    TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS mes,
    COUNT(DISTINCT o.order_id) AS pedidos,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue,
    ROUND(AVG(oi.price)::numeric, 2) AS ticket_promedio
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM')
ORDER BY mes;


-- =====================================================================
-- Q3: Análisis de métodos de pago
-- =====================================================================
-- Pregunta de negocio: ¿Qué método de pago prefieren los clientes?
-- ¿Cuál genera mayor ticket promedio? ¿Qué porcentaje representa cada uno?
-- Útil para: negociaciones con pasarelas de pago, definir descuentos
-- por método, identificar oportunidades de optimización.

SELECT
    payment_type AS metodo_pago_raw,
    CASE payment_type
        WHEN 'credit_card' THEN 'Tarjeta de crédito'
        WHEN 'boleto' THEN 'Boleto bancario'
        WHEN 'voucher' THEN 'Vale'
        WHEN 'debit_card' THEN 'Tarjeta de débito'
        WHEN 'not_defined' THEN 'No definido'
        ELSE payment_type
    END AS metodo_pago,
    COUNT(*) AS cantidad_pagos,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS porcentaje,
    ROUND(AVG(payment_value)::numeric, 2) AS ticket_promedio,
    ROUND(SUM(payment_value)::numeric, 2) AS volumen_total
FROM order_payments
GROUP BY payment_type
ORDER BY cantidad_pagos DESC;


-- =====================================================================
-- Q4: Top 10 estados por volumen de pedidos
-- =====================================================================
-- Pregunta de negocio: ¿En qué regiones concentramos más ventas?
-- ¿Hay oportunidades de expansión en estados con bajo volumen?
-- Útil para: planificación logística, expansión geográfica, marketing
-- regional.

SELECT
    c.customer_state AS estado,
    COUNT(DISTINCT o.order_id) AS pedidos,
    COUNT(DISTINCT c.customer_unique_id) AS clientes_unicos,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue_total,
    ROUND(AVG(oi.price)::numeric, 2) AS ticket_promedio
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_state
ORDER BY pedidos DESC
LIMIT 10;


-- =====================================================================
-- Q5: Segmentación de clientes por frecuencia de compra
-- =====================================================================
-- Pregunta de negocio: ¿Qué porcentaje de clientes son recurrentes vs
-- de única compra? ¿Cuántos VIP tenemos? Esta segmentación es base
-- para programas de fidelización.
-- Técnica: Uso de CTE + CASE para crear buckets.

WITH compras_por_cliente AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_pedidos
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN total_pedidos = 1 THEN '1 pedido (único)'
        WHEN total_pedidos = 2 THEN '2 pedidos'
        WHEN total_pedidos BETWEEN 3 AND 5 THEN '3-5 pedidos'
        ELSE '6+ pedidos (VIP)'
    END AS segmento_cliente,
    COUNT(*) AS cantidad_clientes,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS porcentaje
FROM compras_por_cliente
GROUP BY
    CASE
        WHEN total_pedidos = 1 THEN '1 pedido (único)'
        WHEN total_pedidos = 2 THEN '2 pedidos'
        WHEN total_pedidos BETWEEN 3 AND 5 THEN '3-5 pedidos'
        ELSE '6+ pedidos (VIP)'
    END
ORDER BY cantidad_clientes DESC;


-- =====================================================================
-- Q6: Métricas operacionales de entrega (cumplimiento de SLA logístico)
-- =====================================================================
-- Pregunta de negocio: ¿Cuánto demoramos en entregar en promedio?
-- ¿Cumplimos con la fecha estimada de entrega? ¿Qué % de pedidos llega
-- a tiempo?
-- Útil para: monitoreo de SLA, negociaciones con couriers, comunicación
-- con clientes.

SELECT
    COUNT(*) AS pedidos_entregados,
    ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400)::numeric, 1) AS dias_promedio_entrega,
    ROUND(AVG(EXTRACT(EPOCH FROM (order_estimated_delivery_date - order_delivered_customer_date)) / 86400)::numeric, 1) AS dias_promedio_anticipacion,
    SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) AS entregas_a_tiempo,
    ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS porcentaje_a_tiempo
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


-- =====================================================================
-- Q7: Calificaciones vs tiempo de entrega
-- =====================================================================
-- Pregunta de negocio: ¿Los pedidos que llegan más rápido reciben mejor
-- calificación? Esta es una hipótesis crítica para priorizar logística.
-- Técnica: Combinación de CASE para crear rangos + agregación con joins
-- entre 2 tablas.

SELECT
    CASE
        WHEN dias_entrega <= 7 THEN '1. Entrega rápida (≤7 días)'
        WHEN dias_entrega <= 14 THEN '2. Entrega normal (8-14 días)'
        WHEN dias_entrega <= 21 THEN '3. Entrega lenta (15-21 días)'
        ELSE '4. Entrega muy lenta (22+ días)'
    END AS rango_entrega,
    COUNT(*) AS pedidos,
    ROUND(AVG(review_score)::numeric, 2) AS calificacion_promedio,
    SUM(CASE WHEN review_score >= 4 THEN 1 ELSE 0 END) AS resenas_positivas,
    SUM(CASE WHEN review_score <= 2 THEN 1 ELSE 0 END) AS resenas_negativas
FROM (
    SELECT
        o.order_id,
        EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400 AS dias_entrega,
        r.review_score
    FROM orders o
    JOIN order_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND r.review_score IS NOT NULL
) sub
GROUP BY
    CASE
        WHEN dias_entrega <= 7 THEN '1. Entrega rápida (≤7 días)'
        WHEN dias_entrega <= 14 THEN '2. Entrega normal (8-14 días)'
        WHEN dias_entrega <= 21 THEN '3. Entrega lenta (15-21 días)'
        ELSE '4. Entrega muy lenta (22+ días)'
    END
ORDER BY rango_entrega;


-- =====================================================================
-- Q8: Top 10 vendedores por revenue
-- =====================================================================
-- Pregunta de negocio: ¿Quiénes son nuestros vendedores estrella?
-- ¿Concentramos mucho revenue en pocos vendedores (riesgo)?
-- Útil para: gestión de relación con vendedores clave, identificar
-- vendedores con potencial.

SELECT
    s.seller_id,
    s.seller_city AS ciudad,
    s.seller_state AS estado,
    COUNT(DISTINCT oi.order_id) AS pedidos,
    COUNT(*) AS items_vendidos,
    ROUND(SUM(oi.price)::numeric, 2) AS revenue_total,
    ROUND(AVG(r.review_score)::numeric, 2) AS calificacion_promedio
FROM sellers s
JOIN order_items oi ON s.seller_id = oi.seller_id
LEFT JOIN order_reviews r ON oi.order_id = r.order_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY revenue_total DESC
LIMIT 10;
