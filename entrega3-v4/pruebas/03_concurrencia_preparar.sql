-- COZYMOV_DB | Entrega 3
-- PREPARACIÓN DE LA PRUEBA CON DOS SESIONES INDEPENDIENTES.
-- Ejecutar una sola vez. El viaje de prueba tendrá un solo cupo.

DELETE FROM viaje
WHERE informacion_adicional = 'PRUEBA_CONCURRENCIA_ENTREGA3';

INSERT INTO viaje
("IdUsuario", id_ruta, origen, destino, punto_encuentro, informacion_adicional,
 fecha_hora_salida, costo, cupos_disponibles, estado)
VALUES
(1, NULL, 'ORIGEN_PRUEBA_CONCURRENCIA', 'DESTINO_PRUEBA_CONCURRENCIA',
 'PUNTO_PRUEBA', 'PRUEBA_CONCURRENCIA_ENTREGA3',
 '2027-02-01 07:00:00', 1000.00, 1, 'activo');

SELECT id_viaje, cupos_disponibles
FROM viaje
WHERE informacion_adicional = 'PRUEBA_CONCURRENCIA_ENTREGA3';

-- Las sesiones A y B localizan este mismo viaje por el marcador de informacion_adicional.
