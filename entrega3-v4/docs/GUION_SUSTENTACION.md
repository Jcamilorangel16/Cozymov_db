# Guion de sustentación oral — tercera entrega Cozymov_db

> Guion adaptable para cuatro integrantes. Sustituir “Integrante 1–4” por los nombres reales. Todos deben estudiar el proyecto completo porque la evaluación contempla preguntas individuales.

## Preparación antes de la exposición

1. Tener abierta la base reconstruida desde los scripts numerados.
2. Confirmar que las consultas del archivo `sql/006_consultas_negocio.sql` devuelven datos.
3. Confirmar que el usuario 4 no tenga una reserva activa antes de ejecutar las pruebas del viaje 1.
4. Tener dos sesiones PostgreSQL abiertas para la prueba de concurrencia.
5. Tener a mano los planes de `EXPLAIN ANALYZE`, el respaldo y la evidencia de restauración, pero no presentar capturas como sustituto de la demostración en vivo.
6. No mostrar contraseñas, cadenas de conexión, tokens, datos personales reales ni archivos de respaldo en el repositorio.

---

## Integrante 1 — Presentación, problema, modelo y estructura

### Qué decir

“Buenas tardes. Nuestro proyecto se llama Cozymov. Es un sistema de movilidad compartida en el que se gestionan usuarios, vehículos, rutas, viajes publicados, solicitudes y reservas. La base de datos permite mantener relacionadas las personas que intervienen, los recorridos y las operaciones que se producen durante el servicio.

Elegimos PostgreSQL porque necesitamos un motor relacional que permita definir claves primarias y foráneas, restricciones, transacciones, índices, procedimientos, funciones y triggers. Estos elementos ayudan a que las reglas importantes no dependan únicamente de que la aplicación las recuerde aplicar.

La entidad central de usuarios es `Usuarios`. Desde ella se relacionan los teléfonos, preferencias, identidades externas, vehículos, viajes, solicitudes, mensajes, notificaciones, reportes y calificaciones. Las tablas de vehículos usan una estructura base y especializaciones: `vehiculo` contiene los atributos comunes y `automovil`, `moto` y `bicicleta_electrica` contienen los atributos específicos.

Las claves primarias identifican de manera única cada fila. Las claves foráneas impiden que se creen referencias a registros inexistentes. También definimos políticas de borrado: CASCADE cuando el dato dependiente no tiene sentido sin el padre, RESTRICT cuando necesitamos proteger la trazabilidad y SET NULL cuando queremos conservar el registro relacionado aunque ya no exista el actor o el viaje.”

### Qué mostrar

```sql
-- Listado de tablas de la base actual (ejecutar en psql)
\dt

-- Inspección de algunas entidades principales
\d "Usuarios"
\d viaje
\d reserva_viaje
\d vehiculo
\d automovil
```

En un cliente gráfico, utilizar el explorador de objetos y mostrar las claves y restricciones de esas tablas.

### Qué debe señalar

- `Usuarios` como entidad de personas.
- `viaje` y `ruta` como entidades del recorrido.
- `reserva_viaje` como relación operativa de pasajero-viaje.
- `vehiculo` y los tres subtipos.
- La diferencia entre CASCADE, RESTRICT y SET NULL.

### Pregunta que podría hacer el docente

**¿Por qué `reserva_viaje` es una tabla y no un atributo de `viaje`?**

Porque un viaje puede tener varios pasajeros y un usuario puede reservar viajes en distintos momentos. Cada reserva registra datos propios, como fecha y estado. Por eso la reserva es una entidad asociativa con identidad y reglas de negocio.

---

## Integrante 2 — Consultas SQL, JOIN y normalización

### Qué decir

“Para demostrar que la base responde preguntas reales del sistema, preparamos más de ocho consultas. No son únicamente ejercicios de sintaxis: permiten conocer quién publica los viajes, qué usuarios todavía no publican, cuántas reservas activas tiene cada viaje, qué conductores han publicado más de un trayecto, qué solicitudes no se han asociado con un viaje y cómo se comportan las calificaciones y los reportes.

En la primera consulta usamos varias tablas. `viaje` se relaciona con `Usuarios` para identificar al conductor y con `ruta` para obtener los datos del recorrido. La relación con ruta es externa porque `id_ruta` admite NULL.

En otra consulta usamos LEFT JOIN y `IS NULL` para identificar usuarios sin viajes publicados. En la tercera, la condición de reserva activa está en ON. Esto conserva los viajes aunque no tengan reservas activas. Si pasáramos esa condición al WHERE, eliminaríamos las filas sin coincidencia y cambiaría el resultado.”

### Demostración 1: JOIN de tres o más tablas

Ejecutar la Consulta 1 de `sql/006_consultas_negocio.sql`.

```sql
SELECT v.id_viaje, u."PrimerNombre", r.origen, r.destino,
       v.fecha_hora_salida, v.costo
FROM viaje v
JOIN "Usuarios" u ON u."IdPersonas" = v."IdUsuario"
LEFT JOIN ruta r ON r.id_ruta = v.id_ruta
WHERE v.estado = 'activo';
```

### Demostración 2: LEFT JOIN — los que no tienen ninguno

```sql
SELECT u."IdPersonas", u."PrimerNombre", u."PrimerApellido"
FROM "Usuarios" u
LEFT JOIN viaje v ON v."IdUsuario" = u."IdPersonas"
WHERE v.id_viaje IS NULL;
```

### Demostración 3: condición de la tabla derecha en ON

```sql
SELECT v.id_viaje, COUNT(rv.id_reserva) AS reservas_activas
FROM viaje v
LEFT JOIN reserva_viaje rv
  ON rv.id_viaje = v.id_viaje
 AND rv.estado = 'activa'
GROUP BY v.id_viaje
ORDER BY v.id_viaje;
```

### Demostración 4: GROUP BY y HAVING

Ejecutar la Consulta 4 de `sql/006_consultas_negocio.sql`.

### Qué decir sobre normalización

“Revisamos las dependencias funcionales y las claves de las tablas. Las entidades utilizan claves primarias simples y las claves alternativas que representan reglas naturales, como cédula/correo, proveedor-sub de identidad externa y la combinación de participantes de una calificación. Las tablas de teléfonos, evidencias e identidades externas evitan almacenar colecciones dentro de una sola columna.

También documentamos posibles dependencias de negocio que no deben suponerse. Por ejemplo, `viaje` guarda `id_ruta`, origen y destino. Si origen y destino son una instantánea del viaje, pueden conservarse como atributos históricos. Si siempre deben ser copias sincronizadas de la ruta, es una dependencia adicional que obliga a revisar el diseño. No afirmamos BCNF sin declarar qué dependencias funcionales estamos utilizando.”

### Qué mostrar

- `docs/ANALISIS_NORMALIZACION.md`.
- `docs/DICCIONARIO_DATOS.md`.
- Una consulta de `vw_analisis_viajes` si el docente solicita una vista.

---

## Integrante 3 — Funciones, procedimientos y triggers

### Qué decir

“Las funciones encapsulan consultas reutilizables del negocio. Creamos una función para consultar los cupos de un viaje, que valida que el viaje exista, y otra para obtener el resumen de calificaciones de un usuario.

Los procedimientos se usan para operaciones que modifican el estado del sistema. `sp_reservar_viaje` comprueba el usuario, el viaje, el estado, la disponibilidad, que el pasajero no sea el conductor y que no tenga otra reserva activa. Después inserta la reserva. `sp_cancelar_reserva` valida que exista la reserva, que pertenezca al usuario y que esté activa. `sp_completar_reserva` permite que el conductor del viaje marque como completada una reserva activa. Si una validación no se cumple, el procedimiento usa RAISE EXCEPTION con un mensaje claro.

El trigger BEFORE se ejecuta antes de insertar o actualizar una reserva. Descuenta el cupo de manera atómica si se activa una nueva reserva y lo devuelve cuando se cancela. Si no hay cupos, rechaza la operación. El trigger AFTER se ejecuta después de la operación y registra una fila de auditoría con el evento y el estado, sin copiar contraseñas ni datos personales directos. Cuando el conductor completa una reserva, la auditoría registra también esa transición.”

### Demostración de funciones

```sql
SELECT fn_cupos_disponibles(1);
SELECT * FROM fn_reputacion_usuario(1);
```

### Demostración de procedimiento exitoso y trigger BEFORE/AFTER

```sql
CALL sp_reservar_viaje(4, 1);

SELECT id_viaje, cupos_disponibles
FROM viaje
WHERE id_viaje = 1;

SELECT id_reserva, id_viaje, estado
FROM reserva_viaje
WHERE id_viaje = 1 AND id_pasajero = 4;

SELECT *
FROM auditoria_reserva
WHERE id_viaje = 1
ORDER BY id_auditoria DESC;
```

Luego cancelar la reserva, sustituyendo `ID_RESERVA_OBTENIDO` por el identificador consultado:

```sql
CALL sp_cancelar_reserva(ID_RESERVA_OBTENIDO, 4);
```

### Demostración del procedimiento de finalización

En una transacción de demostración, para no modificar la semilla:

```sql
BEGIN;
CALL sp_reservar_viaje(4, 1);
CALL sp_completar_reserva(
    (SELECT id_reserva FROM reserva_viaje
     WHERE id_viaje = 1 AND id_pasajero = 4 AND estado = 'activa'),
    1
);
SELECT id_reserva, estado FROM reserva_viaje
WHERE id_viaje = 1 AND id_pasajero = 4;
ROLLBACK;
```

La reserva pasa a `completada` dentro de la transacción y el trigger AFTER registra el cambio. El `ROLLBACK` deja intacta la semilla. El procedimiento también comprueba que quien completa sea el conductor asociado al viaje.

### Demostración de error esperado

Ejecutar en una instrucción independiente:

```sql
CALL sp_reservar_viaje(1, 1);
```

Debe rechazarse porque el usuario 1 es el conductor del viaje 1.

Para activar directamente el trigger BEFORE, conectado como propietario de la base de prueba:

```sql
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado)
VALUES (1, 1, now()::timestamp without time zone, 'activa');
```

Debe rechazarse porque el conductor intenta reservar su propio viaje.

### Qué debe explicar

- Los tres procedimientos se llaman con `CALL`; dos cubren reserva/cancelación y el tercero completa una reserva bajo autorización del conductor.
- Los nombres de parámetros empiezan por `p_` para diferenciarlos de las columnas.
- Las validaciones comprueban existencia y reglas de negocio.
- El trigger BEFORE es por fila (`FOR EACH ROW`) y no diferible.
- El trigger AFTER de auditoría también es por fila y no diferible.
- Las restricciones de especialización de vehículos son constraint triggers `AFTER ROW`, diferibles inicialmente hasta el final de la transacción para permitir guardar la entidad base y su subtipo en el mismo `SaveChanges` transaccional.

---

## Integrante 4 — Transacciones, seguridad, concurrencia y respaldos

### Qué decir

“Las transacciones permiten que las operaciones relacionadas se confirmen como una unidad o se deshagan. Para Cozymov, crear una reserva implica registrar la reserva, disminuir un cupo y escribir la auditoría. Si una parte falla, no debe quedar una reserva sin cupo o un cupo descontado sin reserva.

Demostramos COMMIT para confirmar, ROLLBACK para deshacer todo y SAVEPOINT para deshacer solo una parte de una transacción.

En seguridad separamos tres perfiles sin LOGIN: aplicación, análisis y administración. El backend ordinario utiliza cozymov_app y no puede alterar reservas ni cupos directamente; debe ejecutar los procedimientos. Tampoco puede asignar el indicador `es_administrador` ni cambiar el tipo de un vehículo con un UPDATE simple, porque ese tipo determina la tabla especializada. El analista solo consulta una vista agregada por mes y estado, sin identificadores individuales ni rutas exactas. La moderación utiliza cozymov_admin, que accede a vistas limitadas de reportes y vehículos y solo puede actualizar columnas de revisión. Ninguno de los perfiles de análisis o moderación recibe acceso general directo a la tabla Usuarios.

En concurrencia evaluamos el caso de dos pasajeros que intentan tomar el último cupo. El procedimiento bloquea la fila del viaje con SELECT FOR UPDATE y el trigger descuenta con un UPDATE condicional que solo funciona si cupos_disponibles es mayor que cero. Así, bajo READ COMMITTED, una sesión espera a la otra y después vuelve a evaluar la disponibilidad. SERIALIZABLE ofrece una garantía más estricta, pero puede abortar una de las transacciones y la aplicación debe reintentarla.”

### Demostración de transacciones

Ejecutar `pruebas/01_demostracion_transacciones.sql` por bloques:

- Transacción 1: `BEGIN`, `CALL sp_reservar_viaje`, `COMMIT`.
- Transacción 2: `BEGIN`, `UPDATE`, `ROLLBACK`.
- Transacción 3: `BEGIN`, `UPDATE`, `SAVEPOINT`, más cambios, `ROLLBACK TO SAVEPOINT`, `COMMIT`.

### Demostración de seguridad

```sql
SET ROLE cozymov_analista;
SELECT * FROM vw_analisis_viajes ORDER BY mes_salida, estado;
```

Prueba de acceso que debe fallar (ejecutar aparte):

```sql
SELECT * FROM "Usuarios";
```

Después:

```sql
RESET ROLE;
```


Para la demostración de moderación (ejecutar como propietario/superusuario o miembro del rol):

```sql
BEGIN;
SET LOCAL ROLE cozymov_admin;
SELECT id_reporte, nombre_reportador, nombre_reportado, motivo, estado
FROM vw_reportes_moderacion;
SELECT id_vehiculo, propietario, tipo, modelo, estado_verificacion
FROM vw_vehiculos_verificacion;
ROLLBACK;
```

El archivo `pruebas/10_prueba_rol_administracion.sql` también prueba las actualizaciones por columna y revierte sus cambios.

### Demostración de concurrencia

- Preparar el viaje de un solo cupo con `pruebas/03_concurrencia_preparar.sql`.
- Ejecutar `pruebas/04_concurrencia_sesion_A.sql` en la primera conexión y dejarla abierta.
- Ejecutar `pruebas/05_concurrencia_sesion_B.sql` en la segunda conexión; debe esperar.
- Hacer COMMIT en la sesión A. La sesión B debe fallar por falta de cupo o, con SERIALIZABLE, por conflicto de serialización según el nivel configurado.
- Ejecutar la limpieza.

### Respaldo y restauración

“Un respaldo solo es confiable cuando se ha probado su restauración. Utilizamos pg_dump en formato custom, guardamos los objetos globales aparte y restauramos sobre una base vacía. Después verificamos tablas, rutinas, triggers y cantidades de datos.”

Mostrar `docs/RESPALDO_Y_RESTAURACION.md` y la evidencia real obtenida.

---

## Cierre conjunto

“Con esta entrega consolidamos el diseño relacional y añadimos lógica de servidor, controles de integridad, trazabilidad, transacciones y separación de accesos. La implementación busca que las reglas esenciales de Cozymov se mantengan en la base de datos y no dependan solamente de la interfaz. Además, dejamos los scripts ordenados para reconstruir el esquema y los datos, y los guiones de prueba para demostrar el comportamiento. Gracias.”

## Reglas para responder al docente

- Responder primero con la idea principal y después señalar la tabla o sentencia que la implementa.
- Si una regla depende de backend y no de PostgreSQL, decirlo claramente.
- No afirmar que una restauración, medición o prueba fue exitosa sin mostrar la evidencia real.
- Si se detecta una limitación, explicar el supuesto y la forma de comprobarlo.
- Todos los integrantes deben poder explicar al menos una función, un procedimiento, un trigger, una transacción y un JOIN aunque su parte principal sea otra.
