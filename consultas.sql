/* ============================================================================
   PROYECTO FINAL DEL MÓDULO DE SQL — TIENDA DE PELÍCULAS (BBDD SAKILA)
   ----------------------------------------------------------------------------
   Autora  : Vanessa Larrosa Vilar
   Motor   : PostgreSQL 16
   Cliente : DBeaver
   Fecha   : 17/08/2026
   ----------------------------------------------------------------------------
   CONVENCIONES DE ESTILO SEGUIDAS EN ESTE ARCHIVO
   ----------------------------------------------------------------------------
   1. Cada consulta va precedida de su número y del enunciado original
      literal, como comentario de bloque.
   2. Palabras clave de SQL en MAYÚSCULAS; nombres de tablas y columnas en
      minúsculas (snake_case), tal y como están definidos en la base de datos.
   3. Una cláusula por línea (SELECT / FROM / JOIN / WHERE / GROUP BY /
      HAVING / ORDER BY) para facilitar la lectura y el control de versiones.
   4. Alias cortos y descriptivos para las tablas (a = actor, f = film,
      cu = customer, cat = category, fa = film_actor, fc = film_category,
      i = inventory, r = rental, p = payment, st = staff, s = store,
      l = language) y alias explícitos para las columnas calculadas.
   5. Las líneas cuya lógica no es evidente llevan un comentario `--` que
      explica QUÉ hacen y POR QUÉ, no la sintaxis.
   6. Se elige siempre el JOIN más restrictivo que responda correctamente al
      enunciado: INNER JOIN cuando solo interesan las coincidencias y LEFT
      JOIN únicamente cuando el enunciado exige conservar filas sin pareja.
   7. Los datos de texto (nombres de actor/cliente, títulos de película) se
      almacenan en MAYÚSCULAS en la BBDD Sakila; los literales de los WHERE
      respetan ese formato aunque el enunciado los escriba en formato título.
   ============================================================================ */


/* ----------------------------------------------------------------------------
   1. Crea el esquema de la BBDD.
   ----------------------------------------------------------------------------
   El esquema se restauró en DBeaver ejecutando el script
   BBDD_Proyecto_shakila_sinuser.sql (clic derecho sobre la conexión >
   Herramientas > Ejecutar script SQL). Corresponde al esquema clásico
   "Sakila" (tienda de alquiler de películas) con 15 tablas.
   La siguiente consulta verifica que las tablas se crearon correctamente.
---------------------------------------------------------------------------- */
SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
    AND table_type = 'BASE TABLE'
ORDER BY table_name
;


-- ----------------------------------------------------------------------------
-- 2. Muestra los nombres de todas las películas con una clasificación por
--    edades de 'R'.
-- ----------------------------------------------------------------------------
SELECT
    f.title
FROM film f
WHERE f.rating = 'R'
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 3. Encuentra los nombres de los actores que tengan un "actor_id" entre 30
--    y 40.
-- ----------------------------------------------------------------------------
SELECT
    a.actor_id,
    a.first_name,
    a.last_name
FROM actor a
WHERE a.actor_id BETWEEN 30 AND 40
ORDER BY a.actor_id
;


-- ----------------------------------------------------------------------------
-- 4. Obtén las películas cuyo idioma coincide con el idioma original.
-- ----------------------------------------------------------------------------
-- original_language_id es NULL en las 1000 películas de esta BBDD (no se
-- registró un idioma original distinto), por lo que la comparación nunca es
-- TRUE y la consulta devuelve 0 filas: se deja documentado en el informe.
SELECT
    f.film_id,
    f.title,
    f.language_id,
    f.original_language_id
FROM film f
WHERE f.language_id = f.original_language_id
;


-- ----------------------------------------------------------------------------
-- 5. Ordena las películas por duración de forma ascendente.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.length
FROM film f
ORDER BY f.length ASC
;


-- ----------------------------------------------------------------------------
-- 6. Encuentra el nombre y apellido de los actores que tengan 'Allen' en su
--    apellido.
-- ----------------------------------------------------------------------------
SELECT
    a.first_name,
    a.last_name
FROM actor a
WHERE a.last_name LIKE '%ALLEN%'
ORDER BY a.first_name
;


-- ----------------------------------------------------------------------------
-- 7. Encuentra la cantidad total de películas en cada clasificación de la
--    tabla "film" y muestra la clasificación junto con el recuento.
-- ----------------------------------------------------------------------------
SELECT
    f.rating,
    COUNT(*) AS total_peliculas
FROM film f
GROUP BY f.rating
ORDER BY total_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 8. Encuentra el título de todas las películas que son 'PG-13' o tienen una
--    duración mayor a 3 horas en la tabla film.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.rating,
    f.length
FROM film f
WHERE f.rating = 'PG-13'
    OR f.length > 180  -- 3 horas = 180 minutos
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 9. Encuentra la variabilidad de lo que costaría reemplazar las películas.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(VARIANCE(f.replacement_cost), 2) AS varianza_coste_reemplazo,
    ROUND(STDDEV(f.replacement_cost), 2) AS desviacion_estandar_coste_reemplazo
FROM film f
;


-- ----------------------------------------------------------------------------
-- 10. Encuentra la mayor y menor duración de una película de nuestra BBDD.
-- ----------------------------------------------------------------------------
SELECT
    MAX(f.length) AS duracion_maxima,
    MIN(f.length) AS duracion_minima
FROM film f
;


-- ----------------------------------------------------------------------------
-- 11. Encuentra lo que costó el antepenúltimo alquiler ordenado por día.
-- ----------------------------------------------------------------------------
-- "Antepenúltimo" = el tercer registro empezando por el final. Se ordena por
-- fecha de alquiler descendente y se añade rental_id como criterio de
-- desempate (varios alquileres comparten la misma marca de tiempo) para que
-- el resultado sea reproducible. OFFSET 2 salta el último y el penúltimo.
SELECT
    r.rental_id,
    r.rental_date,
    p.amount AS coste_alquiler
FROM rental r
JOIN payment p ON p.rental_id = r.rental_id
ORDER BY r.rental_date DESC, r.rental_id ASC
OFFSET 2 LIMIT 1
;


-- ----------------------------------------------------------------------------
-- 12. Encuentra el título de las películas en la tabla "film" que no sean ni
--     'NC-17' ni 'G' en cuanto a su clasificación.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.rating
FROM film f
WHERE f.rating NOT IN ('NC-17', 'G')
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 13. Encuentra el promedio de duración de las películas para cada
--     clasificación de la tabla film y muestra la clasificación junto con el
--     promedio de duración.
-- ----------------------------------------------------------------------------
SELECT
    f.rating,
    ROUND(AVG(f.length), 2) AS promedio_duracion
FROM film f
GROUP BY f.rating
ORDER BY promedio_duracion DESC
;


-- ----------------------------------------------------------------------------
-- 14. Encuentra el título de todas las películas que tengan una duración
--     mayor a 180 minutos.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.length
FROM film f
WHERE f.length > 180
ORDER BY f.length DESC
;


-- ----------------------------------------------------------------------------
-- 15. ¿Cuánto dinero ha generado en total la empresa?
-- ----------------------------------------------------------------------------
SELECT
    ROUND(SUM(p.amount), 2) AS ingresos_totales
FROM payment p
;


-- ----------------------------------------------------------------------------
-- 16. Muestra los 10 clientes con mayor valor de id.
-- ----------------------------------------------------------------------------
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name
FROM customer cu
ORDER BY cu.customer_id DESC
LIMIT 10
;


-- ----------------------------------------------------------------------------
-- 17. Encuentra el nombre y apellido de los actores que aparecen en la
--     película con título 'Egg Igby'.
-- ----------------------------------------------------------------------------
SELECT
    a.first_name,
    a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film f ON fa.film_id = f.film_id
WHERE f.title = 'EGG IGBY'
ORDER BY a.last_name
;


-- ----------------------------------------------------------------------------
-- 18. Selecciona todos los nombres de las películas únicos.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    f.title
FROM film f
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 19. Encuentra el título de las películas que son comedias y tienen una
--     duración mayor a 180 minutos en la tabla "film".
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.length
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Comedy'
    AND f.length > 180
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 20. Encuentra las categorías de películas que tienen un promedio de
--     duración superior a 110 minutos y muestra el nombre de la categoría
--     junto con el promedio de duración.
-- ----------------------------------------------------------------------------
SELECT
    cat.name,
    ROUND(AVG(f.length), 2) AS promedio_duracion
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
GROUP BY cat.name
HAVING AVG(f.length) > 110  -- HAVING filtra el grupo agregado, no las filas originales
ORDER BY promedio_duracion DESC
;


-- ----------------------------------------------------------------------------
-- 21. ¿Cuál es la media de duración del alquiler de las películas?
-- ----------------------------------------------------------------------------
-- rental_duration es la duración de alquiler (en días) configurada por
-- película en el catálogo, distinta de film.length (duración del metraje).
SELECT
    ROUND(AVG(f.rental_duration), 2) AS media_dias_alquiler
FROM film f
;


-- ----------------------------------------------------------------------------
-- 22. Crea una columna con el nombre y apellidos de todos los actores y
--     actrices.
-- ----------------------------------------------------------------------------
SELECT
    a.actor_id,
    CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo
FROM actor a
ORDER BY nombre_completo
;


-- ----------------------------------------------------------------------------
-- 23. Números de alquiler por día, ordenados por cantidad de alquiler de
--     forma descendente.
-- ----------------------------------------------------------------------------
SELECT
    DATE(r.rental_date) AS dia,
    COUNT(*) AS numero_alquileres
FROM rental r
GROUP BY DATE(r.rental_date)
ORDER BY numero_alquileres DESC
;


-- ----------------------------------------------------------------------------
-- 24. Encuentra las películas con una duración superior al promedio.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.length
FROM film f
WHERE f.length > (SELECT AVG(length) FROM film)  -- subconsulta escalar en el WHERE
ORDER BY f.length DESC
;


-- ----------------------------------------------------------------------------
-- 25. Averigua el número de alquileres registrados por mes.
-- ----------------------------------------------------------------------------
SELECT
    DATE_TRUNC('month', r.rental_date) AS mes,
    COUNT(*) AS numero_alquileres
FROM rental r
GROUP BY DATE_TRUNC('month', r.rental_date)
ORDER BY mes
;


-- ----------------------------------------------------------------------------
-- 26. Encuentra el promedio, la desviación estándar y varianza del total
--     pagado.
-- ----------------------------------------------------------------------------
SELECT
    ROUND(AVG(p.amount), 2) AS promedio_pagado,
    ROUND(STDDEV(p.amount), 2) AS desviacion_estandar_pagado,
    ROUND(VARIANCE(p.amount), 2) AS varianza_pagado
FROM payment p
;


-- ----------------------------------------------------------------------------
-- 27. ¿Qué películas se alquilan por encima del precio medio?
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    f.rental_rate
FROM film f
WHERE f.rental_rate > (SELECT AVG(rental_rate) FROM film)
ORDER BY f.rental_rate DESC
;


-- ----------------------------------------------------------------------------
-- 28. Muestra el id de los actores que hayan participado en más de 40
--     películas.
-- ----------------------------------------------------------------------------
SELECT
    fa.actor_id,
    COUNT(*) AS num_peliculas
FROM film_actor fa
GROUP BY fa.actor_id
HAVING COUNT(*) > 40
ORDER BY num_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 29. Obtener todas las películas y, si están disponibles en el inventario,
--     mostrar la cantidad disponible.
-- ----------------------------------------------------------------------------
-- LEFT JOIN desde film para conservar también las películas sin copias en
-- inventario. Una copia se considera "disponible" si no tiene ningún
-- alquiler abierto (return_date IS NULL) en este momento.
SELECT
    f.film_id,
    f.title,
    COUNT(i.inventory_id) AS copias_totales,
    COUNT(i.inventory_id) FILTER (
        WHERE NOT EXISTS (
            SELECT 1
            FROM rental r
            WHERE r.inventory_id = i.inventory_id
                AND r.return_date IS NULL
        )
    ) AS copias_disponibles
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
GROUP BY f.film_id, f.title
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 30. Obtener los actores y el número de películas en las que ha actuado.
-- ----------------------------------------------------------------------------
SELECT
    a.actor_id,
    CONCAT(a.first_name, ' ', a.last_name) AS actor,
    COUNT(fa.film_id) AS num_peliculas
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
-- GROUP BY usa las columnas reales, no el alias "actor" del SELECT: al
-- ejecutarse antes que el SELECT, el motor todavía no conoce ese alias.
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY num_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 31. Obtener todas las películas y mostrar los actores que han actuado en
--     ellas, incluso si algunas películas no tienen actores asociados.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    a.first_name,
    a.last_name
FROM film f
LEFT JOIN film_actor fa ON f.film_id = fa.film_id
LEFT JOIN actor a ON fa.actor_id = a.actor_id
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 32. Obtener todos los actores y mostrar las películas en las que han
--     actuado, incluso si algunos actores no han actuado en ninguna
--     película.
-- ----------------------------------------------------------------------------
SELECT
    a.first_name,
    a.last_name,
    f.title
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
LEFT JOIN film f ON fa.film_id = f.film_id
ORDER BY a.last_name, a.first_name
;


-- ----------------------------------------------------------------------------
-- 33. Obtener todas las películas que tenemos y todos los registros de
--     alquiler.
-- ----------------------------------------------------------------------------
-- FULL JOIN para conservar tanto las películas sin ningún alquiler como
-- (en teoría) alquileres sin película asociada. En la práctica, como
-- rental.inventory_id es NOT NULL y tiene FK a inventory, todo alquiler
-- siempre encuentra su película: aquí el FULL JOIN se comporta como un
-- LEFT JOIN desde film, pero se deja explícito por ser lo que pide el
-- enunciado.
SELECT
    f.title,
    r.rental_id,
    r.rental_date
FROM film f
LEFT JOIN inventory i ON f.film_id = i.film_id
FULL JOIN rental r ON i.inventory_id = r.inventory_id
ORDER BY f.title NULLS LAST
;


-- ----------------------------------------------------------------------------
-- 34. Encuentra los 5 clientes que más dinero se hayan gastado con nosotros.
-- ----------------------------------------------------------------------------
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    ROUND(SUM(p.amount), 2) AS total_gastado
FROM customer cu
JOIN payment p ON cu.customer_id = p.customer_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name
ORDER BY total_gastado DESC
LIMIT 5
;


-- ----------------------------------------------------------------------------
-- 35. Selecciona todos los actores cuyo primer nombre es 'Johnny'.
-- ----------------------------------------------------------------------------
SELECT *
FROM actor
WHERE first_name = 'JOHNNY'
;


-- ----------------------------------------------------------------------------
-- 36. Renombra la columna "first_name" como Nombre y "last_name" como
--     Apellido.
-- ----------------------------------------------------------------------------
SELECT
    first_name AS "Nombre",
    last_name AS "Apellido"
FROM actor
;


-- ----------------------------------------------------------------------------
-- 37. Encuentra el ID del actor más bajo y más alto en la tabla actor.
-- ----------------------------------------------------------------------------
SELECT
    MIN(actor_id) AS id_minimo,
    MAX(actor_id) AS id_maximo
FROM actor
;


-- ----------------------------------------------------------------------------
-- 38. Cuenta cuántos actores hay en la tabla "actor".
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_actores
FROM actor
;


-- ----------------------------------------------------------------------------
-- 39. Selecciona todos los actores y ordénalos por apellido en orden
--     ascendente.
-- ----------------------------------------------------------------------------
SELECT *
FROM actor
ORDER BY last_name ASC
;


-- ----------------------------------------------------------------------------
-- 40. Selecciona las primeras 5 películas de la tabla "film".
-- ----------------------------------------------------------------------------
SELECT *
FROM film
ORDER BY film_id  -- se ordena por PK para que "las primeras 5" sea determinista
LIMIT 5
;


-- ----------------------------------------------------------------------------
-- 41. Agrupa los actores por su nombre y cuenta cuántos actores tienen el
--     mismo nombre. ¿Cuál es el nombre más repetido?
-- ----------------------------------------------------------------------------
SELECT
    first_name,
    COUNT(*) AS total_actores
FROM actor
GROUP BY first_name
ORDER BY total_actores DESC
;
-- Respuesta: 'PENELOPE', 'JULIA' y 'KENNETH' empatan como los nombres más
-- repetidos, con 4 actores cada uno (ver fila superior del resultado).


-- ----------------------------------------------------------------------------
-- 42. Encuentra todos los alquileres y los nombres de los clientes que los
--     realizaron.
-- ----------------------------------------------------------------------------
SELECT
    r.rental_id,
    r.rental_date,
    cu.first_name,
    cu.last_name
FROM rental r
JOIN customer cu ON r.customer_id = cu.customer_id
ORDER BY r.rental_date
;


-- ----------------------------------------------------------------------------
-- 43. Muestra todos los clientes y sus alquileres si existen, incluyendo
--     aquellos que no tienen alquileres.
-- ----------------------------------------------------------------------------
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    r.rental_id,
    r.rental_date
FROM customer cu
LEFT JOIN rental r ON cu.customer_id = r.customer_id
ORDER BY cu.customer_id
;


-- ----------------------------------------------------------------------------
-- 44. Realiza un CROSS JOIN entre las tablas film y category. ¿Aporta valor
--     esta consulta? ¿Por qué? Deja después de la consulta la contestación.
-- ----------------------------------------------------------------------------
SELECT
    f.title,
    cat.name AS categoria
FROM film f
CROSS JOIN category cat
;
-- Respuesta: no, este CROSS JOIN no aporta valor analítico por sí mismo.
-- Genera 1000 x 16 = 16.000 combinaciones arbitrarias entre películas y
-- categorías, la inmensa mayoría de las cuales no reflejan ninguna relación
-- real (cada película solo pertenece a la categoría que le asigna la tabla
-- film_category). Un CROSS JOIN solo aporta valor cuando el objetivo es
-- generar todas las combinaciones posibles como base de cálculo (por
-- ejemplo, para detectar qué combinaciones película-categoría NO existen),
-- no para responder una pregunta de negocio directamente.


-- ----------------------------------------------------------------------------
-- 45. Encuentra los actores que han participado en películas de la
--     categoría 'Action'.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    a.actor_id,
    a.first_name,
    a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film_category fc ON fa.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Action'
ORDER BY a.last_name
;


-- ----------------------------------------------------------------------------
-- 46. Encuentra todos los actores que no han participado en películas.
-- ----------------------------------------------------------------------------
SELECT
    a.actor_id,
    a.first_name,
    a.last_name
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
WHERE fa.actor_id IS NULL
;
-- Nota: en esta BBDD el resultado son 0 filas — los 200 actores tienen al
-- menos una película asociada. Se deja la consulta porque la técnica
-- (LEFT JOIN + IS NULL para detectar "huérfanos") es la que pide el
-- enunciado, con independencia de que el resultado esté vacío.


-- ----------------------------------------------------------------------------
-- 47. Selecciona el nombre de los actores y la cantidad de películas en las
--     que han participado.
-- ----------------------------------------------------------------------------
-- Misma pregunta que la 30, resuelta aquí con una subconsulta escalar en el
-- SELECT en lugar de JOIN + GROUP BY, para practicar ambas técnicas.
SELECT
    a.first_name,
    a.last_name,
    (
        SELECT COUNT(*)
        FROM film_actor fa
        WHERE fa.actor_id = a.actor_id
    ) AS num_peliculas
FROM actor a
ORDER BY num_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 48. Crea una vista llamada "actor_num_peliculas" que muestre los nombres
--     de los actores y el número de películas en las que han participado.
-- ----------------------------------------------------------------------------
CREATE VIEW actor_num_peliculas AS
SELECT
    a.actor_id,
    a.first_name,
    a.last_name,
    COUNT(fa.film_id) AS num_peliculas
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
;

-- Verificación (refrescar el esquema en DBeaver y consultar la vista):
SELECT *
FROM actor_num_peliculas
ORDER BY num_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 49. Calcula el número total de alquileres realizados por cada cliente.
-- ----------------------------------------------------------------------------
WITH alquileres_por_cliente AS (
    SELECT
        customer_id,
        COUNT(*) AS total_alquileres
    FROM rental
    GROUP BY customer_id
)
SELECT *
FROM alquileres_por_cliente
ORDER BY total_alquileres DESC
;


-- ----------------------------------------------------------------------------
-- 50. Calcula la duración total de las películas en la categoría 'Action'.
-- ----------------------------------------------------------------------------
SELECT
    SUM(f.length) AS duracion_total_minutos
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Action'
;


-- ----------------------------------------------------------------------------
-- 51. Crea una tabla temporal llamada "cliente_rentas_temporal" para
--     almacenar el total de alquileres por cliente.
-- ----------------------------------------------------------------------------
CREATE TEMPORARY TABLE cliente_rentas_temporal AS
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    COUNT(r.rental_id) AS total_alquileres
FROM customer cu
LEFT JOIN rental r ON cu.customer_id = r.customer_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name
;

-- Verificación:
SELECT *
FROM cliente_rentas_temporal
ORDER BY total_alquileres DESC
;


-- ----------------------------------------------------------------------------
-- 52. Crea una tabla temporal llamada "peliculas_alquiladas" que almacene
--     las películas que han sido alquiladas al menos 10 veces.
-- ----------------------------------------------------------------------------
CREATE TEMPORARY TABLE peliculas_alquiladas AS
SELECT
    f.film_id,
    f.title,
    COUNT(r.rental_id) AS veces_alquilada
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
HAVING COUNT(r.rental_id) >= 10
;

-- Verificación:
SELECT *
FROM peliculas_alquiladas
ORDER BY veces_alquilada DESC
;


-- ----------------------------------------------------------------------------
-- 53. Encuentra el título de las películas que han sido alquiladas por el
--     cliente con el nombre 'Tammy Sanders' y que aún no se han devuelto.
--     Ordena los resultados alfabéticamente por título de película.
-- ----------------------------------------------------------------------------
SELECT
    f.title
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN customer cu ON r.customer_id = cu.customer_id
WHERE cu.first_name = 'TAMMY'
    AND cu.last_name = 'SANDERS'
    AND r.return_date IS NULL  -- todavía no devuelta
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 54. Encuentra los nombres de los actores que han actuado en al menos una
--     película que pertenece a la categoría 'Sci-Fi'. Ordena los resultados
--     alfabéticamente por apellido.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    a.first_name,
    a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN film_category fc ON fa.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Sci-Fi'
ORDER BY a.last_name
;


-- ----------------------------------------------------------------------------
-- 55. Encuentra el nombre y apellido de los actores que han actuado en
--     películas que se alquilaron después de que la película 'Spartacus
--     Cheaper' se alquilara por primera vez. Ordena los resultados
--     alfabéticamente por apellido.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    a.first_name,
    a.last_name
FROM actor a
JOIN film_actor fa ON a.actor_id = fa.actor_id
JOIN inventory i ON fa.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
WHERE r.rental_date > (
    -- primera fecha de alquiler de 'Spartacus Cheaper', entre todas sus copias
    SELECT MIN(r2.rental_date)
    FROM rental r2
    JOIN inventory i2 ON r2.inventory_id = i2.inventory_id
    JOIN film f2 ON i2.film_id = f2.film_id
    WHERE f2.title = 'SPARTACUS CHEAPER'
)
ORDER BY a.last_name
;


-- ----------------------------------------------------------------------------
-- 56. Encuentra el nombre y apellido de los actores que no han actuado en
--     ninguna película de la categoría 'Music'.
-- ----------------------------------------------------------------------------
SELECT
    a.first_name,
    a.last_name
FROM actor a
WHERE NOT EXISTS (
    SELECT 1
    FROM film_actor fa
    JOIN film_category fc ON fa.film_id = fc.film_id
    JOIN category cat ON fc.category_id = cat.category_id
    WHERE fa.actor_id = a.actor_id
        AND cat.name = 'Music'
)
ORDER BY a.last_name, a.first_name
;


-- ----------------------------------------------------------------------------
-- 57. Encuentra el título de todas las películas que fueron alquiladas por
--     más de 8 días.
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    f.title
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
WHERE r.return_date IS NOT NULL
    AND (r.return_date - r.rental_date) > INTERVAL '8 days'
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 58. Encuentra el título de todas las películas que son de la misma
--     categoría que 'Animation'.
-- ----------------------------------------------------------------------------
SELECT
    f.title
FROM film f
JOIN film_category fc ON f.film_id = fc.film_id
JOIN category cat ON fc.category_id = cat.category_id
WHERE cat.name = 'Animation'
ORDER BY f.title
;


-- ----------------------------------------------------------------------------
-- 59. Encuentra los nombres de las películas que tienen la misma duración
--     que la película con el título 'Dancing Fever'. Ordena los resultados
--     alfabéticamente por título de película.
-- ----------------------------------------------------------------------------
SELECT
    title
FROM film
WHERE length = (SELECT length FROM film WHERE title = 'DANCING FEVER')
    AND title <> 'DANCING FEVER'  -- excluye la propia película de referencia
ORDER BY title
;


-- ----------------------------------------------------------------------------
-- 60. Encuentra los nombres de los clientes que han alquilado al menos 7
--     películas distintas. Ordena los resultados alfabéticamente por
--     apellido.
-- ----------------------------------------------------------------------------
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    COUNT(DISTINCT i.film_id) AS peliculas_distintas
FROM customer cu
JOIN rental r ON cu.customer_id = r.customer_id
JOIN inventory i ON r.inventory_id = i.inventory_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name
HAVING COUNT(DISTINCT i.film_id) >= 7
ORDER BY cu.last_name
;


-- ----------------------------------------------------------------------------
-- 61. Encuentra la cantidad total de películas alquiladas por categoría y
--     muestra el nombre de la categoría junto con el recuento de
--     alquileres.
-- ----------------------------------------------------------------------------
SELECT
    cat.name,
    COUNT(r.rental_id) AS total_alquileres
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY cat.name
ORDER BY total_alquileres DESC
;


-- ----------------------------------------------------------------------------
-- 62. Encuentra el número de películas por categoría estrenadas en 2006.
-- ----------------------------------------------------------------------------
SELECT
    cat.name,
    COUNT(DISTINCT f.film_id) AS num_peliculas
FROM category cat
JOIN film_category fc ON cat.category_id = fc.category_id
JOIN film f ON fc.film_id = f.film_id
WHERE f.release_year = 2006
GROUP BY cat.name
ORDER BY num_peliculas DESC
;


-- ----------------------------------------------------------------------------
-- 63. Obtén todas las combinaciones posibles de trabajadores con las
--     tiendas que tenemos.
-- ----------------------------------------------------------------------------
SELECT
    st.first_name,
    st.last_name,
    s.store_id
FROM staff st
CROSS JOIN store s
ORDER BY st.staff_id, s.store_id
;


-- ----------------------------------------------------------------------------
-- 64. Encuentra la cantidad total de películas alquiladas por cada cliente
--     y muestra el ID del cliente, su nombre y apellido junto con la
--     cantidad de películas alquiladas.
-- ----------------------------------------------------------------------------
SELECT
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    COUNT(r.rental_id) AS peliculas_alquiladas
FROM customer cu
LEFT JOIN rental r ON cu.customer_id = r.customer_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name
ORDER BY peliculas_alquiladas DESC
;
