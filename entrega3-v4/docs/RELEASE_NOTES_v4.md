# Notas de versión — Cozymov_db Entrega 3, revisión v4

## Cambios

- Se modificó el `search_path` de las seis rutinas `SECURITY DEFINER` a `pg_catalog, public, pg_temp`, dejando explícitamente el esquema temporal al final.
- Se agregó `sp_completar_reserva(p_id_reserva, p_id_conductor)`: solo el conductor del viaje puede completar una reserva activa. Esto cierra el flujo de reserva y mantiene el control de estados sin conceder UPDATE directo al rol de aplicación.
- Se actualizo README.

## Alcance

Esta revisión mejora el endurecimiento de rutinas privilegiadas, completa el flujo de estados de reserva y añade detección temprana de requisitos del entorno. No equivale a una prueba de ejecución PostgreSQL. La sintaxis y el comportamiento deben confirmarse ejecutando el instalador y los 42 casos de prueba en PostgreSQL 16+.

- Se sincronizaron la matriz de evaluación, el guion de sustentación y el diagnóstico postinstalación para incluir el tercer procedimiento.
- La revisión estática final analizó 20 archivos SQL/PSQL: identificó tres procedimientos, seis rutinas `SECURITY DEFINER` con `search_path` configurado, siete triggers, once consultas y 42 pruebas consecutivas (P01–P42), sin inconsistencias estructurales detectadas por el validador.
