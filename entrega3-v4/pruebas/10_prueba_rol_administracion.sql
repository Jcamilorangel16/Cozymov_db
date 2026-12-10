-- COZYMOV_DB | Entrega 3
-- Demostración aislada del rol cozymov_admin.
-- Ejecutar como superusuario/propietario o miembro autorizado de cozymov_admin.
-- Los cambios se revierten con ROLLBACK; no altera la semilla.

BEGIN;
SET LOCAL ROLE cozymov_admin;

SELECT id_reporte, nombre_reportador, nombre_reportado, motivo, estado
FROM public.vw_reportes_moderacion
ORDER BY fecha_creacion DESC;

SELECT id_vehiculo, propietario, tipo, modelo, estado_verificacion,
       placa, foto_placa, foto_licencia, doc_tecnomecanica, doc_soat,
       numero_serie, velocidad_maxima, capacidad_peso, casco, chaleco, luces
FROM public.vw_vehiculos_verificacion
ORDER BY id_vehiculo;

UPDATE public.reporte
   SET estado = 'en_revision', id_revisor = 1,
       nota_revision = 'Prueba temporal de privilegios', fecha_actualizacion = now()
 WHERE id_reporte = 1;

UPDATE public.vehiculo
   SET estado_verificacion = 'aprobado', id_verificador = 1,
       nota_verificacion = 'Prueba temporal de privilegios', fecha_verificacion = now()
 WHERE id_vehiculo = 4;

ROLLBACK;

-- Esta consulta debe ser rechazada: el rol administrador no recibe lectura
-- directa de la tabla de usuarios (solo nombres mediante vistas de moderación).
SET ROLE cozymov_admin;
SELECT * FROM public."Usuarios";
RESET ROLE;
