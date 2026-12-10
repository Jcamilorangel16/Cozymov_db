# Diccionario de datos actualizado — Cozymov_db

Los tipos y nulabilidades corresponden a los scripts `001_esquema_base.sql` y `004_funciones_procedimientos_triggers.sql`, complementados por las restricciones de `003_integridad_y_reglas.sql`. `PK` identifica clave primaria; `FK` identifica clave foránea. Los identificadores entre comillas deben conservar exactamente su escritura.

## 1. `"Usuarios"`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `IdPersonas` | integer identity | No | PK | Identificador interno del usuario. |
| `Cedula` | varchar(20) | No | UNIQUE normalizado | Documento de identificación; no se permiten valores vacíos ni duplicados tras quitar espacios externos. |
| `PrimerNombre` | varchar(50) | No | — | Primer nombre. |
| `SegundoNombre` | varchar(50) | No | — | Segundo nombre; el modelo permite cadena vacía para representar que no se informa. |
| `PrimerApellido` | varchar(50) | No | — | Primer apellido. |
| `SegundoApellido` | varchar(50) | No | — | Segundo apellido. |
| `Edad` | integer | No | — | Edad del usuario; la edad mínima se valida en el backend según el comentario del script original. |
| `Correo` | varchar(150) | No | UNIQUE sin distinguir mayúsculas/minúsculas | Correo de acceso/contacto; no se permiten cadenas vacías. |
| `Contrasena` | varchar(255) | No | — | Hash de contraseña generado por el backend; nunca almacenar contraseña en texto plano. |
| `rol` | varchar(20) | No | — | Rol funcional de usuario definido por la aplicación. |
| `ocupacion` | varchar(50) | No | — | Ocupación declarada. |
| `foto_perfil` | varchar(500) | Sí | — | Ruta o URL de la fotografía de perfil. |
| `descripcion` | varchar(160) | Sí | — | Descripción breve del perfil. |
| `es_administrador` | boolean | No | DEFAULT FALSE | Indicador administrativo independiente del rol funcional. |
| `fechaderegistro` | timestamp with time zone | No | — | Fecha y hora de registro. |

## 2. `identidad_externa`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_identidad` | bigint identity | No | PK | Identificador de la vinculación externa. |
| `id_usuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE CASCADE | Usuario local al que pertenece la identidad. |
| `proveedor` | varchar(30) | No | — | Proveedor externo, por ejemplo Google. |
| `sub` | varchar(255) | No | UNIQUE junto con proveedor | Identificador estable del usuario emitido por el proveedor. |
| `fecha_vinculacion` | timestamp with time zone | No | — | Fecha/hora en que se vinculó la cuenta. |

## 3. `ruta`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_ruta` | bigint identity | No | PK | Identificador de la ruta guardada. |
| `origen` | varchar(200) | No | — | Nombre o descripción del punto de origen. |
| `destino` | varchar(200) | No | — | Nombre o descripción del destino. |
| `lat_origen` | numeric(9,6) | No | CHECK -90 a 90 | Latitud del origen. |
| `lon_origen` | numeric(9,6) | No | CHECK -180 a 180 | Longitud del origen. |
| `lat_destino` | numeric(9,6) | No | CHECK -90 a 90 | Latitud del destino. |
| `lon_destino` | numeric(9,6) | No | CHECK -180 a 180 | Longitud del destino. |

## 4. `telefono_usuario`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_telefono` | bigint identity | No | PK | Identificador del teléfono. |
| `id_usuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE CASCADE | Propietario del teléfono. |
| `telefono` | varchar(20) | No | UNIQUE con `id_usuario` | Número de contacto del usuario. |

## 5. `preferencia`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_usuario` | integer | No | PK y FK → `Usuarios.IdPersonas`, ON DELETE CASCADE | Usuario al que pertenecen las preferencias. |
| `prioridad_costo` | smallint | Sí | — | Prioridad que el usuario asigna al costo. |
| `prioridad_tiempo` | smallint | Sí | — | Prioridad que el usuario asigna al tiempo. |
| `preferir_compartir` | boolean | Sí | — | Preferencia declarada de compartir viaje. |

## 6. `vehiculo`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_vehiculo` | bigint identity | No | PK | Identificador del vehículo. |
| `marca` | varchar(100) | Sí | — | Marca del vehículo. |
| `tipo` | varchar(30) | No | CHECK automovil/moto/bicicleta_electrica | Discriminador de la especialización. |
| `modelo` | varchar(50) | No | — | Modelo o referencia del vehículo. |
| `capacidad` | integer | No | CHECK > 0 | Capacidad registrada; el significado exacto (incluye o no conductor) debe confirmarse con el negocio. |
| `foto_frontal` | varchar(500) | Sí | — | Ruta o URL de fotografía frontal. |
| `foto_lateral` | varchar(500) | Sí | — | Ruta o URL de fotografía lateral. |
| `id_usuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Propietario/usuario asociado al vehículo. |
| `estado_verificacion` | varchar(20) | No | DEFAULT pendiente; CHECK pendiente/aprobado/rechazado | Estado de revisión del vehículo. |
| `nota_verificacion` | varchar(500) | Sí | — | Observación del proceso de verificación. |
| `id_verificador` | integer | Sí | FK → `Usuarios.IdPersonas`, ON DELETE SET NULL | Usuario que verificó el vehículo. |
| `fecha_verificacion` | timestamp without time zone | Sí | — | Fecha/hora de revisión. |
| `fecha_registro` | timestamp without time zone | Sí | — | Fecha/hora de registro del vehículo. |

## 7. `automovil`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_vehiculo` | bigint | No | PK y FK → `vehiculo.id_vehiculo`, ON DELETE CASCADE | Identificador compartido con la entidad base. |
| `numero_puertas` | smallint | No | CHECK 2, 3, 4 o 5 | Número de puertas del automóvil. |
| `placa` | varchar(10) | Sí | — | Placa registrada. |
| `foto_placa` | varchar(500) | Sí | — | Ruta o URL de foto de placa. |
| `foto_licencia` | varchar(500) | Sí | — | Ruta o URL de licencia. |
| `doc_tecnomecanica` | varchar(500) | Sí | — | Ruta o URL del documento técnico-mecánico. |
| `doc_soat` | varchar(500) | Sí | — | Ruta o URL del SOAT. |

## 8. `moto`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_vehiculo` | bigint | No | PK y FK → `vehiculo.id_vehiculo`, ON DELETE CASCADE | Identificador compartido con la entidad base. |
| `modalidad` | varchar(20) | No | — | Modalidad registrada para la motocicleta. |
| `placa` | varchar(10) | Sí | — | Placa de la motocicleta. |
| `foto_placa` | varchar(500) | Sí | — | Ruta o URL de foto de placa. |
| `foto_licencia` | varchar(500) | Sí | — | Ruta o URL de licencia. |
| `doc_tecnomecanica` | varchar(500) | Sí | — | Ruta o URL del documento técnico-mecánico. |
| `doc_soat` | varchar(500) | Sí | — | Ruta o URL del SOAT. |

## 9. `bicicleta_electrica`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_vehiculo` | bigint | No | PK y FK → `vehiculo.id_vehiculo`, ON DELETE CASCADE | Identificador compartido con la entidad base. |
| `numero_serie` | varchar(100) | Sí | UNIQUE cuando está informado | Número de serie. |
| `velocidad_maxima` | numeric(5,2) | Sí | CHECK > 0 cuando no es NULL | Velocidad máxima declarada. |
| `capacidad_peso` | numeric(6,2) | Sí | CHECK > 0 cuando no es NULL | Capacidad de peso declarada. |
| `capacidad_vehicular` | boolean | No | DEFAULT FALSE | Indicador de capacidad vehicular adicional. |
| `casco` | boolean | No | DEFAULT FALSE | Disponibilidad de casco. |
| `chaleco` | boolean | No | DEFAULT FALSE | Disponibilidad de chaleco. |
| `luces` | boolean | No | DEFAULT FALSE | Disponibilidad de luces. |

## 10. `viaje`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_viaje` | bigint identity | No | PK | Identificador del viaje publicado. |
| `IdUsuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Conductor/usuario que publica el viaje. Se conserva mayúscula por estar delimitado. |
| `id_ruta` | bigint | Sí | FK → `ruta.id_ruta`, ON DELETE RESTRICT | Ruta asociada, si se selecciona una ruta guardada. |
| `origen` | varchar(200) | Sí | — | Origen mostrado/guardado para el viaje. |
| `destino` | varchar(200) | Sí | — | Destino mostrado/guardado para el viaje. |
| `punto_encuentro` | varchar(200) | Sí | — | Punto donde se encuentran conductor y pasajeros. |
| `informacion_adicional` | varchar(500) | Sí | — | Observaciones del viaje. |
| `fecha_hora_salida` | timestamp without time zone | No | — | Fecha y hora programada de salida. |
| `costo` | numeric(10,2) | No | CHECK >= 0 | Costo del trayecto; cero está permitido. |
| `cupos_disponibles` | integer | No | CHECK >= 0 | Cantidad actual de cupos libres. |
| `estado` | varchar(20) | No | — | Estado del viaje; el conjunto completo de valores válidos debe confirmarse en backend. |

## 11. `solicitud`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_solicitud` | bigint identity | No | PK | Identificador de solicitud de transporte. |
| `id_usuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que realiza la solicitud. |
| `id_ruta` | bigint | No | FK → `ruta.id_ruta`, ON DELETE RESTRICT | Ruta que requiere el usuario. |
| `fecha_hora` | timestamp without time zone | No | — | Fecha y hora de creación/registro de la solicitud. |
| `hora_limite` | time without time zone | Sí | — | Hora límite o preferida indicada. |
| `presupuesto` | numeric(10,2) | Sí | CHECK NULL o >= 0 | Presupuesto declarado. |
| `compartir` | boolean | No | — | Indica si el usuario acepta compartir. |
| `estado` | varchar(20) | No | DEFAULT pendiente | Estado de la solicitud. |
| `id_viaje` | bigint | Sí | FK → `viaje.id_viaje`, ON DELETE SET NULL | Viaje asociado si la solicitud se vincula con uno. |

## 12. `reserva_viaje`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_reserva` | bigint identity | No | PK | Identificador de la reserva. |
| `id_viaje` | bigint | No | FK → `viaje.id_viaje`, ON DELETE CASCADE | Viaje reservado. |
| `id_pasajero` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario pasajero. |
| `fecha_reserva` | timestamp without time zone | No | — | Fecha y hora de la reserva. |
| `estado` | varchar(20) | No | CHECK: `activa`, `completada`, `cancelada`; índices únicos parciales para activa | Estado de la reserva. El backend debe usar los mismos literales. |

## 13. `calificacion`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_calificacion` | bigint identity | No | PK | Identificador de la evaluación. |
| `id_reserva` | bigint | No | FK → `reserva_viaje.id_reserva`, ON DELETE CASCADE | Reserva evaluada. |
| `id_evaluador` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que entrega la calificación. |
| `id_evaluado` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que recibe la calificación. |
| `puntuacion` | smallint | No | CHECK 1–5 | Puntuación otorgada. |
| `comentario` | varchar(500) | Sí | — | Comentario opcional de la evaluación. |

## 14. `"Mensajes"`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `IdMensaje` | integer identity | No | PK | Identificador del mensaje. |
| `IdEmisor` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que envía el mensaje. |
| `IdReceptor` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que recibe el mensaje. |
| `Contenido` | varchar(500) | No | — | Texto del mensaje. |
| `FechaHora` | timestamp with time zone | No | — | Fecha/hora del envío. |
| `Leido` | boolean | No | DEFAULT FALSE | Indica si el mensaje fue leído. |

## 15. `notificacion`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_notificacion` | bigint identity | No | PK | Identificador de notificación. |
| `id_usuario` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE CASCADE | Usuario destinatario. |
| `tipo` | varchar(40) | No | CHECK de tipos definidos | Tipo de notificación (`reserva-cancelada` o `viaje-cancelado` en el DDL entregado). |
| `id_viaje` | bigint | Sí | FK → `viaje.id_viaje`, ON DELETE SET NULL | Viaje relacionado, si existe. |
| `id_actor` | integer | Sí | FK → `Usuarios.IdPersonas`, ON DELETE SET NULL | Usuario que originó la acción, si aplica. |
| `origen` | varchar(200) | Sí | — | Origen conservado en el evento. |
| `destino` | varchar(200) | Sí | — | Destino conservado en el evento. |
| `fecha` | timestamp without time zone | No | — | Fecha/hora del evento. |
| `leida` | boolean | No | DEFAULT FALSE | Indica si fue leída. |

## 16. `reporte`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_reporte` | bigint identity | No | PK | Identificador del reporte. |
| `id_viaje` | bigint | No | FK → `viaje.id_viaje`, ON DELETE RESTRICT | Viaje en el que ocurrió el hecho. |
| `id_reportador` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario que crea el reporte. |
| `id_reportado` | integer | No | FK → `Usuarios.IdPersonas`, ON DELETE RESTRICT | Usuario reportado. |
| `rol_reportado` | varchar(20) | No | CHECK conductor/pasajero | Rol del usuario reportado en ese viaje. |
| `motivo` | varchar(40) | No | CHECK de motivos del DDL | Categoría del motivo del reporte. |
| `descripcion` | varchar(500) | Sí | — | Descripción complementaria. |
| `estado` | varchar(20) | No | DEFAULT pendiente; CHECK de estados | Estado de revisión. |
| `origen` | varchar(200) | Sí | — | Origen conservado como contexto del viaje. |
| `destino` | varchar(200) | Sí | — | Destino conservado como contexto del viaje. |
| `fecha_viaje` | timestamp without time zone | Sí | — | Fecha de ocurrencia del viaje. |
| `fecha_creacion` | timestamp without time zone | No | — | Fecha de creación del reporte. |
| `fecha_actualizacion` | timestamp without time zone | No | — | Última actualización del reporte. |
| `id_revisor` | integer | Sí | FK → `Usuarios.IdPersonas`, ON DELETE SET NULL | Usuario que revisa el reporte. |
| `nota_revision` | varchar(500) | Sí | — | Comentario del revisor. |

## 17. `reporte_evidencia`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_evidencia` | bigint identity | No | PK | Identificador de evidencia adjunta. |
| `id_reporte` | bigint | No | FK → `reporte.id_reporte`, ON DELETE CASCADE | Reporte al que pertenece la evidencia. |
| `ruta` | varchar(300) | No | — | Ruta o ubicación del archivo. |
| `content_type` | varchar(40) | No | — | Tipo MIME del archivo. |

## 18. `auditoria_reserva` (tabla adicional de auditoría)

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `id_auditoria` | bigint identity | No | PK | Identificador del evento de auditoría. |
| `id_reserva` | bigint | No | Sin FK intencional | Identificador de la reserva afectada; se conserva aunque se elimine el registro operativo. |
| `id_viaje` | bigint | No | Sin FK intencional | Identificador del viaje relacionado. |
| `operacion` | varchar(10) | No | CHECK INSERT/UPDATE | Operación que originó el evento. |
| `estado_anterior` | varchar(20) | Sí | — | Estado previo, NULL para inserción. |
| `estado_nuevo` | varchar(20) | Sí | — | Estado después de la operación. |
| `usuario_sesion` | text | No | — | Usuario de conexión (`session_user`). |
| `rol_efectivo` | text | No | — | Rol efectivo durante la operación (`current_user`). |
| `fecha_evento` | timestamp with time zone | No | DEFAULT clock_timestamp() | Momento del evento. |

## 19. `"__EFMigrationsHistory"`

| Columna | Tipo | Nulo | Clave / regla | Significado |
|---|---|---:|---|---|
| `MigrationId` | varchar(150) | No | PK | Identificador de una migración de EF Core. |
| `ProductVersion` | varchar(32) | No | — | Versión de EF Core que aplicó la migración. |

## Columnas que requieren protección especial

`Usuarios.Cedula`, nombres, apellidos, correo, contraseña hash, teléfonos, mensajes, fotografías, identificadores externos (`sub`), rutas/ubicaciones que puedan asociarse a una persona e información de reportes pueden revelar datos personales. La clave `Contrasena` debe contener solo un hash robusto; no se debe conceder acceso de análisis a la tabla `Usuarios`. La vista `vw_analisis_viajes` agrega por mes y estado, y excluye identificadores individuales de viajes y columnas personales directas.
