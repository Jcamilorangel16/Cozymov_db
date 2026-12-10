# Notas de versión — Cozymov_db Entrega 3, paquete v3

## Cambios incorporados en esta revisión

- Se endureció el rol `cozymov_app`: no puede cambiar el indicador `Usuarios.es_administrador`, ni modificar `vehiculo.tipo` después de la creación, ni alterar directamente reservas o cupos.
- Se añadió una comprobación explícita para los privilegios limitados del rol `cozymov_admin`: no debe modificar el contenido original del reporte ni atributos operativos del vehículo.
- Se actualizó el plan de pruebas a 40 casos identificados P01–P40.
- Se mantiene el historial de migraciones EF como archivo opcional hasta contrastar los archivos reales de migración del backend.

## Inventario de la solución

- 18 tablas originales del modelo y una tabla técnica de auditoría (`auditoria_reserva`).
- 2 funciones de negocio y 4 funciones asociadas a triggers.
- 2 procedimientos de negocio ejecutables con `CALL`.
- 7 triggers, incluidos 4 constraint triggers diferibles para las especializaciones de vehículos.
- 11 consultas de negocio.
- 11 scripts de prueba/demostración.
- 40 casos de prueba documentados.
- Documentación de esquema relacional, diccionario, normalización, requisitos, respaldo/restauración y uso de IA.
