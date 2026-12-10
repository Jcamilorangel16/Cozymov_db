-- COZYMOV_DB | Entrega 3
-- 007 - Evidencia EXPLAIN ANALYZE ANTES/DESPUÉS de un índice.
-- EJECUTAR EN UNA COPIA DE PRUEBA, no durante la operación de usuarios.
-- El benchmark genera filas ficticias dentro de una transacción y las elimina antes del COMMIT.
-- El índice creado sí permanece. Ejecutar una sola vez para conservar la comparación original.

BEGIN;

-- El DROP también queda dentro de la transacción: si la prueba falla, ROLLBACK
-- restaura el índice preexistente automáticamente.
DROP INDEX IF EXISTS public.ix_viaje_estado_fecha_hora;

-- Volumen temporal de prueba para que el planificador tenga suficiente cardinalidad.
INSERT INTO viaje
("IdUsuario", id_ruta, origen, destino, fecha_hora_salida, costo, cupos_disponibles, estado, informacion_adicional)
SELECT
    1,
    NULL,
    'ORIGEN_BENCHMARK',
    'DESTINO_BENCHMARK',
    timestamp '2027-01-01 00:00:00' + (g * interval '1 minute'),
    2500.00,
    2,
    'activo',
    'BENCHMARK_INDICE_ENTREGA3_' || g::text
FROM generate_series(1, 20000) AS g;

ANALYZE viaje;

-- PASO A: copiar/guardar esta evidencia ANTES de crear el índice.
EXPLAIN (ANALYZE, BUFFERS)
SELECT id_viaje, fecha_hora_salida, origen, destino
FROM viaje
WHERE estado = 'activo'
  AND fecha_hora_salida >= timestamp '2027-01-14 21:00:00'
ORDER BY fecha_hora_salida
LIMIT 15;

-- Índice elegido para búsquedas frecuentes por estado y fecha de salida.
CREATE INDEX ix_viaje_estado_fecha_hora
    ON viaje (estado, fecha_hora_salida);
ANALYZE viaje;

-- PASO B: copiar/guardar esta evidencia DESPUÉS de crear el índice.
EXPLAIN (ANALYZE, BUFFERS)
SELECT id_viaje, fecha_hora_salida, origen, destino
FROM viaje
WHERE estado = 'activo'
  AND fecha_hora_salida >= timestamp '2027-01-14 21:00:00'
ORDER BY fecha_hora_salida
LIMIT 15;

-- Se eliminan exclusivamente las filas temporales; el índice queda instalado.
DELETE FROM viaje
WHERE left(informacion_adicional, length('BENCHMARK_INDICE_ENTREGA3_')) = 'BENCHMARK_INDICE_ENTREGA3_';
ANALYZE viaje;

COMMIT;
