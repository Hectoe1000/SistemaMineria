-- ============================================
-- FIX COMPLETO DEL SISTEMA DE NOTIFICACIONES
-- Script todo-en-uno para corregir el sistema
-- Ejecutar este script en MySQL Workbench
-- ============================================

USE sistema_reportes;

SET SQL_SAFE_UPDATES = 0;

SELECT '🔧 INICIANDO CORRECCIÓN DEL SISTEMA DE NOTIFICACIONES...' AS '';
SELECT '' AS '';

-- ============================================
-- PASO 1: VERIFICAR ESTADO ACTUAL
-- ============================================
SELECT '📋 PASO 1: VERIFICAR ESTADO ACTUAL' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN '⚠️  Tabla tbl_notificaciones YA EXISTE (se recreará)'
        ELSE '❌ Tabla tbl_notificaciones NO EXISTE (se creará)'
    END AS 'Estado Actual'
FROM information_schema.tables 
WHERE table_schema = 'sistema_reportes' 
AND table_name = 'tbl_notificaciones';

SELECT '' AS '';

-- ============================================
-- PASO 2: ELIMINAR TABLA SI EXISTE
-- ============================================
SELECT '🗑️  PASO 2: LIMPIAR TABLA ANTERIOR (si existe)' AS '';
SELECT '─────────────────────────────────────' AS '';

DROP TABLE IF EXISTS tbl_notificaciones;

SELECT '✅ Tabla anterior eliminada (si existía)' AS '';
SELECT '' AS '';

-- ============================================
-- PASO 3: CREAR TABLA DE NOTIFICACIONES
-- ============================================
SELECT '🏗️  PASO 3: CREAR TABLA tbl_notificaciones' AS '';
SELECT '─────────────────────────────────────' AS '';

CREATE TABLE tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL COMMENT 'Usuario que recibe la notificación',
    Tipo VARCHAR(50) NOT NULL COMMENT 'IMAGEN_SUBIDA, IMAGEN_RECHAZADA, IMAGEN_APROBADA',
    idRegistro INT NOT NULL COMMENT 'Reporte relacionado',
    Mensaje TEXT NOT NULL COMMENT 'Mensaje descriptivo de la notificación',
    FechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT 'Cuándo se creó la notificación',
    Visto TINYINT DEFAULT 0 COMMENT '0 = No vista, 1 = Vista',
    FechaVisto DATETIME NULL COMMENT 'Cuándo se marcó como vista',
    
    FOREIGN KEY (idUsuarioDestino) REFERENCES tbl_usuario(idUsuario) ON DELETE CASCADE,
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    
    INDEX idx_usuario_visto (idUsuarioDestino, Visto),
    INDEX idx_fecha (FechaCreacion DESC),
    INDEX idx_tipo (Tipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Notificaciones generales del sistema';

SELECT '✅ Tabla tbl_notificaciones creada exitosamente' AS '';
SELECT '' AS '';

-- ============================================
-- PASO 4: VERIFICAR ESTRUCTURA
-- ============================================
SELECT '🔍 PASO 4: VERIFICAR ESTRUCTURA DE LA TABLA' AS '';
SELECT '─────────────────────────────────────' AS '';

DESCRIBE tbl_notificaciones;

SELECT '' AS '';

-- ============================================
-- PASO 5: VERIFICAR FOREIGN KEYS
-- ============================================
SELECT '🔗 PASO 5: VERIFICAR FOREIGN KEYS' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    CONSTRAINT_NAME as 'Constraint',
    COLUMN_NAME as 'Columna',
    REFERENCED_TABLE_NAME as 'Tabla Referenciada',
    REFERENCED_COLUMN_NAME as 'Columna Referenciada'
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'sistema_reportes'
AND TABLE_NAME = 'tbl_notificaciones'
AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT '' AS '';

-- ============================================
-- PASO 6: VERIFICAR ÍNDICES
-- ============================================
SELECT '📊 PASO 6: VERIFICAR ÍNDICES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    INDEX_NAME as 'Índice',
    COLUMN_NAME as 'Columna',
    INDEX_TYPE as 'Tipo'
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'sistema_reportes'
AND TABLE_NAME = 'tbl_notificaciones'
ORDER BY INDEX_NAME, SEQ_IN_INDEX;

SELECT '' AS '';

-- ============================================
-- PASO 7: VERIFICAR USUARIOS Y ROLES
-- ============================================
SELECT '👥 PASO 7: VERIFICAR USUARIOS Y ROLES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol as Rol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
ORDER BY r.NombreRol, u.Dni;

SELECT '' AS '';

-- ============================================
-- PASO 8: VERIFICAR REGISTROS DISPONIBLES
-- ============================================
SELECT '📝 PASO 8: VERIFICAR REGISTROS DISPONIBLES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    COUNT(*) as 'Total Registros Disponibles'
FROM Tbl_Registro;

SELECT 
    idRegistro,
    Codigo,
    LEFT(Ubicacion, 50) as Ubicacion,
    (SELECT Estado FROM Tbl_Estado WHERE idEstado = Tbl_Registro.idEstado) as Estado
FROM Tbl_Registro
LIMIT 5;

SELECT '' AS '';

-- ============================================
-- PASO 9: CREAR NOTIFICACIONES DE PRUEBA
-- ============================================
SELECT '🧪 PASO 9: CREAR NOTIFICACIONES DE PRUEBA' AS '';
SELECT '─────────────────────────────────────' AS '';

-- Para ADMINISTRADOR (idUsuario = 1)
-- Tipo: IMAGEN_SUBIDA (cuando supervisor sube imagen)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    1,
    'IMAGEN_SUBIDA',
    r.idRegistro,
    CONCAT('🔔 Nueva imagen de levantamiento subida para el reporte ', r.Codigo),
    NOW(),
    0
FROM Tbl_Registro r
LIMIT 3;

SELECT '✅ Notificaciones de prueba creadas para ADMINISTRADOR' AS '';

-- Para SUPERVISOR (idUsuario = 2)
-- Tipo: IMAGEN_RECHAZADA (cuando administrador rechaza imagen)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    2,
    'IMAGEN_RECHAZADA',
    r.idRegistro,
    CONCAT('❌ Imagen rechazada para el reporte ', r.Codigo, ': Calidad insuficiente, por favor volver a subir'),
    NOW(),
    0
FROM Tbl_Registro r
LIMIT 3;

SELECT '✅ Notificaciones de prueba creadas para SUPERVISOR' AS '';
SELECT '' AS '';

-- ============================================
-- PASO 10: VERIFICAR NOTIFICACIONES CREADAS
-- ============================================
SELECT '📬 PASO 10: VERIFICAR NOTIFICACIONES CREADAS' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    COUNT(*) as 'Total Notificaciones',
    SUM(CASE WHEN Visto = 0 THEN 1 ELSE 0 END) as 'No Vistas',
    SUM(CASE WHEN Visto = 1 THEN 1 ELSE 0 END) as 'Vistas'
FROM tbl_notificaciones;

SELECT '' AS '';

-- ============================================
-- PASO 11: DETALLE DE NOTIFICACIONES
-- ============================================
SELECT '📋 PASO 11: DETALLE DE NOTIFICACIONES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    n.idNotificacion as ID,
    u.Dni as Usuario,
    r.NombreRol as Rol,
    n.Tipo,
    reg.Codigo as Reporte,
    LEFT(n.Mensaje, 60) as Mensaje,
    DATE_FORMAT(n.FechaCreacion, '%d/%m/%Y %H:%i') as Fecha,
    CASE WHEN n.Visto = 0 THEN '❌ No Vista' ELSE '✅ Vista' END as Estado
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
INNER JOIN Tbl_Registro reg ON n.idRegistro = reg.idRegistro
ORDER BY n.FechaCreacion DESC;

SELECT '' AS '';

-- ============================================
-- PASO 12: PROBAR QUERY DEL ENDPOINT
-- ============================================
SELECT '🔌 PASO 12: PROBAR QUERY DEL ENDPOINT /api/notificaciones' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 'Query para ADMINISTRADOR (idUsuario = 1):' AS '';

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

SELECT '' AS '';
SELECT 'Query para SUPERVISOR (idUsuario = 2):' AS '';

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

SELECT '' AS '';

-- ============================================
-- PASO 13: RESUMEN FINAL
-- ============================================
SELECT '✅ CORRECCIÓN COMPLETADA EXITOSAMENTE' AS '';
SELECT '═══════════════════════════════════════════════════════════' AS '';
SELECT '' AS '';
SELECT '📊 RESUMEN:' AS '';
SELECT '  ✅ Tabla tbl_notificaciones creada' AS '';
SELECT '  ✅ Estructura verificada (8 campos)' AS '';
SELECT '  ✅ Foreign keys configuradas' AS '';
SELECT '  ✅ Índices creados' AS '';
SELECT '  ✅ Notificaciones de prueba creadas' AS '';
SELECT '  ✅ Queries del endpoint probadas' AS '';
SELECT '' AS '';
SELECT '🎯 PRÓXIMOS PASOS:' AS '';
SELECT '  1. Reiniciar el servidor Flask' AS '';
SELECT '  2. Login como ADMINISTRADOR (DNI: 12345678)' AS '';
SELECT '  3. Verificar campana en header con badge rojo' AS '';
SELECT '  4. Hacer clic en campana → ver notificaciones' AS '';
SELECT '  5. Login como SUPERVISOR (DNI: 87654321)' AS '';
SELECT '  6. Verificar campana con notificaciones de rechazo' AS '';
SELECT '' AS '';
SELECT '📚 DOCUMENTACIÓN:' AS '';
SELECT '  - docs/INSTRUCCIONES_CORRECCION_NOTIFICACIONES.md' AS '';
SELECT '  - docs/RESUMEN_CORRECCION_NOTIFICACIONES.md' AS '';
SELECT '' AS '';
SELECT '🎉 SISTEMA DE NOTIFICACIONES LISTO PARA USAR' AS '';
SELECT '═══════════════════════════════════════════════════════════' AS '';

SET SQL_SAFE_UPDATES = 1;
