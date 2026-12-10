# Explicación técnica de los componentes SQL

Este documento corresponde a la fase de explicación solicitada en el prompt: describe propósito, validaciones y efecto de cada componente implementado.

## Funciones de negocio

### `fn_cupos_disponibles(p_id_viaje bigint)`

1. Recibe el identificador del viaje mediante un parámetro con prefijo `p_`.
2. Consulta `viaje.cupos_disponibles` y guarda el valor en `v_cupos`.
3. Comprueba `FOUND`. Si la consulta no encontró un viaje, genera `RAISE EXCEPTION` con SQLSTATE `P0002`.
4. Devuelve el número de cupos.

Se usa con `SELECT fn_cupos_disponibles(1);`. Se declaró `STABLE` porque solo consulta datos y no los modifica.

### `fn_reputacion_usuario(p_id_usuario integer)`

1. Comprueba que exista el usuario en `Usuarios`.
2. Si no existe, genera una excepción con un mensaje que identifica el ID recibido.
3. Devuelve la cantidad de calificaciones recibidas y el promedio redondeado a dos decimales.
4. Si el usuario existe pero no tiene evaluaciones, la cantidad es cero y el promedio queda NULL, porque no existe un promedio matemático de cero calificaciones.

Se consulta mediante `SELECT * FROM fn_reputacion_usuario(1);`.

## Procedimientos

### `sp_reservar_viaje(p_id_usuario, p_id_viaje)`

1. Verifica que exista el usuario.
2. Busca el viaje y lo bloquea con `SELECT ... FOR UPDATE`. El bloqueo serializa las operaciones que intentan reservar cupos del mismo viaje.
3. Comprueba que exista el viaje, que esté en estado `activo`, que el usuario no sea el conductor y que haya cupos.
4. Comprueba que el pasajero no tenga otra reserva activa; el índice único parcial actúa como segunda barrera ante carreras concurrentes.
5. Inserta la reserva en estado `activa`. Un trigger BEFORE rechaza insertar directamente una reserva nueva como `completada` o `cancelada`; los estados finales se alcanzan mediante el flujo de negocio.
6. El trigger BEFORE ejecutado por el INSERT descuenta un cupo de forma condicional y atómica.
7. El trigger AFTER escribe el evento en `auditoria_reserva`.
8. Si se produce una violación de unicidad, el bloque de excepción devuelve un mensaje de negocio claro. La sentencia fallida revierte también los cambios del trigger.

No se incluye COMMIT dentro del procedimiento. La transacción la controla el cliente o el backend que lo invoca.

### `sp_cancelar_reserva(p_id_reserva, p_id_usuario)`

1. Comprueba que exista el usuario.
2. Lee el viaje asociado y bloquea primero la fila de `viaje` con `SELECT ... FOR UPDATE`.
3. Bloquea después la fila de `reserva_viaje` con `SELECT ... FOR UPDATE`, manteniendo el mismo orden que el procedimiento de reserva para reducir interbloqueos. Comprueba que la reserva exista, pertenezca al usuario recibido y esté activa.
4. Cambia el estado a `cancelada`.
5. El trigger BEFORE devuelve el cupo al viaje.
6. El trigger AFTER registra el cambio de estado en la auditoría.

El procedimiento no permite cancelar una reserva que ya esté completada o cancelada.

### `sp_completar_reserva(p_id_reserva, p_id_conductor)`

1. Comprueba que exista el usuario que solicita completar la reserva.
2. Obtiene el viaje asociado y bloquea primero la fila de `viaje`, después la reserva, con el mismo orden de bloqueo de los otros procedimientos.
3. Comprueba que el usuario recibido sea el conductor propietario del viaje.
4. Verifica que la reserva esté `activa`.
5. Cambia el estado a `completada`; no devuelve cupos porque el viaje ya utilizó esa plaza.
6. El trigger AFTER escribe el cambio en `auditoria_reserva`.

Este tercer procedimiento complementa los dos exigidos por la rúbrica. Se incluye porque el rol de aplicación no tiene UPDATE directo sobre `reserva_viaje`; sin un flujo autorizado de finalización, las reservas creadas por la aplicación no podrían alcanzar el estado que permite registrar calificaciones. El backend debe invocarlo únicamente después de comprobar que la identidad autenticada corresponde al conductor.

## Triggers

### `trg_reserva_before_validar_cupos`

- Tabla: `reserva_viaje`.
- Momento: BEFORE.
- Eventos: INSERT y UPDATE.
- Granularidad: FOR EACH ROW.
- Diferible: no; se ejecuta antes de aplicar cada fila.
- Regla: una reserva nueva solo puede insertarse como `activa`; los estados `completada` y `cancelada` no se pueden insertar directamente. Una reserva activa requiere viaje existente y activo, pasajero distinto del conductor y al menos un cupo.
- Acción: actualiza `viaje.cupos_disponibles` en la misma transacción. El predicado `cupos_disponibles > 0` evita decrementos por debajo de cero. En la cancelación devuelve un cupo.

La lógica es necesaria porque la disponibilidad depende de otra fila y debe cambiar coordinada con la reserva; no basta un CHECK sobre la fila de `reserva_viaje`. También impide reabrir una reserva completada o marcar como completada una reserva cancelada sin reactivarla primero.

### `trg_reserva_after_auditoria`

- Tabla: `reserva_viaje`.
- Momento: AFTER.
- Eventos: INSERT y UPDATE.
- Granularidad: FOR EACH ROW.
- Diferible: no; registra la operación después de la modificación.
- Acción: inserta en `auditoria_reserva` el identificador de reserva/viaje, operación, estado anterior/nuevo, usuario de conexión y rol efectivo.

La bitácora no contiene nombres, cédula, correo, contraseñas, teléfono ni contenido de mensajes. Como se registra en la misma transacción, si la operación principal se revierte, el evento de auditoría también se revierte.

### `trg_calificacion_before_validar_participantes`

- Tabla: `calificacion`.
- Momento: BEFORE INSERT OR UPDATE.
- Granularidad: FOR EACH ROW.
- Diferible: no.
- Regla: la reserva debe existir y estar completada; evaluador y evaluado deben ser exactamente el pasajero y el conductor de esa reserva, en una de las dos direcciones.

Esta validación requiere consultar la reserva y el viaje, por lo que supera lo que puede comprobar una restricción CHECK ordinaria.

### Constraint triggers de especialización de vehículos

- Tablas: `vehiculo`, `automovil`, `moto` y `bicicleta_electrica`.
- Momento: AFTER.
- Granularidad: FOR EACH ROW.
- Diferibles: `DEFERRABLE INITIALLY DEFERRED`.
- Regla: al terminar la transacción debe existir exactamente un subtipo y debe corresponder al valor de `vehiculo.tipo`.

Se difieren porque EF Core puede insertar primero la fila base y luego la fila especializada dentro de la misma transacción. Si se comprobara inmediatamente tras insertar la base, se rechazaría una operación que todavía no ha terminado.

## Transacciones

### Reserva de todo-o-nada

La reserva afecta tres elementos relacionados: la fila de reserva, el cupo del viaje y el evento de auditoría. Los triggers hacen parte de la misma transacción. Si la inserción falla, los cambios de cupo y auditoría no deben quedar confirmados. Sin atomicidad se podría descontar un cupo sin crear una reserva o crear una reserva sin descontarlo.

### COMMIT

Confirma todos los cambios realizados desde BEGIN. En el guion se usa para una reserva válida y después se ejecuta una cancelación de limpieza.

### ROLLBACK

Revierte todos los cambios desde el BEGIN actual. En el guion se aumenta temporalmente el costo de un viaje y se comprueba que vuelve a su valor original.

### SAVEPOINT

Marca un punto dentro de una transacción. En el guion se cambia un campo antes del savepoint, luego se realizan dos cambios posteriores y `ROLLBACK TO SAVEPOINT` deshace solo esos dos cambios; el cambio previo se confirma con COMMIT.

## Concurrencia e aislamiento

La implementación usa `SELECT ... FOR UPDATE` en el procedimiento para bloquear el registro del viaje antes de revisar los cupos. La actualización de cupos también es condicional (`cupos_disponibles > 0`), de modo que el motor vuelve a comprobar la condición al obtener el bloqueo de la fila.

- **READ COMMITTED:** es suficiente para el caso puntual cuando se usa el bloqueo de fila y la actualización condicional. La segunda sesión espera y luego ve el cupo actualizado; si quedó en cero, el procedimiento falla.
- **REPEATABLE READ:** da una vista estable por transacción; ante ciertas actualizaciones concurrentes puede producir errores de concurrencia que deben tratarse.
- **SERIALIZABLE:** es el nivel más estricto. PostgreSQL puede abortar una transacción con SQLSTATE `40001` para impedir una ejecución no serializable. La aplicación debe reintentar la transacción completa.

La explicación oral debe distinguir el nivel de aislamiento de los mecanismos explícitos de bloqueo: `READ COMMITTED` más `FOR UPDATE` protege esta fila; `SERIALIZABLE` añade detección de conflictos para interacciones más complejas.

## Roles y vista

### `cozymov_app`

Rol de grupo NOLOGIN para la conexión confiable del backend. Tiene permisos de lectura y de escritura seleccionada sobre las tablas operativas. No puede modificar directamente `reserva_viaje`; debe ejecutar los procedimientos. No puede modificar directamente los cupos de un viaje, el indicador `es_administrador`, los campos administrativos de verificación ni `vehiculo.tipo`. El tipo determina qué tabla especializada corresponde; por eso se define al insertar el vehículo y no se cambia mediante un UPDATE simple.



### `cozymov_view_owner`

Rol técnico NOLOGIN propietario de las vistas de análisis y moderación. Recibe SELECT exclusivamente sobre las columnas que utilizan las definiciones de las tres vistas. Las vistas se transfieren a este rol después de conceder esos permisos, y luego se revoca CREATE sobre `public`. Con ello, los roles de analista y administrador consultan las vistas sin recibir acceso directo a las tablas base ni ejecutar las consultas bajo el superusuario que instaló el esquema.

### `cozymov_admin`

Rol de grupo NOLOGIN separado del backend de uso ordinario. Puede consultar `vw_reportes_moderacion` y `vw_vehiculos_verificacion`, vistas que exponen únicamente el contexto necesario para moderar reportes y verificar vehículos, sin cédulas, correos, teléfonos, contraseñas ni mensajes. Sus privilegios de actualización se limitan a los campos de estado, nota, revisor y fecha de revisión/verificación. No puede modificar el texto original de un reporte ni atributos del vehículo que no correspondan a su proceso de revisión. No tiene SELECT general sobre `Usuarios`. Para usarlo, el backend debe disponer de una conexión/pool de moderación separado o cambiar al rol únicamente después de comprobar la autorización administrativa; no se deben entregar credenciales de este rol a usuarios finales.

### `cozymov_analista`

Rol de grupo NOLOGIN que solo puede consultar `vw_analisis_viajes`. La vista agrega por mes de salida y estado, con cantidad de viajes, costo promedio, cupos totales y reservas activas. No muestra identificadores de viaje, rutas exactas, nombres, cédulas, correos, teléfonos ni mensajes. Las reservas se agregan por viaje antes del join para evitar que se multiplique el conteo de viajes.

Los roles LOGIN reales deben crearse por fuera de este repositorio y asociarse al rol de grupo mediante `GRANT cozymov_app TO nombre_login_backend;`, `GRANT cozymov_analista TO nombre_login_analista;` o `GRANT cozymov_admin TO nombre_login_moderacion;` después de crear esos usuarios con credenciales seguras.

## Índice y evidencia

`ix_viaje_estado_fecha_hora` se propone para búsquedas de viajes por estado y fecha de salida. El archivo `sql/007_evidencia_indice.sql`:

1. Elimina el índice si existe en la copia de pruebas para poder tomar una medición base.
2. Carga 20.000 filas sintéticas dentro de una transacción.
3. Ejecuta `EXPLAIN (ANALYZE, BUFFERS)` antes.
4. Crea el índice y actualiza estadísticas.
5. Ejecuta el mismo `EXPLAIN` después.
6. Elimina las filas sintéticas y confirma la transacción, conservando el índice.

La conclusión debe basarse en los planes y tiempos que el grupo obtenga en su PostgreSQL, no en un resultado supuesto.


## Propietario técnico de rutinas privilegiadas

El rol `cozymov_owner` se crea como `NOLOGIN` y recibe únicamente los permisos que necesitan las rutinas privilegiadas de reservas y auditoría. Las funciones de trigger que actualizan cupos, insertan en la bitácora y validan la especialización de vehículos, junto con los procedimientos de reserva/cancelación/finalización, se asignan a ese propietario y fijan `search_path`. El propietario técnico recibe SELECT y DML por columna solo sobre los atributos que necesita validar, ajustar o registrar; el acceso a secuencias queda limitado a las de reservas y auditoría. El objetivo es evitar que `SECURITY DEFINER` quede bajo el superusuario que ejecutó la instalación. El rol de aplicación no recibe DML directo sobre `reserva_viaje`; opera mediante `CALL`.
