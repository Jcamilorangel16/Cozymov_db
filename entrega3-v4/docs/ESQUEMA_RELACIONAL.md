# Esquema relacional y políticas referenciales — Cozymov_db

Los nombres entre comillas dobles deben conservarse exactamente en PostgreSQL. `PK` identifica la clave primaria; `FK` identifica una clave foránea. En el diagrama EER, `NN` indica NOT NULL y `UQ` una regla única. El archivo Mermaid muestra cardinalidades; el SVG/DOT contiene los atributos físicos completos.

| Relación | Clave primaria | Claves foráneas y política ON DELETE | Claves alternas / restricciones destacadas |
|---|---|---|---|
| `"Usuarios"` | `"IdPersonas"` | — | `Cedula` y `Correo` tienen índices únicos normalizados en la migración 003. |
| `identidad_externa` | `id_identidad` | `id_usuario → Usuarios.IdPersonas (CASCADE)` | UNIQUE `(proveedor, sub)`. |
| `ruta` | `id_ruta` | — | CHECK de rangos geográficos en 003. |
| `telefono_usuario` | `id_telefono` | `id_usuario → Usuarios.IdPersonas (CASCADE)` | UNIQUE `(id_usuario, telefono)`. |
| `preferencia` | `id_usuario` | `id_usuario → Usuarios.IdPersonas (CASCADE)` | Relación 1:0..1 con usuario por PK/FK. |
| `vehiculo` | `id_vehiculo` | `id_usuario → Usuarios.IdPersonas (RESTRICT)`; `id_verificador → Usuarios.IdPersonas (SET NULL)` | CHECK de tipo y estado de verificación; capacidad positiva en 003. |
| `automovil` | `id_vehiculo` | `id_vehiculo → vehiculo.id_vehiculo (CASCADE)` | CHECK de número de puertas. |
| `moto` | `id_vehiculo` | `id_vehiculo → vehiculo.id_vehiculo (CASCADE)` | Subtipo TPT. |
| `bicicleta_electrica` | `id_vehiculo` | `id_vehiculo → vehiculo.id_vehiculo (CASCADE)` | UNIQUE de `numero_serie` cuando no es NULL; CHECK de capacidad/velocidad positiva. |
| `viaje` | `id_viaje` | `"IdUsuario" → Usuarios.IdPersonas (RESTRICT)`; `id_ruta → ruta.id_ruta (RESTRICT)` | CHECK de costo y cupos no negativos en 003. |
| `solicitud` | `id_solicitud` | `id_usuario → Usuarios.IdPersonas (RESTRICT)`; `id_ruta → ruta.id_ruta (RESTRICT)`; `id_viaje → viaje.id_viaje (SET NULL)` | Presupuesto NULL o no negativo. |
| `reserva_viaje` | `id_reserva` | `id_pasajero → Usuarios.IdPersonas (RESTRICT)`; `id_viaje → viaje.id_viaje (CASCADE)` | Índices únicos parciales originales para reservas activas; índices completos/de apoyo en 003. |
| `calificacion` | `id_calificacion` | `id_reserva → reserva_viaje.id_reserva (CASCADE)`; `id_evaluador` y `id_evaluado → Usuarios.IdPersonas (RESTRICT)` | Puntuación 1–5; evaluador distinto de evaluado; UNIQUE por reserva y dirección. |
| `"Mensajes"` | `"IdMensaje"` | `"IdEmisor"` y `"IdReceptor" → Usuarios.IdPersonas (RESTRICT)` | Índices para emisor y receptor. |
| `notificacion` | `id_notificacion` | `id_usuario → Usuarios.IdPersonas (CASCADE)`; `id_viaje → viaje.id_viaje (SET NULL)`; `id_actor → Usuarios.IdPersonas (SET NULL)` | CHECK de tipo de notificación. Las dos últimas FK se agregan en 003. |
| `reporte` | `id_reporte` | `id_reportador`, `id_reportado → Usuarios.IdPersonas (RESTRICT)`; `id_revisor → Usuarios.IdPersonas (SET NULL)`; `id_viaje → viaje.id_viaje (RESTRICT)` | UNIQUE `(id_viaje, id_reportador, id_reportado)`; CHECK de motivo, estado, rol y personas distintas. FK de viaje agregada en 003. |
| `reporte_evidencia` | `id_evidencia` | `id_reporte → reporte.id_reporte (CASCADE)` | Una evidencia por fila. |
| `auditoria_reserva` | `id_auditoria` | No tiene FK intencional hacia `reserva_viaje` o `viaje`, para conservar trazas históricas si se elimina el registro operativo. | Tabla técnica añadida en 004. |
| `"__EFMigrationsHistory"` | `"MigrationId"` | — | Tabla técnica de EF Core; no forma parte del dominio EER. |

## Relaciones y cardinalidades principales

- Un usuario puede tener cero o muchas identidades externas, teléfonos, vehículos, viajes publicados, solicitudes, reservas como pasajero, calificaciones, mensajes, notificaciones y reportes en cada rol.
- Un usuario puede tener cero o una fila de `preferencia`.
- Cada vehículo tiene un único propietario y puede tener cero o un verificador.
- Cada vehículo debe terminar la transacción con exactamente una especialización compatible (`automovil`, `moto` o `bicicleta_electrica`). Esta regla se verifica mediante constraint triggers diferidos en 004.
- Cada viaje tiene exactamente un conductor y puede tener cero o una ruta asociada (`id_ruta` admite NULL).
- Una ruta puede estar asociada con cero o muchos viajes y solicitudes.
- Cada solicitud pertenece a un usuario y una ruta, y puede quedar vinculada a cero o un viaje.
- Cada reserva pertenece a un viaje y un pasajero. Un viaje puede tener muchas reservas.
- Una reserva puede tener cero o varias calificaciones; el trigger valida que evaluador/evaluado sean el pasajero y el conductor de una reserva completada.
- Un reporte corresponde a un viaje, tiene un reportador, un reportado y puede tener un revisor y varias evidencias.

## Consideraciones

1. El índice parcial `(id_pasajero, estado) WHERE estado='activa'` limita a una reserva activa por pasajero en toda la plataforma, no solo por viaje. Se conserva porque estaba en el script original.
2. La tabla `auditoria_reserva` almacena identificadores históricos sin FK para evitar que la eliminación de datos operativos borre o bloquee la bitácora. Debe aplicarse una política de retención y acceso.
3. Las relaciones de mensajes con usuarios y las relaciones de reportes con personas son dos vínculos distintos hacia la misma tabla; deben distinguirse por su rol semántico.
4. `__EFMigrationsHistory` no se representa como entidad de negocio en el diagrama EER.
