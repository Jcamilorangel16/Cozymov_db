# Banco de preguntas y respuestas para la sustentación de Cozymov_db

## Modelo relacional e integridad

**1. ¿Por qué utilizaron PostgreSQL?**  
Porque el proyecto necesita integridad referencial, restricciones declarativas, índices, transacciones, funciones, procedimientos, triggers, roles y vistas. PostgreSQL permite implementar todos esos mecanismos dentro del motor.

**2. ¿Qué diferencia hay entre una clave primaria y una clave foránea?**  
La clave primaria identifica de manera única una fila de su tabla. La clave foránea referencia una clave de otra tabla y evita que se relacione un registro con un padre inexistente.

**3. ¿Qué significa ON DELETE CASCADE?**  
Al eliminar la fila padre, PostgreSQL elimina automáticamente las filas dependientes. En Cozymov se usa, por ejemplo, para borrar los teléfonos asociados cuando se elimina un usuario y para borrar las evidencias asociadas a un reporte.

**4. ¿Cuándo se usa ON DELETE RESTRICT?**  
Cuando no conviene permitir la eliminación del registro referenciado porque existen datos que deben conservar su trazabilidad. Los viajes y reportes tienen relaciones RESTRICT con usuarios o viajes en los casos definidos.

**5. ¿Qué hace ON DELETE SET NULL?**  
Conserva la fila dependiente, pero deja en NULL la referencia al registro eliminado. En Cozymov se aplica a `notificacion.id_actor`, `notificacion.id_viaje`, `vehiculo.id_verificador` y `reporte.id_revisor`.

**6. ¿Por qué `telefono_usuario` es una tabla separada?**  
Porque un usuario puede registrar más de un teléfono. Guardar varios números en una sola columna produciría una lista dentro de un atributo y complicaría la búsqueda, validación y actualización.

**7. ¿Por qué `vehiculo` se divide en `automovil`, `moto` y `bicicleta_electrica`?**  
La tabla base guarda atributos comunes. Cada subtipo guarda los atributos que solo aplican a una clase de vehículo. La PK del subtipo también es FK a la tabla base y representa una relación uno a uno.

**8. ¿Cómo garantizan que un vehículo tenga el subtipo correcto?**  
Con un constraint trigger diferido que comprueba al finalizar la transacción que exista exactamente una fila de especialización y que coincida con el valor de `vehiculo.tipo`.

**9. ¿Qué diferencia hay entre CHECK y un trigger?**  
CHECK valida una condición sobre la fila que se inserta o actualiza. Un trigger permite ejecutar lógica antes o después de una operación y consultar o modificar otras filas, por ejemplo, reservar un cupo y actualizar la disponibilidad.

**10. ¿Por qué agregaron unicidad a cédula y correo?**  
Porque funcionan como identificadores naturales del usuario y normalmente no deben repetirse. Los índices normalizan espacios externos y, para el correo, diferencias entre mayúsculas y minúsculas.

**11. ¿Qué hace el índice único parcial de reservas activas?**  
Impone unicidad solo a las filas que cumplen `estado = 'activa'`. El diseño original limita a un pasajero a una única reserva activa globalmente; debe confirmarse que esa regla sea la intención del negocio.

## Normalización

**12. ¿Qué significa Primera Forma Normal?**  
Que cada celda contiene un valor atómico en el dominio definido y no una colección de valores. En Cozymov, cada teléfono se registra como una fila distinta.

**13. ¿Qué evita la Segunda Forma Normal?**  
Evita que un atributo no primo dependa solo de una parte propia de una clave candidata compuesta. En las tablas principales de Cozymov las claves primarias son simples; las claves alternativas compuestas se revisan en el análisis formal.

**14. ¿Qué evita la Tercera Forma Normal?**  
Evita dependencias transitivas no justificadas de atributos no clave respecto de una clave. El análisis debe considerar las dependencias reales del negocio, no solo observar que una tabla tiene una PK.

**15. ¿Qué es BCNF?**  
Es una forma normal más estricta que 3FN. Para cada dependencia funcional no trivial, el determinante debe ser una superclave.

**16. ¿Por qué `viaje` guarda `id_ruta`, origen y destino?**  
El diseño puede conservar origen y destino como una instantánea histórica de lo que se publicó. Si el negocio exige que siempre sean iguales a la ruta actual, habría una dependencia adicional y se debe revisar la duplicación. No se debe afirmar que son instantáneas sin confirmar el comportamiento de la aplicación.

## Consultas SQL y JOIN

**17. ¿Qué hace INNER JOIN?**  
Devuelve únicamente las filas que cumplen la condición de coincidencia en las dos tablas.

**18. ¿Qué hace LEFT JOIN?**  
Devuelve todas las filas de la tabla izquierda y, cuando existe coincidencia, agrega las columnas de la derecha. Si no existe, las columnas derechas aparecen como NULL.

**19. ¿Cómo se encuentran los usuarios que no han publicado viajes?**  
Con `Usuarios LEFT JOIN viaje` y `WHERE viaje.id_viaje IS NULL`. Ese patrón identifica filas de la izquierda sin coincidencia.

**20. ¿Cuál es la diferencia entre colocar el filtro de la tabla derecha en ON o en WHERE?**  
El filtro en ON define qué filas derechas pueden coincidir y mantiene todas las filas izquierdas del LEFT JOIN. En WHERE, las filas sin coincidencia tienen NULL y pueden quedar descartadas, convirtiendo el resultado práctico en una unión interna para esa condición.

**21. ¿Para qué sirven GROUP BY y HAVING?**  
GROUP BY agrupa filas para calcular agregados. HAVING filtra grupos después de calcularlos, por ejemplo, mostrar conductores que hayan publicado dos o más viajes.

**22. ¿Qué aporta una CTE con WITH?**  
Permite nombrar un resultado intermedio para hacer la consulta más legible y estructurar pasos, como obtener primero las solicitudes que todavía no están asociadas a un viaje.

## Funciones, procedimientos y triggers

**23. ¿Cuál es la diferencia entre una función y un procedimiento en PostgreSQL?**  
Una función devuelve un valor o conjunto de filas y normalmente se invoca con SELECT. Un procedimiento se invoca mediante CALL y se usa para ejecutar una operación o secuencia de acciones.

**24. ¿Por qué crearon dos funciones?**  
Una consulta los cupos de un viaje y valida su existencia; la otra devuelve la cantidad y el promedio de calificaciones de un usuario, validando que el usuario exista.

**25. ¿Por qué los parámetros tienen prefijo `p_`?**  
Para distinguirlos de los nombres de columnas y evitar ambigüedad dentro de consultas y expresiones PL/pgSQL.

**26. ¿Qué hace RAISE EXCEPTION?**  
Interrumpe la operación actual y devuelve un error con un mensaje que explica por qué no se pudo completar. Por ejemplo, cuando el viaje no existe o no tiene cupos.

**27. ¿Por qué el trigger de cupos es BEFORE?**  
Porque debe validar y preparar el cambio antes de insertar o cambiar el estado de la reserva. Si no hay cupo, lanza una excepción y el INSERT/UPDATE no se confirma.

**28. ¿Por qué el trigger de auditoría es AFTER?**  
Porque registra el evento una vez que la operación de reserva ya superó las validaciones del trigger BEFORE. La auditoría se confirma o revierte en la misma transacción.

**29. ¿Los triggers de reserva son por fila o por sentencia?**  
Son `FOR EACH ROW`: se ejecutan por cada fila insertada o actualizada. Los triggers diferidos de especialización también son por fila, pero se evalúan al final de la transacción.

**30. ¿Por qué se difiere la validación de especialización de vehículos?**  
Porque la fila base de `vehiculo` y la fila del subtipo se pueden insertar en la misma transacción. Si se validara inmediatamente después de insertar la base, se rechazaría antes de que el backend alcanzara a insertar la especialización.

## Transacciones y concurrencia

**31. ¿Qué garantiza COMMIT?**  
Confirma los cambios de la transacción. Una vez confirmado, los cambios quedan persistidos y visibles según el aislamiento de las demás transacciones.

**32. ¿Qué hace ROLLBACK?**  
Deshace todos los cambios hechos desde el inicio de la transacción que todavía no se hayan confirmado.

**33. ¿Qué hace SAVEPOINT?**  
Marca un punto dentro de la transacción. `ROLLBACK TO SAVEPOINT` deshace solo los cambios posteriores a ese punto y conserva los anteriores.

**34. ¿Qué anomalía puede ocurrir si dos usuarios toman el último cupo?**  
Si ambos leen disponibilidad sin coordinarse, podrían creer que el último cupo está libre e intentar reservarlo. Una implementación incorrecta podría sobrepasar la capacidad o producir una reserva sin actualizar cupos correctamente.

**35. ¿Cómo evita Cozymov la sobre-reserva?**  
El procedimiento bloquea la fila del viaje con SELECT FOR UPDATE y el trigger ejecuta una actualización condicional que descuenta un cupo solo si el viaje sigue activo y la disponibilidad es mayor que cero. Los índices únicos parciales también impiden reservas activas duplicadas según las reglas establecidas.

**36. ¿Qué nivel de aislamiento evita anomalías de concurrencia?**  
SERIALIZABLE ofrece el comportamiento más estricto y aborta una transacción si detecta que no puede mantener una ejecución serializable. Para la operación puntual de cupos, READ COMMITTED combinado con SELECT FOR UPDATE y el UPDATE condicional es suficiente para serializar el acceso a esa fila. La aplicación debe manejar y reintentar errores de serialización cuando utilice SERIALIZABLE.

**37. ¿Qué significa un error de serialización?**  
PostgreSQL aborta una transacción porque el resultado concurrente no puede considerarse equivalente a una ejecución serial. La aplicación debe volver a ejecutar la transacción completa, no continuar desde una sentencia intermedia.

## Seguridad, operación y backend

**38. ¿Para qué sirven los roles `cozymov_app`, `cozymov_analista` y `cozymov_admin`?**  
Son roles de grupo sin LOGIN. `cozymov_app` representa los permisos del backend confiable y ejecuta las operaciones de reserva mediante procedimientos. `cozymov_analista` consulta únicamente la vista agregada. `cozymov_admin` consulta vistas de moderación/verificación y actualiza solo las columnas de revisión. Los dos últimos no tienen acceso general a la tabla de usuarios.

**39. ¿Por qué el analista consulta una vista y no las tablas?**  
Porque la vista expone los datos necesarios para análisis de viajes, sin incluir cédulas, nombres, correos, teléfonos, mensajes o hashes de contraseña.

**40. ¿Qué protección necesita la contraseña?**  
El backend debe almacenar un hash seguro, con un algoritmo diseñado para contraseñas y parámetros adecuados. El valor de prueba `AA==` no es una contraseña válida ni un hash para iniciar sesión.

**41. ¿Qué diferencia hay entre pg_dump y pg_restore?**  
pg_dump genera el respaldo lógico. pg_restore lee un archivo de respaldo compatible, como el formato custom creado con `pg_dump -Fc`, y reconstruye objetos y datos en la base destino.

**42. ¿Por qué probar una restauración?**  
Porque tener un archivo no demuestra que pueda recuperarse. Solo una restauración en una base vacía permite comprobar que el respaldo contiene los objetos y datos necesarios.

**43. ¿Por qué separar `__EFMigrationsHistory` del proceso principal?**  
Porque marcar migraciones como aplicadas sin comprobar su correspondencia con el esquema real puede hacer que EF Core omita operaciones que todavía hacen falta. Se debe comparar contra los archivos de migración del backend.

**44. ¿Cómo justifican un índice?**  
Con una consulta de negocio concreta, un plan `EXPLAIN ANALYZE` antes, el índice creado, otro plan después y una conclusión sustentada en los tiempos y operaciones que realmente mostró PostgreSQL.

**45. ¿Por qué los viajes semilla conservan fechas de octubre de 2026?**  
Porque se respetaron los datos que el grupo proporcionó en su script original. Al 10 de diciembre de 2026 son registros históricos de demostración, no viajes disponibles actualmente. Para una demostración de búsqueda de viajes futuros se debe preparar otro conjunto semilla con fechas vigentes, coordinado con el backend.

**46. ¿Por qué no limitaron cupos a la capacidad del vehículo?**  
Porque el script no determina si capacidad incluye conductor, si representa todos los ocupantes o solo pasajeros, y tampoco relaciona cada viaje con un vehículo concreto. Imponer esa regla sin conocer el significado del campo podría rechazar viajes válidos.


**47. ¿Por qué `cozymov_owner` no es el usuario de conexión de la aplicación?**  
Porque es un rol técnico `NOLOGIN` que posee rutinas `SECURITY DEFINER`. Recibe solo permisos por columna y acceso a las secuencias necesarias para reservar y registrar auditoría. La aplicación no debe recibir membresía en ese rol ni conectarse directamente como él.

**48. ¿Por qué se revoca CREATE sobre el esquema `public` a PUBLIC?**  
Para impedir que cualquier rol ordinario cree objetos en el esquema compartido. Así se reduce el riesgo de que un objeto creado por un usuario no confiable interfiera con la resolución de nombres de las rutinas privilegiadas. Los propietarios técnicos reciben temporalmente los permisos necesarios durante la instalación y luego se retiran.
