-- ============================================
-- VERIFICAR SISTEMA DE NOTIFICACIONES
-- Script de diagnóstico completo
-- ============================================

USE sistema_reportes;

SET SQL_SAFE_UPDATES = 0;

-- ============================================
-- 1. VERIFICAR QUE LA TABLA EXISTE
-- ============================================
SELECT '=== 1. VERIFICAR TABLA ===' AS '';

SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ Tabla tbl_notificaciones EXISTE'
        ELSE '❌ Tabla tbl_notificaciones NO EXISTE'
    END AS Estado
FROM information_schema.tables 
WHERE table_schema = 'sistema_reportes' 
AND table_name = 'tbl_notificaciones';

-- ============================================
-- 2. VERIFICAR ESTRUCTURA DE LA TABLA
-- ============================================
SELECT '=== 2. ESTRUCTURA DE LA TABLA ===' AS '';

DESCRIBE tbl_notificaciones;

-- ============================================
-- 3. VERIFICAR USUARIOS Y ROLES
-- ============================================
SELECT '=== 3. USUARIOS Y ROLES ===' AS '';

SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
ORDER BY r.NombreRol, u.Dni;

-- ============================================
-- 4. VERIFICAR REGISTROS DISPONIBLES
-- ============================================
SELECT '=== 4. REGISTROS DISPONIBLES ===' AS '';

SELECT 
    idRegistro,
    Codigo,
    Ubicacion,
    (SELECT Estado FROM Tbl_Estado WHERE idEstado = Tbl_Registro.idEstado) as Estado
FROM Tbl_Registro
LIMIT 10;

-- ============================================
-- 5. CONTAR NOTIFICACIONES EXISTENTES
-- ============================================
SELECT '=== 5. NOTIFICACIONES EXISTENTES ===' AS '';

SELECT 
    COUNT(*) as TotalNotificaciones,
    SUM(CASE WHEN Visto = 0 THEN 1 ELSE 0 END) as NoVistas,
    SUM(CASE WHEN Visto = 1 THEN 1 ELSE 0 END) as Vistas
FROM tbl_notificaciones;

-- ============================================
-- 6. NOTIFICACIONES POR USUARIO
-- ============================================
SELECT '=== 6. NOTIFICACIONES POR USUARIO ===' AS '';

SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol,
    COUNT(n.idNotificacion) as TotalNotificaciones,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas,
    SUM(CASE WHEN n.Visto = 1 THEN 1 ELSE 0 END) as Vistas
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
LEFT JOIN tbl_notificaciones n ON u.idUsuario = n.idUsuarioDestino
GROUP BY u.idUsuario, u.Dni, r.NombreRol
ORDER BY r.NombreRol, u.Dni;

-- ============================================
-- 7. DETALLE DE NOTIFICACIONES
-- ============================================
SELECT '=== 7. DETALLE DE NOTIFICACIONES ===' AS '';

SELECT 
    n.idNotificacion,
    u.Dni as UsuarioDestino,
    r.NombreRol,
    n.Tipo,
    reg.Codigo as CodigoReporte,
    n.Mensaje,
    n.FechaCreacion,
    CASE WHEN n.Visto = 0 THEN '❌ No Vista' ELSE '✅ Vista' END as Estado,
    n.FechaVisto
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
INNER JOIN Tbl_Registro reg ON n.idRegistro = reg.idRegistro
ORDER BY n.FechaCreacion DESC
LIMIT 20;

-- ============================================
-- 8. PROBAR QUERY DEL ENDPOINT /api/notificaciones
-- ============================================
SELECT '=== 8. QUERY DEL ENDPOINT (Usuario ID = 1) ===' AS '';

-- Simular query para usuario ADMINISTRADOR (idUsuario = 1)
SELECT 
    n.idNotificacion,
    n.Tipo as tipo,
    n.idRegistro,
    n.Mensaje as mensaje,
    n.FechaCreacion as fecha,
    r.Codigo as codigo
FROM tbl_notificaciones n
INNER JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
WHERE n.idUsuarioDestino = 1 AND n.Visto = 0
ORDER BY n.FechaCreacion DESC
LIMIT 10;

SELECT '=== 9. QUERY DEL ENDPOINT (Usuario ID = 2) ===' AS '';

-- Simular query para usuario SUPERVISOR (idUsuario = 2)
SELECT 
    n.idNotificacion,
    n.Tipo as tipo,
    n.idRegistro,
    n.Mensaje as mensaje,
    n.FechaCreacion as fecha,
    r.Codigo as codigo
FROM tbl_notificaciones n
INNER JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
WHERE n.idUsuarioDestino = 2 AND n.Visto = 0
ORDER BY n.FechaCreacion DESC
LIMIT 10;

-- ============================================
-- 10. VERIFICAR FOREIGN KEYS
-- ============================================
SELECT '=== 10. FOREIGN KEYS ===' AS '';

SELECT 
    CONSTRAINT_NAME,
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'sistema_reportes'
AND TABLE_NAME = 'tbl_notificaciones'
AND REFERENCED_TABLE_NAME IS NOT NULL;

-- ============================================
-- 11. VERIFICAR ÍNDICES
-- ============================================
SELECT '=== 11. ÍNDICES ===' AS '';

SHOW INDEX FROM tbl_notificaciones;

SET SQL_SAFE_UPDATES = 1;

SELECT '✅ VERIFICACIÓN COMPLETADA' AS '';
