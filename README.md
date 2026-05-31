# Análisis de E-Commerce con SQL — Dataset Olist (Brasil)

Análisis exploratorio y de negocio sobre un dataset real de e-commerce brasileño (Olist) usando **PostgreSQL**. El objetivo de este proyecto es demostrar habilidades prácticas de análisis de datos con SQL: desde la modelación del esquema y la carga de datos crudos, hasta la construcción de consultas que responden preguntas de negocio reales.

---

## 📊 Sobre el dataset

El [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) contiene información de **~100.000 órdenes reales** realizadas entre 2016 y 2018 en múltiples marketplaces de Brasil. Incluye datos de pedidos, clientes, vendedores, productos, pagos, reseñas y geolocalización.

### Volumen de datos cargados

| Tabla | Filas |
|---|---|
| customers | 99.441 |
| orders | 99.441 |
| order_items | 112.650 |
| order_payments | 103.886 |
| order_reviews | 99.224 |
| products | 32.951 |
| sellers | 3.095 |
| product_category_translation | 71 |
| geolocation | 1.000.163 |
| **Total** | **~1.55 millones de filas** |

---

## 🗂️ Estructura del repositorio

```
.
├── README.md          → Este archivo
├── schema.sql         → Creación del esquema (9 tablas)
├── load_data.sql      → Carga de los CSV con COPY
└── analysis.sql       → 8 consultas de análisis de negocio
```

---

## 🛠️ Tecnologías utilizadas

- **PostgreSQL 14+** como motor de base de datos
- **DBeaver** como cliente SQL
- **CSV** como formato de origen de datos

---

## 📈 Análisis incluidos

El archivo `analysis.sql` contiene 8 consultas que responden preguntas clave de negocio:

### Q1 — Top 10 categorías por revenue
¿Qué categorías generan más ingresos y cuáles tienen mayor volumen de ventas? Incluye traducción de categorías al español para legibilidad.

### Q2 — Evolución mensual de ventas
Serie temporal con pedidos, revenue y ticket promedio mes a mes. Útil para detectar estacionalidad y proyectar.

### Q3 — Análisis de métodos de pago
Distribución de tarjeta de crédito, boleto bancario, débito, vouchers. Incluye participación porcentual y ticket promedio por método.

### Q4 — Top 10 estados por volumen
Concentración geográfica de las ventas. Útil para decisiones logísticas y de expansión.

### Q5 — Segmentación de clientes por frecuencia
Buckets de clientes: única compra, 2 pedidos, 3-5, VIP (6+). Base para programas de fidelización. Usa **CTE + CASE**.

### Q6 — Métricas operacionales de entrega
Días promedio de entrega, anticipación vs fecha estimada, % de cumplimiento de SLA logístico.

### Q7 — Calificación vs tiempo de entrega
Hipótesis: ¿los pedidos más rápidos reciben mejor calificación? Análisis cruzado entre logística y experiencia de cliente.

### Q8 — Top 10 vendedores por revenue
Vendedores estrella, su ubicación y la calificación promedio que reciben.

---

## ▶️ Cómo reproducir el análisis

### 1. Requisitos previos
- PostgreSQL 14 o superior instalado
- Cliente SQL (DBeaver, pgAdmin, psql, etc.)
- Descargar el dataset desde [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

### 2. Crear la base de datos
```sql
CREATE DATABASE olist_demo;
```

### 3. Crear el esquema
Conectarse a `olist_demo` y ejecutar:
```bash
psql -d olist_demo -f schema.sql
```

### 4. Cargar los datos
Editar `load_data.sql` ajustando las rutas a la ubicación de tus CSV, luego ejecutar:
```bash
psql -d olist_demo -f load_data.sql
```

### 5. Ejecutar los análisis
```bash
psql -d olist_demo -f analysis.sql
```

O ejecutar consulta por consulta desde tu cliente SQL favorito.

---

## 💡 Técnicas SQL aplicadas

A lo largo del análisis se usan distintas técnicas que reflejan el trabajo real con bases de datos:

- **Agregaciones** (`SUM`, `AVG`, `COUNT`, `COUNT DISTINCT`)
- **JOINs** entre múltiples tablas relacionales
- **CTEs** (Common Table Expressions) para consultas legibles
- **Funciones de ventana** (`SUM(...) OVER ()`) para cálculos de participación
- **Expresiones CASE** para crear buckets y traducir valores
- **Manejo de fechas y timestamps** con `EXTRACT`, `TO_CHAR`, restas de fechas
- **Manejo de NULLs** con `COALESCE`
- **Subconsultas** y derivadas en `FROM`

---

## 📝 Notas técnicas

- Se usó `TEXT` en lugar de `VARCHAR(n)` para evitar problemas con campos de longitud variable (comentarios de reseñas con texto libre y saltos de línea).
- La carga se hace con `COPY` nativo de PostgreSQL, que maneja correctamente comillas, saltos de línea dentro de campos y encoding UTF-8.
- Los nombres de tablas y columnas se mantienen en inglés (estándar de la industria), pero los **alias de columnas y los valores categóricos se traducen al español** en los resultados para facilitar la lectura.

---

## 👤 Autor

**Sebastián Alarcón** — Analista de Datos & SQL
[LinkedIn](https://www.linkedin.com/in/siaiproyectos) · [GitHub](https://github.com/siaiproyectos)

---

## 📄 Licencia

Este proyecto es de uso libre para fines educativos y de portafolio. El dataset original es propiedad de Olist y se distribuye bajo licencia CC BY-NC-SA 4.0.
