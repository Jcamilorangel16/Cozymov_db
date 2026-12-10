# Plan de respaldo y restauración de Cozymov_db

## Política propuesta

- Respaldo lógico completo diario en formato custom (`pg_dump -Fc`).
- Respaldo de roles y otros objetos globales por separado (`pg_dumpall --globals-only`).
- Retención sugerida: 7 respaldos diarios y 4 respaldos semanales, ajustable a la capacidad del proyecto.
- Mantener una copia cifrada fuera del equipo donde funciona PostgreSQL.
- Realizar una restauración de prueba periódica en una base separada y registrar fecha, versión de PostgreSQL y resultado.
- No almacenar archivos de respaldo, contraseñas ni secretos de conexión dentro del repositorio Git.

## Respaldo

```bash
pg_dump -h localhost -U usuario_respaldo -d Cozymov_db -Fc -f Cozymov_db_$(date +%Y%m%d_%H%M%S).dump
pg_dumpall -h localhost -U usuario_respaldo --globals-only > roles_y_objetos_globales.sql
```

Es preferible utilizar `.pgpass`, un gestor de secretos o el mecanismo seguro de credenciales de la infraestructura. No escribir la contraseña en la línea de comandos.

## Comandos equivalentes en Windows PowerShell

```powershell
$fecha = Get-Date -Format "yyyyMMdd_HHmmss"
pg_dump -h localhost -U usuario_respaldo -d Cozymov_db -Fc -f "Cozymov_db_$fecha.dump"
pg_dumpall -h localhost -U usuario_respaldo --globals-only -f "roles_y_objetos_globales.sql"
```

La contraseña debe solicitarse mediante el mecanismo seguro de PostgreSQL o estar configurada en el gestor de credenciales del equipo; no se debe escribir en el comando ni versionarla.

## Inspección del archivo

```bash
pg_restore --list Cozymov_db_YYYYMMDD_HHMMSS.dump
```

## Restauración de prueba sobre una base vacía

1. Revisar y restaurar primero los roles/objetos globales en el servidor de pruebas. El archivo global puede contener roles y hashes de contraseñas; protegerlo y no versionarlo.
2. Crear una base de datos vacía de restauración.
3. Restaurar el volcado conservando los propietarios originales de objetos.
4. Comprobar tablas, restricciones, secuencias, vistas, funciones y triggers.
5. Ejecutar consultas funcionales y verificar recuentos de datos.

```bash
psql -h localhost -U postgres -d postgres -f roles_y_objetos_globales.sql
createdb -h localhost -U postgres Cozymov_db_restore
pg_restore --exit-on-error -h localhost -U postgres -d Cozymov_db_restore Cozymov_db_YYYYMMDD_HHMMSS.dump
```

Se recomienda conservar propietarios durante la restauración porque los procedimientos y funciones `SECURITY DEFINER` deben seguir perteneciendo a `cozymov_owner` (`NOLOGIN`) y las tres vistas restringidas deben seguir perteneciendo a `cozymov_view_owner` (`NOLOGIN`), no a un usuario superusuario ni a un propietario genérico. Si la restauración se hace con `--no-owner`, hay que reasignar explícitamente la propiedad de las cuatro rutinas privilegiadas a `cozymov_owner` y la de las tres vistas a `cozymov_view_owner`; además, se deben revalidar los GRANT por columna antes de habilitar el acceso de la aplicación.

## Verificaciones posteriores

```sql
SELECT COUNT(*) FROM "Usuarios";
SELECT COUNT(*) FROM viaje;
SELECT COUNT(*) FROM reserva_viaje;
SELECT COUNT(*) FROM calificacion;
SELECT COUNT(*) FROM auditoria_reserva;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

SELECT event_object_table, trigger_name, action_timing, event_manipulation
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;
```

La evidencia de restauración debe ser una ejecución real sobre una base vacía, con fecha, comandos utilizados y resultados verificados. La existencia del archivo `.dump` por sí sola no demuestra que la restauración funciona.
