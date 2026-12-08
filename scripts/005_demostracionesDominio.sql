-- Demostracion de restricciones. Ejecutar despues de 004, UNA sentencia a la vez:
-- todas deben ser rechazadas por el servidor.
-- (La edad minima y el costo no negativo los valida el backend, no la base de datos.)

-- ck_vehiculo_tipo: tipo de vehiculo no admitido
INSERT INTO vehiculo (id_usuario, tipo, modelo, capacidad) VALUES (1, 'camion', 'Prueba', 2);

-- ck_automovil_numero_puertas: solo 2, 3, 4 o 5
UPDATE automovil SET numero_puertas = 7 WHERE id_vehiculo = 1;

-- CK_calificacion_puntuacion: entre 1 y 5
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion) VALUES (1, 2, 1, 9);

-- ck_reporte_distintos: nadie puede reportarse a si mismo
INSERT INTO reporte (id_viaje, id_reportador, id_reportado, rol_reportado, motivo, fecha_creacion, fecha_actualizacion)
VALUES (1, 1, 1, 'conductor', 'otro', now(), now());

-- Indice unico parcial: un pasajero no puede tener dos reservas activas
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado) VALUES (1, 2, now(), 'activa');

-- Llave foranea RESTRICT: no se puede borrar un usuario con viajes
DELETE FROM "Usuarios" WHERE "IdPersonas" = 1;
