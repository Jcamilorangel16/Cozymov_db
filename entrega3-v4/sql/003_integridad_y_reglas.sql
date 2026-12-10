-- COZYMOV_DB | Entrega 3
-- 003 - Restricciones adicionales justificadas por la estructura y los datos semilla.
-- Ejecutar después de 001 y 002. No cambiar esta migración después de aplicarla;
-- los ajustes posteriores deben agregarse en un nuevo archivo numerado.

BEGIN;

-- Identidad de usuario: se impiden duplicados ignorando espacios externos y mayúsculas
-- en el correo. Se conservan las columnas y sus nombres originales.
ALTER TABLE "Usuarios"
    ADD CONSTRAINT ck_usuarios_cedula_no_vacia CHECK (btrim("Cedula") <> ''),
    ADD CONSTRAINT ck_usuarios_correo_no_vacio CHECK (btrim("Correo") <> '');
CREATE UNIQUE INDEX "UX_Usuarios_Cedula_Normalizada" ON "Usuarios" (btrim("Cedula"));
CREATE UNIQUE INDEX "UX_Usuarios_Correo_Normalizado" ON "Usuarios" (lower(btrim("Correo")));

-- Reglas cuantitativas explícitas: costo y presupuesto pueden ser cero, no negativos.
ALTER TABLE viaje
    ADD CONSTRAINT ck_viaje_costo_no_negativo CHECK (costo >= 0),
    ADD CONSTRAINT ck_viaje_cupos_no_negativos CHECK (cupos_disponibles >= 0);

ALTER TABLE vehiculo
    ADD CONSTRAINT ck_vehiculo_capacidad_positiva CHECK (capacidad > 0);

ALTER TABLE solicitud
    ADD CONSTRAINT ck_solicitud_presupuesto_no_negativo
    CHECK (presupuesto IS NULL OR presupuesto >= 0);

-- Estados permitidos observados en el modelo semilla y usados por los procedimientos.
-- Si el backend contiene otros literales de estado, deben incorporarse antes de aplicar.
ALTER TABLE reserva_viaje
    ADD CONSTRAINT ck_reserva_viaje_estado
    CHECK (estado IN ('activa', 'completada', 'cancelada'));

-- Coordenadas válidas en los rangos geográficos estándar.
ALTER TABLE ruta
    ADD CONSTRAINT ck_ruta_latitudes CHECK (
        lat_origen BETWEEN -90 AND 90 AND lat_destino BETWEEN -90 AND 90
    ),
    ADD CONSTRAINT ck_ruta_longitudes CHECK (
        lon_origen BETWEEN -180 AND 180 AND lon_destino BETWEEN -180 AND 180
    );

-- Una persona no puede calificarse a sí misma ni repetir la misma evaluación
-- para la misma reserva y dirección.
ALTER TABLE calificacion
    ADD CONSTRAINT ck_calificacion_evaluadores_distintos CHECK (id_evaluador <> id_evaluado);
CREATE UNIQUE INDEX "UX_calificacion_reserva_direccion"
    ON calificacion (id_reserva, id_evaluador, id_evaluado);

-- Relaciones que estaban representadas por columnas pero no protegidas por FK.
ALTER TABLE reporte
    ADD CONSTRAINT "FK_reporte_viaje_id_viaje"
    FOREIGN KEY (id_viaje) REFERENCES viaje (id_viaje) ON DELETE RESTRICT;
CREATE INDEX "IX_reporte_id_viaje" ON reporte (id_viaje);

ALTER TABLE notificacion
    ADD CONSTRAINT "FK_notificacion_viaje_id_viaje"
    FOREIGN KEY (id_viaje) REFERENCES viaje (id_viaje) ON DELETE SET NULL,
    ADD CONSTRAINT "FK_notificacion_Usuarios_id_actor"
    FOREIGN KEY (id_actor) REFERENCES "Usuarios" ("IdPersonas") ON DELETE SET NULL;

CREATE INDEX "IX_notificacion_id_viaje" ON notificacion (id_viaje);
CREATE INDEX "IX_notificacion_id_actor" ON notificacion (id_actor);
CREATE INDEX "IX_reserva_viaje_id_viaje_estado" ON reserva_viaje (id_viaje, estado);
-- Índice completo para búsquedas/FK por pasajero, incluyendo reservas históricas
-- que no aparecen en el índice UNIQUE parcial de reservas activas.
CREATE INDEX "IX_reserva_viaje_id_pasajero" ON reserva_viaje (id_pasajero);

-- Índice para búsquedas operativas de viajes por estado y fecha de salida.
CREATE INDEX ix_viaje_estado_fecha_hora ON viaje (estado, fecha_hora_salida);

COMMIT;
