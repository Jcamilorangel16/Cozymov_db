-- COZYMOV_DB | Entrega 3
-- PRUEBAS FUNCIONALES. Ejecutar sentencia por sentencia donde se indique ERROR ESPERADO.

-- A. Funciones de negocio.
SELECT fn_cupos_disponibles(1) AS cupos_disponibles_viaje_1;
SELECT * FROM fn_reputacion_usuario(1);

-- B. Procedimiento exitoso (usuario 4 y viaje 1 son compatibles con los datos semilla).
CALL sp_reservar_viaje(4, 1);

-- Comprobar que el cupo disminuyó y que el trigger AFTER dejó auditoría.
SELECT id_viaje, cupos_disponibles FROM viaje WHERE id_viaje = 1;
SELECT * FROM auditoria_reserva WHERE id_viaje = 1 ORDER BY id_auditoria DESC LIMIT 3;

-- Cancelar la reserva creada para restaurar los datos semilla.
DO $$
DECLARE
    v_id_reserva bigint;
BEGIN
    SELECT rv.id_reserva INTO v_id_reserva
    FROM reserva_viaje rv
    WHERE rv.id_viaje = 1 AND rv.id_pasajero = 4 AND rv.estado = 'activa';
    IF v_id_reserva IS NOT NULL THEN
        CALL sp_cancelar_reserva(v_id_reserva, 4);
    END IF;
END;
$$;

-- C. ERRORES ESPERADOS: ejecutar estas instrucciones UNA A LA VEZ.
-- Cada una debe generar una excepción clara; después de cada error, ejecutar ROLLBACK
-- si el cliente dejó la transacción en estado abortado.

-- ERROR ESPERADO 1: usuario inexistente.
CALL sp_reservar_viaje(99999, 1);

-- ERROR ESPERADO 2: el conductor no puede reservar su propio viaje.
CALL sp_reservar_viaje(1, 1);

-- ERROR ESPERADO 3: reserva inexistente.
CALL sp_cancelar_reserva(99999, 4);

-- ERROR ESPERADO 4: el trigger BEFORE rechaza la reserva del conductor como pasajero.
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 1, now()::timestamp without time zone, 'activa');


-- ERROR ESPERADO 5: una reserva nueva no puede crearse directamente como completada.
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 4, now()::timestamp without time zone, 'completada');

-- D. Trigger BEFORE de calificación: ERROR ESPERADO al intentar calificar una reserva
-- con usuarios que no son los dos participantes de esa reserva.
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion, comentario)
VALUES (1, 4, 5, 5, 'Prueba de participantes inválidos');

-- E. Trigger BEFORE: una reserva completada es terminal (ERROR ESPERADO).
UPDATE reserva_viaje SET estado = 'activa' WHERE id_reserva = 1;

-- F. Trigger AFTER: consultar la bitácora generada por la inserción y cancelación anteriores.
SELECT id_auditoria, id_reserva, id_viaje, operacion, estado_anterior, estado_nuevo,
       usuario_sesion, rol_efectivo, fecha_evento
FROM auditoria_reserva
ORDER BY id_auditoria DESC
LIMIT 20;

-- G. Validación diferida de especialización.
-- Este bloque debe fallar al COMMIT porque el vehículo nuevo no tiene subtipo.
-- Ejecutar de forma aislada; tras el error, ejecutar ROLLBACK.
BEGIN;
INSERT INTO vehiculo (id_usuario, tipo, modelo, capacidad)
VALUES (1, 'automovil', 'VEHICULO_PRUEBA_SIN_SUBTIPO', 4);
COMMIT;

-- H. Completar una reserva: solo puede hacerlo el conductor del viaje.
-- La transacción se revierte para conservar los datos semilla; aun así permite
-- comprobar el cambio de estado y la auditoría dentro de la misma sesión.
BEGIN;
CALL sp_reservar_viaje(4, 1);
CALL sp_completar_reserva(
    (SELECT rv.id_reserva FROM reserva_viaje AS rv
     WHERE rv.id_viaje = 1 AND rv.id_pasajero = 4 AND rv.estado = 'activa'),
    1
);
SELECT id_reserva, id_viaje, id_pasajero, estado
FROM reserva_viaje
WHERE id_viaje = 1 AND id_pasajero = 4;
SELECT id_reserva, operacion, estado_anterior, estado_nuevo
FROM auditoria_reserva
WHERE id_viaje = 1
ORDER BY id_auditoria DESC
LIMIT 5;
ROLLBACK;

-- ERROR ESPERADO: el usuario 3 no es el conductor del viaje 1 (conductor 1).
-- Ejecutar de forma aislada dentro de una transacción y luego hacer ROLLBACK.
BEGIN;
CALL sp_completar_reserva(1, 3);
ROLLBACK;
