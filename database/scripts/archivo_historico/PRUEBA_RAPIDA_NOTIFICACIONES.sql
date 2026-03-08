-- ============================================
-- PRUEBA RÁPIDA DE NOTIFICACIONES
-- Ejecuta este script completo en MySQL Workbench
-- ============================================

USE sistema_reportes;

-- Desactivar modo seguro temporalmente
SET SQL_SAFE_UPDATES = 0;

-- PASO 1: Crear la tabla si no existe
CREATE TABLE IF NOT EXISTS tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL,
    Tipo VARCHAR(50) NOT NULL,
    idRegistro INT NOT NULL,
    Mensaje TEXT NOT NULL,
    FechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    Visto TINYINT DEFAULT 0,
    FechaVisto DATETIME NULL,
    
    INDEX idx_usuario_visto (idUsuarioDestino, Visto),
    INDEX idx_fecha (FechaCreacion),
    INDEX idx_tipo (Tipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SELECT '✅ Tabla verificada/creada' AS Paso1;

-- PASO 2: Limpiar notificaciones de prueba anteriores
DELETE FROM tbl_notificaciones WHERE Mensaje LIKE '%PRUEBA%';
SELECT '✅ Notificaciones de prueba anteriores eliminadas' AS Paso2;

-- PASO 3: Obtener IDs de usuarios
SELECT 
    '📋 Usuarios disponibles:' AS Info,
    idUsuario,
    Dni,
    Rol
FROM tbl_usuario
ORDER BY Rol, idUsuario;

-- PASO 4: Crear notificación para el PRIMER ADMINISTRADOR
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    u.idUsuario,
    'IMAGEN_SUBIDA',
    COALESCE((SELECT MIN(idRegistro) FROM Tbl_Registro), 1),
    CONCAT('🔔 PRUEBA: Nueva imagen subida para validación - ', NOW()),
    NOW(),
    0
FROM tbl_usuario u
WHERE u.Rol = 'ADMINISTRADOR'
ORDER BY u.idUsuario
LIMIT 1;

SELECT '✅ Notificación creada para ADMINISTRADOR' AS Paso4;

-- PASO 5: Crear notificación para el PRIMER SUPERVISOR
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    u.idUsuario,
    'IMAGEN_RECHAZADA',
    COALESCE((SELECT MIN(idRegistro) FROM Tbl_Registro), 1),
    CONCAT('❌ PRUEBA: Imagen rechazada - Foto borrosa - ', NOW()),
    NOW(),
    0
FROM tbl_usuario u
WHERE u.Rol = 'SUPERVISOR'
ORDER BY u.idUsuario
LIMIT 1;

SELECT '✅ Notificación creada para SUPERVISOR' AS Paso5;

-- PASO 6: Verificar notificaciones creadas
SELECT 
    '📬 NOTIFICACIONES CREADAS:' AS Resultado,
    n.idNotificacion,
    n.Tipo,
    u.Dni as Usuario,
    u.Rol,
    n.Mensaje,
    n.Visto,
    n.FechaCreacion
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
WHERE n.Mensaje LIKE '%PRUEBA%'
ORDER BY n.FechaCreacion DESC;

-- PASO 7: Contar notificaciones no vistas por usuario
SELECT 
    '📊 RESUMEN POR USUARIO:' AS Info,
    u.Dni,
    u.Rol,
    COUNT(*) as TotalNotificaciones,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
GROUP BY u.idUsuario, u.Dni, u.Rol;

-- PASO 8: Instrucciones finales
SELECT 
    '✅ PRUEBA COMPLETADA' AS Estado,
    'Ahora recarga la página (Ctrl+F5) y deberías ver el badge en la campana' AS Instruccion,
    'Si no aparece, abre la consola del navegador (F12) y busca errores' AS Debug;

-- Reactivar modo seguro
SET SQL_SAFE_UPDATES = 1;
