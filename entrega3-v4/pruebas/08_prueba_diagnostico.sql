-- Diagnóstico de objetos después de la instalación. No modifica datos.

SELECT current_database() AS base_actual, version() AS version_servidor;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT table_name, COUNT(*) AS columnas
FROM information_schema.columns
WHERE table_schema = 'public'
GROUP BY table_name
ORDER BY table_name;

SELECT routine_name, routine_type, data_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND routine_name IN (
      'fn_cupos_disponibles',
      'fn_reputacion_usuario',
      'sp_reservar_viaje',
      'sp_cancelar_reserva',
      'sp_completar_reserva'
  )
ORDER BY routine_type, routine_name;

SELECT event_object_table, trigger_name, action_timing, event_manipulation,
       action_orientation
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name, event_manipulation;

SELECT rolname, rolcanlogin
FROM pg_catalog.pg_roles
WHERE rolname IN ('cozymov_owner', 'cozymov_app', 'cozymov_analista', 'cozymov_admin', 'cozymov_view_owner')
ORDER BY rolname;

SELECT * FROM public.vw_analisis_viajes ORDER BY mes_salida, estado;
SELECT COUNT(*) AS reportes_en_vista_moderacion FROM public.vw_reportes_moderacion;
SELECT COUNT(*) AS vehiculos_en_vista_verificacion FROM public.vw_vehiculos_verificacion;

SELECT 'Usuarios' AS entidad, COUNT(*) AS registros FROM public."Usuarios"
UNION ALL SELECT 'ruta', COUNT(*) FROM public.ruta
UNION ALL SELECT 'vehiculo', COUNT(*) FROM public.vehiculo
UNION ALL SELECT 'viaje', COUNT(*) FROM public.viaje
UNION ALL SELECT 'solicitud', COUNT(*) FROM public.solicitud
UNION ALL SELECT 'reserva_viaje', COUNT(*) FROM public.reserva_viaje
UNION ALL SELECT 'calificacion', COUNT(*) FROM public.calificacion
UNION ALL SELECT 'reporte', COUNT(*) FROM public.reporte;
