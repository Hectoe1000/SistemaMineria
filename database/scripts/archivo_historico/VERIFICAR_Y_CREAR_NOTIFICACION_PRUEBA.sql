-- ============================================
-- VERIFICAR Y CREAR NOTIFICACIÓN DE PRUEBA
-- ============================================

USE sistema_reportes;

-- 1. Verificar si la tabla existe
SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ Tabla tbl_notificaciones EXISTE'
        ELSE '❌ Tabla tbl_notificaciones NO EXISTE - Ejecuta 004_sistema_notificaciones_general.sql'
    END AS Estado
FROM information_schema.tables 
WHERE table_schema = 'sistema_reportes' 
AND table_name = 'tbl_notificaciones';

-- 2. Ver estructura de la tabla (si existe)
DESCRIBE tbl_notificaciones;

-- 3. Ver notificaciones existentes
SELECT 
    n.*,
    u.Dni as UsuarioDestino,
    u.Rol,
    r.Codigo
FROM tbl_notificaciones n
LEFT JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
LEFT JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
ORDER BY n.FechaCreacion DESC;

-- 4. Contar notificaciones por usuario
SELECT 
    u.Dni,
    u.Rol,
    COUNT(*) as TotalNotificaciones,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas,
    SUM(CASE WHEN n.Visto = 1 THEN 1 ELSE 0 END) as Vistas
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
GROUP BY u.idUsuario, u.Dni, u.Rol;

-- 5. CREAR NOTIFICACIÓN DE PRUEBA
-- Ajusta los IDs según tu base de datos

-- Para ADMINISTRADOR (notificación de imagen subida)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    u.idUsuario,
    'IMAGEN_SUBIDA',
    1,  -- idRegistro (ajusta según tu BD)
    'Nueva imagen de levantamiento subida para el reporte 001-01 (PRUEBA)',
    NOW(),
    0
FROM tbl_usuario u
WHERE u.Rol = 'ADMINISTRADOR'
LIMIT 1;

-- Para SUPERVISOR (notificación de imagen rechazada)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    u.idUsuario,
    'IMAGEN_RECHAZADA',
    1,  -- idRegistro (ajusta según tu BD)
    'Imagen rechazada para el reporte 001-01: Foto borrosa, por favor tomar nueva fotografía (PRUEBA)',
    NOW(),
    0
FROM tbl_usuario u
WHERE u.Rol = 'SUPERVISOR'
LIMIT 1;

-- 6. Verificar que se crearon
SELECT 
    '✅ Notificaciones de prueba creadas' AS Resultado,
    COUNT(*) as Total
FROM tbl_notificaciones
WHERE Mensaje LIKE '%PRUEBA%';

-- 7. Ver las notificaciones creadas
SELECT 
    n.idNotificacion,
    n.Tipo,
    u.Dni as UsuarioDestino,
    u.Rol,
    n.Mensaje,
    n.Visto,
    n.FechaCreacion
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
WHERE n.Mensaje LIKE '%PRUEBA%'
ORDER BY n.FechaCreacion DESC;
