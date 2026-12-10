-- COZYMOV_DB | Entrega 3
-- DEMOSTRACIÓN DE COMMIT, ROLLBACK Y ROLLBACK TO SAVEPOINT.
-- Ejecutar después de 001-005 en una base de prueba con el conjunto semilla.

-- ================================================================
-- TRANSACCIÓN 1: COMMIT de una reserva real.
-- Usuario 4 no tiene reserva activa en el conjunto semilla y el viaje 1 es de usuario 1.
-- El trigger BEFORE descuenta un cupo; el trigger AFTER registra la auditoría.
BEGIN;
CALL sp_reservar_viaje(4, 1);
COMMIT;

SELECT id_reserva, id_viaje, id_pasajero, estado
FROM reserva_viaje
WHERE id_viaje = 1 AND id_pasajero = 4 AND estado = 'activa';

SELECT id_viaje, cupos_disponibles
FROM viaje
WHERE id_viaje = 1;

SELECT id_reserva, id_viaje, operacion, estado_anterior, estado_nuevo, fecha_evento
FROM auditoria_reserva
WHERE id_viaje = 1
ORDER BY id_auditoria DESC
LIMIT 5;

-- LIMPIEZA DEL EJEMPLO COMMIT: cancelar la reserva de demostración y devolver el cupo.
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

-- ================================================================
-- TRANSACCIÓN 2: ROLLBACK.
-- Se altera temporalmente el costo del viaje 1; ROLLBACK revierte el cambio.
SELECT id_viaje, costo AS costo_antes
FROM viaje WHERE id_viaje = 1;

BEGIN;
UPDATE viaje
SET costo = costo + 777.00
WHERE id_viaje = 1;

SELECT id_viaje, costo AS costo_temporal
FROM viaje WHERE id_viaje = 1;
ROLLBACK;

SELECT id_viaje, costo AS costo_despues_del_rollback
FROM viaje WHERE id_viaje = 1;

-- ================================================================
-- TRANSACCIÓN 3: SAVEPOINT y ROLLBACK TO SAVEPOINT.
-- El primer cambio se conserva; los dos cambios posteriores al SAVEPOINT se deshacen.
BEGIN;
UPDATE viaje
SET informacion_adicional = 'DEMO_SAVEPOINT_CAMBIO_QUE_SE_CONSERVA'
WHERE id_viaje = 1;

SAVEPOINT sp_mitad_operacion;

UPDATE viaje
SET costo = costo + 999.00
WHERE id_viaje = 1;

UPDATE viaje
SET punto_encuentro = 'PUNTO_QUE_DEBE_REVERTIRSE'
WHERE id_viaje = 1;

ROLLBACK TO SAVEPOINT sp_mitad_operacion;

-- Aquí debe observarse el valor de informacion_adicional actualizado,
-- el costo original y el punto_encuentro anterior al SAVEPOINT.
SELECT id_viaje, informacion_adicional, costo, punto_encuentro
FROM viaje
WHERE id_viaje = 1;

COMMIT;

-- Restauración opcional del campo de demostración:
UPDATE viaje
SET informacion_adicional = NULL
WHERE id_viaje = 1
  AND informacion_adicional = 'DEMO_SAVEPOINT_CAMBIO_QUE_SE_CONSERVA';
