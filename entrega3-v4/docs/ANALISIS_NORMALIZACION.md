# Auditoría de dependencias funcionales y normalización — Cozymov_db

## Criterio de análisis

El análisis se realiza sobre las tablas del esquema y las restricciones incorporadas en `sql/003_integridad_y_reglas.sql` y `sql/004_funciones_procedimientos_triggers.sql`. Se distinguen:

- **DF declaradas/enforced:** derivadas de PK, UNIQUE e invariantes implementadas.
- **DF de negocio por confirmar:** podrían existir por las reglas de la aplicación, pero el DDL no las garantiza por sí solo.
- **Claves parciales:** índices UNIQUE parciales que solo restringen filas bajo una condición, por ejemplo `estado = 'activa'`; no se tratan como claves candidatas de toda la tabla.

La clasificación BCNF se expresa respecto a las DF documentadas. Una forma normal no puede certificarse de manera absoluta si el negocio tiene dependencias adicionales que no están en el esquema o en las reglas entregadas.

## Definiciones usadas

- **1FN:** cada atributo contiene un valor atómico para el dominio definido; no hay listas de valores en una celda.
- **2FN:** está en 1FN y ningún atributo no primo depende de una parte propia de una clave candidata compuesta.
- **3FN:** está en 2FN y, para cada DF no trivial `X → A`, `X` es superclave o `A` es atributo primo.
- **BCNF:** para toda DF no trivial `X → Y`, `X` debe ser superclave.

## Tabla por tabla

| Tabla | Clave primaria y claves alternativas | Dependencias funcionales relevantes | Evaluación 1FN / 2FN / 3FN / BCNF |
|---|---|---|---|
| `"Usuarios"` | PK `IdPersonas`; índices únicos normalizados para `Cedula` y `Correo` | `IdPersonas →` todos los demás atributos. También `Cedula →` resto y `Correo →` resto, bajo la regla de unicidad incorporada. | 1FN: columnas escalares. 2FN: las claves candidatas son simples. 3FN/BCNF: cumple bajo las DF declaradas. **Pendiente de confirmar:** si `rol` determina `es_administrador` o viceversa; si ambos representan la misma clasificación, existe redundancia semántica que debe resolverse/documentarse. |
| `identidad_externa` | PK `id_identidad`; clave alternativa `(proveedor, sub)` | `id_identidad → id_usuario, proveedor, sub, fecha_vinculacion`; `(proveedor, sub) →` todos los atributos. | 1FN: valores escalares. 2FN: no se conoce dependencia parcial de `proveedor` o `sub` por separado. 3FN/BCNF bajo las DF declaradas. |
| `ruta` | PK `id_ruta` | `id_ruta → origen, destino, lat_origen, lon_origen, lat_destino, lon_destino`. | 1FN: ubicaciones y coordenadas se guardan como valores escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas; no se ha establecido que el par origen-destino sea único. |
| `telefono_usuario` | PK `id_telefono`; clave alternativa `(id_usuario, telefono)` | `id_telefono → id_usuario, telefono`; `(id_usuario, telefono) → id_telefono`. | 1FN: un teléfono por fila, lo que evita almacenar múltiples teléfonos en una columna de usuario. 2FN: la clave alternativa compuesta no presenta una DF parcial no clave declarada. 3FN/BCNF bajo las DF declaradas. |
| `preferencia` | PK `id_usuario` | `id_usuario → prioridad_costo, prioridad_tiempo, preferir_compartir`. | 1FN: atributos escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. |
| `vehiculo` | PK `id_vehiculo` | `id_vehiculo → marca, tipo, modelo, capacidad, fotos, id_usuario, estado_verificacion, nota_verificacion, id_verificador y fechas`. | 1FN: columnas escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. La especialización se separa en tablas 1:1 para evitar columnas específicas llenas de NULL. |
| `automovil` | PK/FK `id_vehiculo` | `id_vehiculo → numero_puertas, placa, fotos y documentos`. | 1FN: atributos escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. Su dependencia con `vehiculo` es 1:1 por PK/FK. |
| `moto` | PK/FK `id_vehiculo` | `id_vehiculo → modalidad, placa, fotos y documentos`. | 1FN: atributos escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. Su dependencia con `vehiculo` es 1:1 por PK/FK. |
| `bicicleta_electrica` | PK/FK `id_vehiculo`; `numero_serie` tiene UNIQUE cuando se informa | `id_vehiculo → numero_serie, velocidad_maxima, capacidad_peso, capacidad_vehicular, casco, chaleco, luces`. | 1FN: atributos escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. Como `numero_serie` admite NULL, el índice UNIQUE permite varios NULL y no constituye una clave candidata total sin imponer NOT NULL. |
| `viaje` | PK `id_viaje` | `id_viaje → IdUsuario, id_ruta, origen, destino, punto_encuentro, informacion_adicional, fecha_hora_salida, costo, cupos_disponibles, estado`. | 1FN: atributos escalares. 2FN: clave simple. 3FN/BCNF **condicional**. `origen` y `destino` se conservan como datos del viaje/instantánea. Si el negocio exige que siempre sean idénticos a `ruta.origen` y `ruta.destino`, entonces `id_ruta → origen, destino` sería una DF adicional con determinante que no es clave de `viaje`; habría redundancia y una posible violación de 3FN/BCNF. La aplicación debe aclarar si son instantáneas históricas o copias sincronizadas. |
| `solicitud` | PK `id_solicitud` | `id_solicitud → id_usuario, id_ruta, fecha_hora, hora_limite, presupuesto, compartir, estado, id_viaje`. | 1FN: valores escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. **Por confirmar:** si asociar `id_viaje` obliga a que `id_ruta` coincida con la ruta de ese viaje; esa regla no está expresada en el DDL actual. |
| `reserva_viaje` | PK `id_reserva`; índices UNIQUE parciales sobre pasajero/estado y viaje/pasajero cuando `estado='activa'` | `id_reserva → id_viaje, id_pasajero, fecha_reserva, estado`. | 1FN: valores escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. Los índices parciales limitan reservas activas, pero no son claves candidatas de toda la relación porque solo aplican al subconjunto activo. |
| `calificacion` | PK `id_calificacion`; clave alternativa `(id_reserva, id_evaluador, id_evaluado)` | `id_calificacion → id_reserva, id_evaluador, id_evaluado, puntuacion, comentario`; la clave alternativa determina los demás atributos. | 1FN: valores escalares. 2FN: no se identifica dependencia parcial con las DF declaradas. 3FN/BCNF bajo la clave alternativa y la regla de participantes. El trigger valida que evaluador y evaluado sean pasajero/conductor de una reserva completada. |
| `"Mensajes"` | PK `IdMensaje` | `IdMensaje → IdEmisor, IdReceptor, Contenido, FechaHora, Leido`. | 1FN: un mensaje por fila, contenido atómico como texto. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. |
| `notificacion` | PK `id_notificacion` | `id_notificacion → id_usuario, tipo, id_viaje, id_actor, origen, destino, fecha, leida`. | 1FN: valores escalares. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. `origen` y `destino` deben tratarse como instantánea si se busca conservar el contexto histórico al cambiar o eliminar el viaje. |
| `reporte` | PK `id_reporte`; clave alternativa `(id_viaje, id_reportador, id_reportado)` por índice UNIQUE | `id_reporte →` todos los demás atributos; `(id_viaje, id_reportador, id_reportado) →` todos los atributos. | 1FN: valores escalares. 2FN: no se conoce dependencia parcial adicional. 3FN/BCNF bajo las DF declaradas. **Por confirmar:** si `rol_reportado` queda determinado por `(id_viaje, id_reportado)`, esa DF podría ser una dependencia parcial respecto de la clave compuesta alternativa y exigiría revisar el diseño. |
| `reporte_evidencia` | PK `id_evidencia` | `id_evidencia → id_reporte, ruta, content_type`. | 1FN: cada evidencia es una fila independiente. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. |
| `auditoria_reserva` | PK `id_auditoria` | `id_auditoria → id_reserva, id_viaje, operacion, estado_anterior, estado_nuevo, usuario_sesion, rol_efectivo, fecha_evento`. | 1FN: un evento por fila. 2FN: clave simple. 3FN/BCNF bajo las DF declaradas. Se omite FK a la reserva para conservar el histórico aunque la reserva desaparezca. |
| `"__EFMigrationsHistory"` | PK `MigrationId` | `MigrationId → ProductVersion`. | 1FN: valores escalares. 2FN: clave simple. 3FN/BCNF. Es una tabla técnica de EF Core, no una entidad del negocio. |

## Dependencias funcionales y decisiones que merecen explicación

### 1. Especialización de vehículos

`vehiculo` almacena atributos comunes y las tablas `automovil`, `moto` y `bicicleta_electrica` almacenan los atributos particulares. La PK del subtipo es también FK a `vehiculo`, por lo que cada fila de subtipo corresponde a una sola fila base. La restricción diferida añadida comprueba al finalizar la transacción que exista exactamente un subtipo y que coincida con `vehiculo.tipo`.

### 2. Teléfonos e identidades externas

No se almacenan varios teléfonos en una columna de `Usuarios`. Cada teléfono tiene su propia fila en `telefono_usuario`. Las identidades de proveedores externos también se separan, y `(proveedor, sub)` evita asociar la misma identidad externa más de una vez.

### 3. Instantáneas de origen y destino

`viaje`, `notificacion` y `reporte` conservan origen/destino como atributos propios. Esto puede ser deliberado para guardar el contexto que existía al crear el viaje, la notificación o el reporte. Si la aplicación, en cambio, pretende que esos campos sean siempre una copia sincronizada de `ruta`, debe definirse una única fuente de verdad y decidir si se elimina la duplicación o se mantiene mediante una regla de sincronización.

### 4. Datos personales y seguridad

La normalización no sustituye la protección de datos. Cédula, nombres, correo, contraseña, teléfonos, contenido de mensajes y enlaces/fotos pueden identificar personas. El rol de análisis recibe solo la vista agregada por mes y estado `vw_analisis_viajes`; los hash de contraseñas deben producirse en el backend y las claves reales no deben incluirse en Git.

## Conclusión de la auditoría

Con las dependencias explícitas del esquema, las tablas se apoyan en claves primarias simples y en las claves alternativas declaradas; no se observa una dependencia parcial o transitiva obligatoria en la mayoría de ellas. Las áreas que requieren confirmación de reglas de negocio antes de afirmar BCNF sin reservas son `viaje` (instantánea frente a copia de ruta), `Usuarios` (`rol` frente a `es_administrador`), `solicitud` (coherencia de ruta y viaje) y `reporte` (`rol_reportado`). Estas decisiones deben aparecer en la documentación como supuestos/compromisos, no ocultarse tras una afirmación genérica de que todas las tablas están en BCNF.
