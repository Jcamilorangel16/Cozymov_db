-- Datos de prueba. Ejecutar sobre una base recien creada con 001-003
-- (se asume que los ID autoincrementales empiezan en 1).
-- La contrasena 'AA==' es un marcador: ninguna clave coincide con ella. Para iniciar
-- sesion, registre un usuario desde la aplicacion (el backend genera el hash).

BEGIN;

-- 1. Usuarios
INSERT INTO "Usuarios" ("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido", "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro) VALUES
('1002345678', 'Sergio', 'David', 'Gomez', 'Gonzales', 20, 'sergio.gomez@unicesar.edu.co', 'AA==', 'usuario', 'Estudiante', now()),
('1008765432', 'Yefferson', '', 'Lopez', 'Perez', 21, 'yefferson.lopez@unicesar.edu.co', 'AA==', 'usuario', 'Estudiante', now()),
('1003456789', 'Juan', 'David', 'Rangel', 'Silva', 22, 'juan.rangel@unicesar.edu.co', 'AA==', 'usuario', 'Estudiante', now()),
('1009876543', 'Maria', 'Fernanda', 'Torres', 'Daza', 19, 'maria.torres@unicesar.edu.co', 'AA==', 'usuario', 'Estudiante', now()),
('1001112223', 'Carlos', 'Andres', 'Perez', 'Meza', 23, 'carlos.perez@unicesar.edu.co', 'AA==', 'usuario', 'Estudiante', now());

-- 2. Rutas
INSERT INTO ruta (origen, destino, lat_origen, lon_origen, lat_destino, lon_destino) VALUES
('Glorieta Mi Pedazo de Acordeon', 'Universidad Popular del Cesar (Sabanas)', 10.463100, -73.253200, 10.485200, -73.268100),
('Centro Comercial Guatapuri', 'Universidad Popular del Cesar (Hurtado)', 10.491500, -73.247800, 10.478900, -73.259400),
('Terminal de Transportes de Valledupar', 'Universidad Popular del Cesar (Sabanas)', 10.442100, -73.270100, 10.485200, -73.268100),
('Ciudadela 4 Centenarios', 'Universidad Popular del Cesar (Sabanas)', 10.451200, -73.261500, 10.485200, -73.268100),
('Barrio Los Mayales', 'Universidad Popular del Cesar (Hurtado)', 10.438900, -73.250100, 10.478900, -73.259400);

-- 3. Telefonos
INSERT INTO telefono_usuario (id_usuario, telefono) VALUES
(1, '3001234567'), (1, '3119876543'), (2, '3014567890'), (3, '3167891234'), (4, '3205554433');

-- 4. Preferencias
INSERT INTO preferencia (id_usuario, prioridad_costo, prioridad_tiempo, preferir_compartir) VALUES
(1, 4, 5, TRUE), (2, 5, 3, TRUE), (3, 3, 4, FALSE), (4, 5, 5, TRUE), (5, 2, 4, TRUE);

-- 5. Vehiculos
INSERT INTO vehiculo (id_usuario, tipo, marca, modelo, capacidad, estado_verificacion, fecha_registro) VALUES
(1, 'automovil', 'Chevrolet', 'Spark GT 2018', 4, 'aprobado', now()),
(3, 'moto', 'Yamaha', 'FZ 2.0 2021', 1, 'aprobado', now()),
(4, 'bicicleta_electrica', 'Xiaomi', 'Himo C20', 1, 'pendiente', now()),
(2, 'automovil', 'Renault', 'Logan 2020', 4, 'pendiente', now()),
(5, 'moto', 'Bajaj', 'Pulsar NS 200', 1, 'aprobado', now());

-- 6. Especializaciones
INSERT INTO automovil (id_vehiculo, numero_puertas, placa) VALUES (1, 4, 'ABC123'), (4, 4, 'DEF456');
INSERT INTO moto (id_vehiculo, modalidad, placa) VALUES (2, 'particular', 'GHI12D'), (5, 'particular', 'JKL34E');
INSERT INTO bicicleta_electrica (id_vehiculo, numero_serie, velocidad_maxima, capacidad_peso, casco, luces) VALUES
(3, 'HIMO-C20-0001', 25.00, 100.00, TRUE, TRUE);

-- 7. Viajes
INSERT INTO viaje ("IdUsuario", id_ruta, origen, destino, fecha_hora_salida, costo, cupos_disponibles, estado) VALUES
(1, 1, 'Glorieta Mi Pedazo de Acordeon', 'Universidad Popular del Cesar (Sabanas)', '2026-10-15 06:30:00', 3000.00, 3, 'activo'),
(3, 2, 'Centro Comercial Guatapuri', 'Universidad Popular del Cesar (Hurtado)', '2026-10-15 12:00:00', 2500.00, 1, 'activo'),
(5, 3, 'Terminal de Transportes de Valledupar', 'Universidad Popular del Cesar (Sabanas)', '2026-10-16 07:00:00', 2000.00, 1, 'activo'),
(1, 4, 'Ciudadela 4 Centenarios', 'Universidad Popular del Cesar (Sabanas)', '2026-10-16 12:30:00', 3500.00, 3, 'activo'),
(3, 5, 'Barrio Los Mayales', 'Universidad Popular del Cesar (Hurtado)', '2026-10-17 06:00:00', 0.00, 1, 'activo');

-- 8. Solicitudes
INSERT INTO solicitud (id_usuario, id_ruta, fecha_hora, hora_limite, presupuesto, compartir, estado, id_viaje) VALUES
(2, 1, '2026-10-14 20:00:00', '07:00:00', 3500.00, TRUE, 'aceptada', 1),
(4, 3, '2026-10-14 21:00:00', '06:45:00', 4000.00, TRUE, 'pendiente', NULL),
(3, 1, '2026-10-14 22:00:00', '11:45:00', 3000.00, TRUE, 'pendiente', NULL),
(1, 4, '2026-10-15 18:00:00', '12:15:00', 4000.00, TRUE, 'pendiente', NULL),
(5, 5, '2026-10-15 19:00:00', '05:45:00', 2500.00, FALSE, 'pendiente', NULL);

-- 9. Reservas (cada pasajero puede tener una sola reserva 'activa')
INSERT INTO reserva_viaje (id_viaje, id_pasajero, fecha_reserva, estado) VALUES
(1, 2, '2026-10-14 20:05:00', 'completada'),
(2, 4, '2026-10-14 21:10:00', 'completada'),
(3, 2, '2026-10-15 08:00:00', 'completada'),
(4, 5, '2026-10-15 09:00:00', 'activa'),
(5, 2, '2026-10-16 09:00:00', 'activa');

-- 10. Mensajes
INSERT INTO "Mensajes" ("IdEmisor", "IdReceptor", "Contenido", "FechaHora", "Leido") VALUES
(2, 1, 'Hola, ¿puedes pasar por la esquina del parque?', now(), TRUE),
(1, 2, 'Claro que sí, nos vemos a las 6:30 AM.', now(), FALSE),
(4, 3, 'Hola, ¿a qué hora sales mañana?', now(), TRUE),
(3, 4, 'A las 12:00 en punto.', now(), TRUE),
(5, 2, 'Voy a salir un poco antes por tráfico.', now(), FALSE);

-- 11. Calificaciones (sobre reservas completadas)
INSERT INTO calificacion (id_reserva, id_evaluador, id_evaluado, puntuacion, comentario) VALUES
(1, 2, 1, 5, 'Excelente conductor, muy puntual y amigable.'),
(2, 4, 3, 4, 'Buen viaje, muy amable.'),
(3, 2, 5, 5, 'Excelente servicio y puntualidad.'),
(1, 1, 2, 5, 'Todo perfecto.'),
(2, 3, 4, 5, 'Muy recomendada.');

-- 12. Notificaciones y reportes
INSERT INTO notificacion (id_usuario, tipo, id_viaje, id_actor, origen, destino, fecha) VALUES
(1, 'reserva-cancelada', 1, 4, 'Glorieta Mi Pedazo de Acordeon', 'Universidad Popular del Cesar (Sabanas)', now());

INSERT INTO reporte (id_viaje, id_reportador, id_reportado, rol_reportado, motivo, descripcion, fecha_creacion, fecha_actualizacion) VALUES
(3, 2, 5, 'conductor', 'conduccion-imprudente', 'Exceso de velocidad en el trayecto.', now(), now());

COMMIT;
