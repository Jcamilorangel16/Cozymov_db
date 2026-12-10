-- COZYMOV_DB | Entrega 3
-- PRUEBAS DE INTEGRIDAD: todas las sentencias marcadas deben FALLAR.
-- Ejecutar una sentencia a la vez en una base de prueba. No ejecutar el archivo entero
-- dentro de una única transacción, porque los errores abortan la transacción actual.

-- 1. Cédula duplicada (debe fallar por UX_Usuarios_Cedula_Normalizada).
INSERT INTO "Usuarios"
("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido", "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro)
VALUES
('DEMO-COZ-0001', 'Usuario', '', 'Duplicado', 'Prueba', 25, 'duplicado1@ejemplo.test', 'AA==', 'usuario', 'Prueba', now());

-- 2. Correo duplicado ignorando mayúsculas (debe fallar por UX_Usuarios_Correo_Normalizado).
INSERT INTO "Usuarios"
("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido", "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro)
VALUES
('9999999999', 'Usuario', '', 'Duplicado', 'Correo', 25, 'USUARIO1@cozymov.test', 'AA==', 'usuario', 'Prueba', now());

-- 3. Cédula vacía (debe fallar por CHECK).
INSERT INTO "Usuarios"
("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido", "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro)
VALUES
('   ', 'Usuario', '', 'Sin', 'Cedula', 25, 'sin.cedula@ejemplo.test', 'AA==', 'usuario', 'Prueba', now());

-- 4. Costo negativo (debe fallar por ck_viaje_costo_no_negativo).
UPDATE viaje SET costo = -1 WHERE id_viaje = 1;

-- 5. Cupos negativos (debe fallar por ck_viaje_cupos_no_negativos).
UPDATE viaje SET cupos_disponibles = -1 WHERE id_viaje = 1;

-- 6. Capacidad cero (debe fallar por ck_vehiculo_capacidad_positiva).
INSERT INTO vehiculo (id_usuario, tipo, modelo, capacidad)
VALUES (1, 'automovil', 'CAPACIDAD_INVALIDA', 0);

-- 7. Presupuesto negativo (debe fallar por ck_solicitud_presupuesto_no_negativo).
UPDATE solicitud SET presupuesto = -1 WHERE id_solicitud = 1;

-- 8. Estado de reserva no admitido (debe fallar por ck_reserva_viaje_estado).
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 4, now()::timestamp without time zone, 'en_revision');

-- 9. Latitud fuera del rango (debe fallar por ck_ruta_latitudes).
INSERT INTO ruta (origen, destino, lat_origen, lon_origen, lat_destino, lon_destino)
VALUES ('Punto inválido', 'Destino', 91, -73, 10, -73);

-- 10. Reporte con viaje inexistente (debe fallar por FK_reporte_viaje_id_viaje).
INSERT INTO reporte (id_viaje, id_reportador, id_reportado, rol_reportado, motivo, fecha_creacion, fecha_actualizacion)
VALUES (999999, 2, 5, 'conductor', 'otro', now(), now());

-- 11. Notificación con viaje inexistente (debe fallar por FK de id_viaje).
INSERT INTO notificacion (id_usuario, tipo, id_viaje, fecha)
VALUES (1, 'viaje-cancelado', 999999, now());

-- 12. Notificación con actor inexistente (debe fallar por FK de id_actor).
INSERT INTO notificacion (id_usuario, tipo, id_actor, fecha)
VALUES (1, 'viaje-cancelado', 999999, now());

-- 13. Calificación fuera del rango (debe fallar por CK_calificacion_puntuacion).
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion)
VALUES (1, 2, 1, 9);

-- 14. Autocalificación (debe fallar por ck_calificacion_evaluadores_distintos).
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion)
VALUES (1, 2, 2, 5);

-- 15. Duplicación de la misma dirección de calificación (debe fallar por índice UNIQUE).
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion)
VALUES (1, 2, 1, 4);

-- 16. Reporte del usuario contra sí mismo (debe fallar por ck_reporte_distintos).
INSERT INTO reporte (id_viaje, id_reportador, id_reportado, rol_reportado, motivo, fecha_creacion, fecha_actualizacion)
VALUES (1, 1, 1, 'conductor', 'otro', now(), now());

-- 17. Segunda reserva activa del pasajero 2 (debe fallar por índice único parcial original).
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 2, now()::timestamp without time zone, 'activa');

-- 18. Eliminar usuario 1 (debe fallar por FK RESTRICT porque tiene viajes/vehículos).
DELETE FROM "Usuarios" WHERE "IdPersonas" = 1;
