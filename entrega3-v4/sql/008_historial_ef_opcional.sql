-- OPCIONAL: historial de migraciones de Entity Framework Core.
-- NO ejecutar hasta comparar los archivos de migración reales del backend con el
-- esquema instalado. Registrar migraciones como aplicadas sin esa verificación puede
-- hacer que Database.Migrate omita operaciones DDL que la base todavía necesita.

INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion") VALUES
('20261102122203_InitialUsersYeferson', '10.0.14'),
('20261103025606_Viajes', '10.0.14'),
('20261106001947_Full', '10.0.14'),
('20261109224507_AddVehiculosRelacionados', '10.0.14'),
('20261109225125_Vehiculo', '10.0.14'),
('20261109230430_conectado', '10.0.14'),
('20261109230814_conectado-viaje', '10.0.14'),
('20261109231916_Sobrecarga', '10.0.14'),
('20261110001809_Ruta', '10.0.14'),
('20261110012031_Actualizacion-500', '10.0.14'),
('20261110014658_Actualizacion-501', '10.0.14'),
('20261110020006_ViajeOrigenDestino', '10.0.14'),
('20261110193754_ReservasViaje', '10.0.14'),
('20261111204210_ViajesApiFields', '10.0.14'),
('20261113171759_VerificacionCorreo', '10.0.14'),
('20261114032000_EliminarRegistroPendiente', '10.0.14'),
('20261115000000_ViajeVehiculo', '10.0.14'),
('20261115214605_TablasFaltantesPdf', '10.0.14'),
('20261116023720_IdentidadExterna', '10.0.14'),
('20261116033039_RecuperacionContrasena', '10.0.14'),
('20261117053519_SolicitudEstadoViaje', '10.0.14'),
('20261118184903_QuitarConductorVehiculoViaje', '10.0.14'),
('20261119234519_QuitarVerificacionYRecuperacionCorreo', '10.0.14'),
('20261120023407_AgregarCamposVehiculo', '10.0.14'),
('20261120180500_QuitarFotoVehiculo', '10.0.14'),
('20261122034719_AgregarFotoPerfilUsuario', '10.0.14'),
('20261122171726_AgregarDescripcionUsuario', '10.0.14'),
('20261122212708_AgregarPlacaVehiculos', '10.0.14'),
('20261122232101_AgregarNotificaciones', '10.0.14'),
('20261123005031_QuitarFotoPerfilVehiculo', '10.0.14'),
('20261123164909_AgregarReportes', '10.0.14'),
('20261123172436_AgregarAdministradorYRevisionReportes', '10.0.14'),
('20261124070006_AgregarVerificacionVehiculos', '10.0.14')
ON CONFLICT ("MigrationId") DO NOTHING;
