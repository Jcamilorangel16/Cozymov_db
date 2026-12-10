-- COZYMOV_DB | Entrega 3
-- 006 - Banco de consultas de negocio (11 consultas; cubren requisitos de la guía y rúbrica).
-- Ejecutar después de los scripts 001 a 005.

-- CONSULTA 1. ¿Qué viajes activos están publicados y quién es su conductor y ruta?
-- JOIN de tres tablas: viaje, Usuarios y ruta (la ruta es opcional porque id_ruta admite NULL).
SELECT
    v.id_viaje,
    concat_ws(' ', u."PrimerNombre", NULLIF(u."SegundoNombre", ''), u."PrimerApellido", u."SegundoApellido") AS conductor,
    COALESCE(r.origen, v.origen) AS origen,
    COALESCE(r.destino, v.destino) AS destino,
    v.fecha_hora_salida,
    v.costo,
    v.cupos_disponibles
FROM viaje AS v
JOIN "Usuarios" AS u
  ON u."IdPersonas" = v."IdUsuario"
LEFT JOIN ruta AS r
  ON r.id_ruta = v.id_ruta
WHERE v.estado = 'activo'
ORDER BY v.fecha_hora_salida;

-- CONSULTA 2. ¿Qué usuarios todavía no han publicado ningún viaje?
-- LEFT JOIN + IS NULL: conserva todos los usuarios sin coincidencia en viaje.
SELECT
    u."IdPersonas",
    u."PrimerNombre",
    u."PrimerApellido",
    u."Correo"
FROM "Usuarios" AS u
LEFT JOIN viaje AS v
  ON v."IdUsuario" = u."IdPersonas"
WHERE v.id_viaje IS NULL
ORDER BY u."IdPersonas";

-- CONSULTA 3. ¿Cuántas reservas activas tiene cada viaje, incluso si no tiene ninguna?
-- La condición rv.estado = 'activa' se coloca en ON para conservar viajes sin reservas activas.
SELECT
    v.id_viaje,
    v.origen,
    v.destino,
    v.cupos_disponibles,
    COUNT(rv.id_reserva) AS reservas_activas
FROM viaje AS v
LEFT JOIN reserva_viaje AS rv
  ON rv.id_viaje = v.id_viaje
 AND rv.estado = 'activa'
GROUP BY v.id_viaje, v.origen, v.destino, v.cupos_disponibles
ORDER BY v.id_viaje;

-- CONSULTA 4. ¿Qué conductores han publicado dos o más viajes?
-- Agregación obligatoria GROUP BY + HAVING.
SELECT
    u."IdPersonas",
    concat_ws(' ', u."PrimerNombre", NULLIF(u."SegundoNombre", ''), u."PrimerApellido") AS conductor,
    COUNT(v.id_viaje) AS total_viajes
FROM "Usuarios" AS u
JOIN viaje AS v
  ON v."IdUsuario" = u."IdPersonas"
GROUP BY u."IdPersonas", u."PrimerNombre", u."SegundoNombre", u."PrimerApellido"
HAVING COUNT(v.id_viaje) >= 2
ORDER BY total_viajes DESC, u."IdPersonas";

-- CONSULTA 5. ¿Qué solicitudes siguen sin estar asociadas a un viaje?
-- CTE + LEFT JOIN. Distingue solicitudes pendientes de las que ya tienen viaje asociado.
WITH solicitudes_sin_viaje AS (
    SELECT s.id_solicitud, s.id_usuario, s.id_ruta, s.fecha_hora,
           s.hora_limite, s.presupuesto, s.compartir, s.estado
    FROM solicitud AS s
    LEFT JOIN viaje AS v
      ON v.id_viaje = s.id_viaje
    WHERE v.id_viaje IS NULL
)
SELECT
    ssv.id_solicitud,
    ssv.id_usuario,
    r.origen,
    r.destino,
    ssv.fecha_hora,
    ssv.hora_limite,
    ssv.presupuesto,
    ssv.estado
FROM solicitudes_sin_viaje AS ssv
JOIN ruta AS r
  ON r.id_ruta = ssv.id_ruta
ORDER BY ssv.fecha_hora;

-- CONSULTA 6. ¿Qué usuarios tienen una calificación promedio superior al promedio global?
-- Subconsulta escalar + agregación. El promedio se calcula sobre todas las calificaciones.
SELECT
    u."IdPersonas",
    concat_ws(' ', u."PrimerNombre", NULLIF(u."SegundoNombre", ''), u."PrimerApellido") AS usuario,
    ROUND(AVG(c.puntuacion)::numeric, 2) AS promedio_usuario,
    COUNT(c.id_calificacion) AS cantidad_evaluaciones
FROM "Usuarios" AS u
JOIN calificacion AS c
  ON c.id_evaluado = u."IdPersonas"
GROUP BY u."IdPersonas", u."PrimerNombre", u."SegundoNombre", u."PrimerApellido"
HAVING AVG(c.puntuacion) > (SELECT AVG(c2.puntuacion) FROM calificacion AS c2)
ORDER BY promedio_usuario DESC;

-- CONSULTA 7. ¿Quién reportó a quién y en qué viaje ocurrió el hecho?
-- Reúne reporte, dos roles de Usuarios y viaje.
SELECT
    rp.id_reporte,
    concat_ws(' ', rep."PrimerNombre", rep."PrimerApellido") AS reportador,
    concat_ws(' ', red."PrimerNombre", red."PrimerApellido") AS reportado,
    rp.rol_reportado,
    rp.motivo,
    rp.estado AS estado_reporte,
    v.origen,
    v.destino,
    rp.fecha_creacion
FROM reporte AS rp
JOIN "Usuarios" AS rep
  ON rep."IdPersonas" = rp.id_reportador
JOIN "Usuarios" AS red
  ON red."IdPersonas" = rp.id_reportado
JOIN viaje AS v
  ON v.id_viaje = rp.id_viaje
ORDER BY rp.fecha_creacion DESC;

-- CONSULTA 8. ¿Qué vehículos están pendientes de verificación y a qué usuario pertenecen?
SELECT
    vh.id_vehiculo,
    vh.tipo,
    vh.marca,
    vh.modelo,
    vh.estado_verificacion,
    concat_ws(' ', u."PrimerNombre", u."PrimerApellido") AS propietario
FROM vehiculo AS vh
JOIN "Usuarios" AS u
  ON u."IdPersonas" = vh.id_usuario
WHERE vh.estado_verificacion = 'pendiente'
ORDER BY vh.id_vehiculo;

-- CONSULTA 9. ¿Qué rutas tienen un costo promedio de viaje de al menos $2.500?
SELECT
    r.id_ruta,
    r.origen,
    r.destino,
    COUNT(v.id_viaje) AS viajes_publicados,
    ROUND(AVG(v.costo), 2) AS costo_promedio
FROM ruta AS r
JOIN viaje AS v
  ON v.id_ruta = r.id_ruta
GROUP BY r.id_ruta, r.origen, r.destino
HAVING AVG(v.costo) >= 2500.00
ORDER BY costo_promedio DESC;

-- CONSULTA 10. ¿Qué reservas completadas pueden consultarse con pasajero, conductor y viaje?
SELECT
    rv.id_reserva,
    rv.estado AS estado_reserva,
    rv.fecha_reserva,
    concat_ws(' ', pasajero."PrimerNombre", pasajero."PrimerApellido") AS pasajero,
    concat_ws(' ', conductor."PrimerNombre", conductor."PrimerApellido") AS conductor,
    v.origen,
    v.destino,
    v.fecha_hora_salida
FROM reserva_viaje AS rv
JOIN viaje AS v
  ON v.id_viaje = rv.id_viaje
JOIN "Usuarios" AS pasajero
  ON pasajero."IdPersonas" = rv.id_pasajero
JOIN "Usuarios" AS conductor
  ON conductor."IdPersonas" = v."IdUsuario"
WHERE rv.estado = 'completada'
ORDER BY rv.fecha_reserva;

-- CONSULTA 11. Uso de la vista restringida para análisis.
SELECT *
FROM vw_analisis_viajes
ORDER BY mes_salida;
