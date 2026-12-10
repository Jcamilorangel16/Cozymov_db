# Cozymov_db — Entrega 3 (paquete de implementación SQL)

Este repositorio contiene la versión separada y complementada del esquema de Cozymov_db para preparar la tercera entrega del Proyecto Integrador de Bases de Datos I.

## Carpetas

- `sql/`: esquema base, datos semilla, restricciones, funciones, procedimientos, triggers, vista, roles, consultas, índice operativo, evidencia de índice e historial EF opcional.
- `pruebas/`: pruebas de integridad, funciones/procedimientos/triggers, transacciones, tres roles de acceso, concurrencia con dos sesiones y comportamiento ON DELETE SET NULL.
- `docs/`: EER, esquema relacional, diccionario, normalización y respaldo/restauración.
- `docs/DIAGRAMA_EER.svg`, `docs/DIAGRAMA_EER.png`, `docs/DIAGRAMA_EER.dot` y `docs/DIAGRAMA_EER.mmd`: diagrama EER renderizado y fuentes editables.
- `pruebas/10_prueba_rol_administracion.sql`: prueba aislada de privilegios de moderación/verificación con ROLLBACK.

## Inicio rápido

en orden `001` → `002` → `003` → `004` → `005`. Los archivos de consultas, benchmark, historial EF y pruebas se ejecutan en momentos separados. Las pruebas 00 a 10 incluyen una demostración específica del perfil `cozymov_admin`.

## Notas de versión

- `docs/RELEASE_NOTES_v3.md` y `docs/RELEASE_NOTES_v4.md`: historial de cambios de seguridad, instalación y validación.

## Principios aplicados

- Se conservaron las mayúsculas y los identificadores que originalmente estaban delimitados por comillas dobles.
- No se sustituyeron entidades del modelo original por un diseño diferente.
- Se añadieron controles de integridad donde la estructura proporcionada evidenciaba referencias o reglas sin protección suficiente.
- Los procedimientos concentran la creación, cancelación y finalización de reservas; un trigger BEFORE actualiza cupos atómicamente y un procedimiento controlado permite al conductor completar una reserva activa.
- Un trigger AFTER conserva una bitácora de operaciones de reserva sin copiar datos personales directos.
- El rol de análisis recibe acceso únicamente a una vista agregada; un rol separado de administración/moderación trabaja mediante vistas limitadas y actualizaciones por columnas.
- Las rutinas privilegiadas de reserva y auditoría usan `search_path = pg_catalog, public, pg_temp` y pertenecen a `cozymov_owner` (`NOLOGIN`), con permisos por columna y acceso limitado a sus dos secuencias internas. Las vistas pertenecen a `cozymov_view_owner` (`NOLOGIN`), con SELECT limitado a las columnas necesarias; no dependen del superusuario instalador al consultarse. Además, se revoca explícitamente CREATE sobre `public` al rol PUBLIC para reducir el riesgo de sustitución de objetos en `SECURITY DEFINER`.
- No se incluyen contraseñas reales ni datos personales reales.
