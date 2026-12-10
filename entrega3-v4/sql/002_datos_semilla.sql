-- COZYMOV_DB | Entrega 3
-- 002 - Datos semilla ficticios. Ejecutar después de 001_esquema_base.sql.
-- Se conservan las fechas ficticias del script original para mantener la semilla
-- coherente con el material entregado por el grupo. No representan oferta real vigente.

BEGIN;

-- 1. Usuarios (datos ficticios; AA== es un marcador y NO es una contraseña válida).
INSERT INTO "Usuarios"
("Cedula", "PrimerNombre", "SegundoNombre", "PrimerApellido", "SegundoApellido", "Edad", "Correo", "Contrasena", rol, ocupacion, fechaderegistro)
VALUES
('DEMO-COZ-0001', 'Usuario', '', 'Demo', 'Uno', 20, 'usuario1@cozymov.test', 'AA==', 'usuario', 'Estudiante', now()),
('DEMO-COZ-0002', 'Usuario', '', 'Demo', 'Dos', 21, 'usuario2@cozymov.test', 'AA==', 'usuario', 'Estudiante', now()),
('DEMO-COZ-0003', 'Usuario', '', 'Demo', 'Tres', 22, 'usuario3@cozymov.test', 'AA==', 'usuario', 'Estudiante', now()),
('DEMO-COZ-0004', 'Usuario', '', 'Demo', 'Cuatro', 19, 'usuario4@cozymov.test', 'AA==', 'usuario', 'Estudiante', now()),
('DEMO-COZ-0005', 'Usuario', '', 'Demo', 'Cinco', 23, 'usuario5@cozymov.test', 'AA==', 'usuario', 'Estudiante', now());

-- 1.1. Identidades externas ficticias (proveedor Google; sub no corresponde a una cuenta real).
INSERT INTO identidad_externa (id_usuario, proveedor, sub, fecha_vinculacion) VALUES
(1, 'Google', 'google-sub-demo-cozymov-0001', now()),
(2, 'Google', 'google-sub-demo-cozymov-0002', now());

-- 2. Rutas
INSERT INTO ruta (origen, destino, lat_origen, lon_origen, lat_destino, lon_destino) VALUES
('Glorieta Mi Pedazo de Acordeon', 'Universidad Popular del Cesar (Sabanas)', 10.463100, -73.253200, 10.485200, -73.268100),
('Centro Comercial Guatapuri', 'Universidad Popular del Cesar (Hurtado)', 10.491500, -73.247800, 10.478900, -73.259400),
('Terminal de Transportes de Valledupar', 'Universidad Popular del Cesar (Sabanas)', 10.442100, -73.270100, 10.485200, -73.268100),
('Ciudadela 4 Centenarios', 'Universidad Popular del Cesar (Sabanas)', 10.451200, -73.261500, 10.485200, -73.268100),
('Barrio Los Mayales', 'Universidad Popular del Cesar (Hurtado)', 10.438900, -73.250100, 10.478900, -73.259400);

-- 3. Teléfonos
INSERT INTO telefono_usuario (id_usuario, telefono) VALUES
(1, 'DEMO-TEL-0001'), (1, 'DEMO-TEL-0002'), (2, 'DEMO-TEL-0003'), (3, 'DEMO-TEL-0004'), (4, 'DEMO-TEL-0005');

-- 4. Preferencias
INSERT INTO preferencia (id_usuario, prioridad_costo, prioridad_tiempo, preferir_compartir) VALUES
(1, 4, 5, TRUE), (2, 5, 3, TRUE), (3, 3, 4, FALSE), (4, 5, 5, TRUE), (5, 2, 4, TRUE);

-- 5. Vehículos
INSERT INTO vehiculo (id_usuario, tipo, marca, modelo, capacidad, estado_verificacion, fecha_registro) VALUES
(1, 'automovil', 'Chevrolet', 'Spark GT 2018', 4, 'aprobado', now()),
(3, 'moto', 'Yamaha', 'FZ 2.0 2021', 1, 'aprobado', now()),
(4, 'bicicleta_electrica', 'Xiaomi', 'Himo C20', 1, 'pendiente', now()),
(2, 'automovil', 'Renault', 'Logan 2020', 4, 'pendiente', now()),
(5, 'moto', 'Bajaj', 'Pulsar NS 200', 1, 'aprobado', now());

-- 6. Especializaciones. Los identificadores de vehículo comienzan en 1 en una base vacía.
INSERT INTO automovil (id_vehiculo, numero_puertas, placa) VALUES (1, 4, 'ABC123'), (4, 4, 'DEF456');
INSERT INTO moto (id_vehiculo, modalidad, placa) VALUES (2, 'particular', 'GHI12D'), (5, 'particular', 'JKL34E');
INSERT INTO bicicleta_electrica (id_vehiculo, numero_serie, velocidad_maxima, capacidad_peso, casco, luces)
VALUES (3, 'HIMO-C20-0001', 25.00, 100.00, TRUE, TRUE);

-- 7. Viajes de demostración (fechas históricas conservadas del conjunto original)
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
(3, 1, '2026-10-15 08:00:00', '11:45:00', 3000.00, TRUE, 'pendiente', NULL),
(1, 4, '2026-10-15 18:00:00', '12:15:00', 4000.00, TRUE, 'pendiente', NULL),
(5, 5, '2026-10-15 19:00:00', '05:45:00', 2500.00, FALSE, 'pendiente', NULL);

-- 9. Reservas (dos activas; las demás completadas)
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

-- 11. Calificaciones asociadas a reservas completadas y sus participantes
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
