# Proyecto Final SQL — Tienda de Películas

Proyecto final del módulo de SQL del Máster en Data Analytics.
Resolución de 64 consultas analíticas sobre **Sakila**, la base de datos
ficticia de una tienda de alquiler de películas, utilizando **PostgreSQL**
como motor y **DBeaver** como gestor de base de datos.

---

## Índice

1. [Objetivo del proyecto](#1-objetivo-del-proyecto)
2. [Herramientas utilizadas](#2-herramientas-utilizadas)
3. [Esquema de la base de datos](#3-esquema-de-la-base-de-datos)
4. [Pasos seguidos durante la realización del proyecto](#4-pasos-seguidos-durante-la-realización-del-proyecto)
5. [Estructura del repositorio](#5-estructura-del-repositorio)
6. [Informe de análisis de los datos](#6-informe-de-análisis-de-los-datos)
7. [Conclusiones](#7-conclusiones)

---

## 1. Objetivo del proyecto

El objetivo es aplicar los conocimientos adquiridos en el módulo de SQL
resolviendo 64 consultas sobre la base de datos Sakila, siguiendo el
enunciado *"DataProject: Lógica Consultas SQL"*. A lo largo del archivo
[consultas.sql](consultas.sql) se demuestra el manejo de:

- Consultas simples sobre una única tabla.
- Relaciones entre tablas mediante los distintos tipos de `JOIN` (INNER,
  LEFT, FULL, CROSS), eligiendo en cada caso el más restrictivo que responde
  correctamente al enunciado.
- Subconsultas (escalares, en el `SELECT`, en el `WHERE` y con
  `EXISTS` / `NOT EXISTS`).
- Creación de una vista (`CREATE VIEW`).
- Estructuras de datos temporales: una CTE (`WITH`) y dos tablas temporales
  (`CREATE TEMPORARY TABLE`).
- Buenas prácticas de programación SQL: legibilidad, formato consistente y
  comentarios explicativos allí donde la lógica no es evidente.

## 2. Herramientas utilizadas

| Herramienta | Versión | Uso |
|---|---|---|
| PostgreSQL | 16 | Motor de base de datos |
| DBeaver | Community Edition | Cliente / gestor de base de datos |
| Git + GitHub | — | Control de versiones y entrega |
| Python 3 | 3.13 | Verificación puntual de resultados durante el desarrollo (no forma parte de la entrega) |

## 3. Esquema de la base de datos

![Esquema de la base de datos](esquema_bbdd_dbeaver.png)

*Diagrama entidad-relación de las 15 tablas, exportado directamente desde la
vista "Diagrama" de DBeaver sobre el esquema `public` de la conexión `sakila`
(incluye también la vista `actor_num_peliculas` creada en la consulta 48).*

La base de datos corresponde al esquema clásico **Sakila**: una tienda de
alquiler de películas con 15 tablas, restauradas a partir del script
`BBDD_Proyecto_shakila_sinuser.sql`. El número de filas por tabla (verificado
tras la restauración) es el siguiente:

| Tabla | Filas | Descripción | Clave primaria | Se relaciona con |
|---|---|---|---|---|
| `film` | 1.000 | Catálogo de películas | `film_id` | `language`, `film_actor`, `film_category`, `inventory` |
| `actor` | 200 | Actores y actrices | `actor_id` | `film_actor` |
| `category` | 16 | Categorías/géneros de película | `category_id` | `film_category` |
| `film_actor` | 5.462 | Tabla puente película↔actor (N:M) | `actor_id, film_id` | `film`, `actor` |
| `film_category` | 1.000 | Tabla puente película↔categoría (N:M) | `film_id, category_id` | `film`, `category` |
| `language` | 6 | Idiomas disponibles | `language_id` | `film` |
| `inventory` | 4.581 | Copias físicas de cada película por tienda | `inventory_id` | `film`, `store`, `rental` |
| `store` | 2 | Tiendas físicas | `store_id` | `staff`, `address`, `customer`, `inventory` |
| `staff` | 2 | Empleados | `staff_id` | `store`, `address`, `rental`, `payment` |
| `customer` | 599 | Clientes | `customer_id` | `store`, `address`, `rental`, `payment` |
| `rental` | 16.044 | Alquileres realizados | `rental_id` | `inventory`, `customer`, `staff`, `payment` |
| `payment` | 16.049 | Pagos asociados a un alquiler | `payment_id` | `customer`, `staff`, `rental` |
| `address` | 603 | Direcciones postales | `address_id` | `city`, `customer`, `staff`, `store` |
| `city` | 600 | Ciudades | `city_id` | `country`, `address` |
| `country` | 109 | Países | `country_id` | `city` |

**Relaciones clave (PK → FK):**

- `film_actor` y `film_category` son tablas puente que resuelven las
  relaciones N:M entre `film`↔`actor` y `film`↔`category` respectivamente.
- `inventory` conecta cada copia física con una `film` y una `store`;
  `rental` conecta cada alquiler con una copia de `inventory`, un `customer`
  y el `staff` que lo gestionó.
- `payment` depende de `rental` (`ON DELETE SET NULL`): un pago puede
  sobrevivir aunque se elimine el alquiler original.
- `address → city → country` forma la jerarquía geográfica que usan tanto
  `customer` como `staff` y `store`.
- Ninguna tabla tiene nulos en sus claves foráneas obligatorias salvo
  `film.original_language_id`, que está a `NULL` en las 1.000 películas (ver
  apartado 6.1).

## 4. Pasos seguidos durante la realización del proyecto

### 4.1. Preparación del entorno

1. Instalación y arranque del servidor **PostgreSQL 16**.
2. Instalación de **DBeaver** y creación de la conexión al servidor local
   (`localhost:5432`).
3. Creación de la base de datos del proyecto.
4. Restauración del esquema y los datos ejecutando
   `BBDD_Proyecto_shakila_sinuser.sql` desde DBeaver.

### 4.2. Fase de estudio de la base de datos

Antes de escribir ninguna consulta se estudió el diagrama entidad-relación
para identificar claves primarias/foráneas y cardinalidades (ver apartado 3).
Puntos relevantes detectados en esta fase:

- 15 tablas en total: el esquema clásico de Sakila sin las vistas ni
  funciones auxiliares (se incluyen en el dump comentadas, no activas).
- Todas las 1.000 películas tienen `release_year = 2006`.
- `film.original_language_id` está a `NULL` en el 100 % de los registros.
- Los 16.049 pagos (`payment`) están ligeramente por encima de los 16.044
  alquileres (`rental`): la relación es prácticamente 1:1, con algún
  alquiler sin pago o pago huérfano tras un `ON DELETE SET NULL`.
- Los 599 clientes están repartidos de forma similar entre las dos tiendas
  (326 en la tienda 1, 273 en la tienda 2).

### 4.3. Resolución de las consultas

Criterio seguido para las 64 consultas de [consultas.sql](consultas.sql):

- Cada consulta lleva su número y el enunciado original literal como
  comentario justo encima del código (regla de entrega del proyecto).
- Se prioriza `INNER JOIN` cuando solo interesan las coincidencias, y
  `LEFT`/`FULL JOIN` únicamente cuando el enunciado exige conservar filas sin
  pareja (p. ej. consultas 29, 31, 32, 33, 43, 46, 64).
- Los datos de texto (nombres, títulos) están en **mayúsculas** en Sakila,
  así que los filtros `WHERE` usan ese formato aunque el enunciado los
  escriba en formato título (p. ej. `'EGG IGBY'` en lugar de `'Egg Igby'`).
- Se practican deliberadamente varias técnicas para preguntas similares:
  la 30 resuelve "actor + nº películas" con `JOIN + GROUP BY`, y la 47
  resuelve la misma pregunta con una subconsulta escalar en el `SELECT`.
- Las consultas 44 (`CROSS JOIN` film×category) y 33 (`FULL JOIN` sobre
  claves que en la práctica no tienen huérfanos) incluyen una reflexión
  comentada sobre si el tipo de JOIN aporta valor analítico real.
- Antes de dar por buena cualquier consulta con ambigüedad de negocio (por
  ejemplo, qué significa "disponible en inventario" en la consulta 29, o
  "antepenúltimo alquiler" en la 11) se documentó en un comentario el
  criterio adoptado.

### 4.4. Evidencia de ejecución en DBeaver

Capturas tomadas contra la conexión `sakila` (PostgreSQL 16, `localhost:5432`)
ya restaurada, para dejar constancia de que el esquema y las consultas
funcionan de verdad en DBeaver y no solo sobre el papel:

**Las 15 tablas del esquema `public`, con su recuento de filas:**

![Tablas del esquema en DBeaver](dbeaver_tablas.png)

**Consulta 15 (ingresos totales) ejecutada con `Ctrl+Enter`, resultado 67.416,51 €, coincidiendo con el apartado 6.3:**

![Consulta 15 ejecutada en DBeaver](dbeaver_consulta_ejemplo.png)

### 4.5. Entrega

Repositorio público en GitHub con `README.md`, `esquema_bbdd_dbeaver.png`,
`dbeaver_tablas.png`, `dbeaver_consulta_ejemplo.png` y `consultas.sql`.

**Repositorio:** https://github.com/VanessaLarrosaDev/dataproject-logica-consultas-sql

## 5. Estructura del repositorio

```
.
├── README.md                      # Este documento: pasos seguidos e informe de análisis
├── esquema_bbdd_dbeaver.png       # Diagrama del esquema, exportado desde DBeaver
├── dbeaver_tablas.png             # Evidencia: las 15 tablas cargadas en DBeaver
├── dbeaver_consulta_ejemplo.png   # Evidencia: una consulta ejecutada con resultado
└── consultas.sql                  # Las 64 consultas resueltas, numeradas y comentadas
```

## 6. Informe de análisis de los datos

### 6.1. Catálogo

- El catálogo tiene **1.000 películas** repartidas de forma bastante
  equilibrada entre las 5 clasificaciones por edad: PG-13 (223), NC-17
  (210), R (195), PG (194) y G (178). No hay una clasificación dominante.
- La duración media por clasificación también es homogénea (111–120
  minutos), con PG-13 como la más larga en promedio (120,4 min) y G la más
  corta (111,1 min) — la clasificación por edades no está correlacionada con
  películas más largas o más cortas de forma relevante.
- 13 de las 16 categorías superan los 110 minutos de duración media; la más
  larga es **Sports** (128,2 min) y la más corta del catálogo es **Animation**
  (111,0 min), así que el filtro "duración media > 110 min" (consulta 20) es
  poco discriminante: casi todo el catálogo lo cumple.
- El coste de reemplazo de las películas tiene una desviación típica de
  **6,05 €** sobre un rango habitual 9,99–29,99 €: hay bastante dispersión de
  valor entre títulos, relevante de cara a decisiones de seguro/depósito por
  copia perdida.
- **Dato de calidad de datos:** la columna `original_language_id` está a
  `NULL` en las 1.000 películas, por lo que la consulta 4 ("películas cuyo
  idioma coincide con el idioma original") devuelve 0 filas — la BBDD nunca
  llegó a registrar un idioma original distinto del de distribución.

### 6.2. Clientes

- Los 599 clientes están repartidos de forma similar entre las dos tiendas
  (326 y 273 clientes).
- El cliente que más ha gastado es **Karl Seal** (221,55 €), seguido de
  **Eleanor Hunt** (216,54 €) y **Clara Shaw** (195,58 €): el top 5 se mueve
  en una franja estrecha (194–222 €), no hay un cliente que destaque muy por
  encima del resto.
- El umbral "ha alquilado al menos 7 películas distintas" (consulta 60) no
  sirve para segmentar clientes fieles en esta base de datos: **los 599
  clientes lo cumplen** (el mínimo de alquileres por cliente es 12, el
  máximo 46, con una media de 26,8). Para detectar clientes de bajo consumo
  habría que subir bastante ese umbral.
- No existe ningún cliente llamado "Tammy Sanders" con alquileres huérfanos
  raros: tiene 3 películas alquiladas y aún no devueltas en el momento del
  corte de datos (*Lust Lock*, *Sleepy Japanese*, *Trouble Date*).

### 6.3. Alquileres e ingresos

- La empresa ha generado **67.416,51 €** en ingresos totales (16.049 pagos),
  con un pago medio de 4,20 € y una desviación típica de 2,36 €.
- Los alquileres se concentran en un periodo muy corto: el **95 % ocurre
  entre mayo y agosto de 2005**, con un pico residual en febrero de 2006
  (182 alquileres) que corresponde probablemente al cierre/corte de los
  datos de la BBDD de ejemplo.
- Los alquileres por categoría están muy repartidos: la categoría líder,
  **Sports**, concentra solo el 7,3 % del total de alquileres, y hacen falta
  **9 categorías** para superar el 60 % acumulado. No hay un "20/60" clásico
  de concentración — el catálogo no depende de unos pocos géneros estrella.
- De los 15.861 alquileres ya devueltos, el 94,4 % se devuelve en 8 días o
  menos; el 5,6 % restante (894 alquileres, sobre 570 títulos distintos)
  supera ese umbral, lo que puede orientar una política de recargo por
  retraso. Además, 183 alquileres (el 1,1 % del total) seguían sin devolver
  en el momento del corte de datos.
- Solo **2 actores** (Gina Degeneres, con 42 películas, y Walter Torn, con
  41) superan el umbral de 40 películas — son los dos rostros más prolíficos
  del catálogo con diferencia sobre el resto (Mary Keitel es tercera con 40).

### 6.4. Tiendas y personal

- Las 2 tiendas tienen una actividad de alquiler casi idéntica: 8.040 y
  8.004 alquileres gestionados respectivamente por Mike Hillyer (tienda 1) y
  Jon Stephens (tienda 2).
- Sin embargo, los ingresos sí difieren más: la tienda 1 factura 37.001,52 €
  frente a los 30.414,99 € de la tienda 2 (un 21,7 % más), pese a tener un
  volumen de alquileres casi idéntico — sugiere que los clientes de la
  tienda 1 alquilan películas de tarifa (`rental_rate`) más alta o acumulan
  más recargos por retraso.
- Con solo 2 tiendas y 2 empleados, el `CROSS JOIN` de la consulta 63 genera
  únicamente 4 combinaciones: aquí sí resulta legible e interpretable
  (a diferencia del `CROSS JOIN` película×categoría de la consulta 44).

## 7. Conclusiones

1. El catálogo está bien diversificado: ni una clasificación por edad ni una
   categoría concentran de forma desproporcionada el alquiler o la
   duración media, por lo que las decisiones de compra de nuevo catálogo no
   deberían sesgarse hacia un único género.
2. El gasto de los clientes está muy repartido (top 5 entre 194 y 222 €): no
   hay un segmento VIP claro por importe, así que una campaña de
   fidelización debería basarse en frecuencia de alquiler más que en gasto
   acumulado.
3. El umbral de "cliente fiel" debe recalibrarse: con el criterio de "≥ 7
   películas distintas" se etiquetaría al 100 % de la cartera, lo que no
   aporta poder de segmentación.
4. Casi toda la actividad de alquiler (95 %) se concentra en un rango de 4
   meses (mayo–agosto 2005): conviene confirmar si es un patrón estacional
   real o una limitación del propio dataset de ejemplo antes de sacar
   conclusiones de estacionalidad de negocio.
5. El 5,6 % de los alquileres ya devueltos supera los 8 días de duración:
   aunque es una minoría, es una cifra suficientemente alta como para
   evaluar una política de recargo o aviso automático a partir de ese
   umbral.
6. La tienda 1 y la tienda 2 mueven un volumen de alquileres casi idéntico
   pero con un 21,7 % más de ingresos en la tienda 1: merece revisarse si el
   mix de películas o las tarifas aplicadas difieren entre tiendas.
7. La calidad del dato `original_language_id` (100 % `NULL`) invalida
   cualquier análisis futuro sobre versiones dobladas frente a idioma
   original; habría que corregir la captura de este campo si se quiere
   explotar en el futuro.
8. Solo 2 actores superan las 40 películas: son activos de catálogo con
   mucho peso (aparecen en un porcentaje alto del inventario) y podrían
   usarse como reclamo de campañas de marketing por "cara conocida".

---

**Autora:** Vanessa Larrosa Vilar — Fecha de entrega: 17/08/2026
