-- ============================================
-- APLICAR MIGRACIÓN DE NOTIFICACIONES
-- Script completo para crear tabla y datos de prueba
-- Fecha: 6 de marzo de 2026
-- ============================================

USE sistema_reportes;

-- Desactivar modo seguro temporalmente
SET SQL_SAFE_UPDATES = 0;

-- ============================================
-- PASO 1: ELIMINAR TABLA SI EXISTE (para empezar limpio)
-- ============================================
DROP TABLE IF EXISTS tbl_notificaciones;

-- ============================================
-- PASO 2: CREAR TABLA DE NOTIFICACIONES
-- ============================================
CREATE TABLE tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL,
    Tipo VARCHAR(50) NOT NULL, -- 'IMAGEN_SUBIDA', 'IMAGEN_RECHAZADA', 'IMAGEN_APROBADA'
    idRegistro INT NOT NULL,
    Mensaje TEXT NOT NULL,
    FechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    Visto TINYINT DEFAULT 0,
    FechaVisto DATETIME NULL,
    
    FOREIGN KEY (idUsuarioDestino) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    
    INDEX idx_usuario_visto (idUsuarioDestino, Visto),
    INDEX idx_fecha (FechaCreacion),
    INDEX idx_tipo (Tipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SELECT '✅ Tabla tbl_notificaciones creada exitosamente' AS Resultado;

-- ============================================
-- PASO 3: VERIFICAR ESTRUCTURA
-- ============================================
DESCRIBE tbl_notificaciones;

-- ============================================
-- PASO 4: CREAR NOTIFICACIONES DE PRUEBA
-- ============================================

-- Obtener IDs de usuarios (ADMINISTRADOR y SUPERVISOR)
SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
ORDER BY r.NombreRol;

-- Obtener registros disponibles
SELECT idRegistro, Codigo, Ubicacion 
FROM Tbl_Registro 
LIMIT 5;

-- Insertar notificaciones de prueba para ADMINISTRADOR (idUsuario = 1)
-- Tipo: IMAGEN_SUBIDA (cuando supervisor sube imagen)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    1 as idUsuarioDestino,
    'IMAGEN_SUBIDA' as Tipo,
    r.idRegistro,
    CONCAT('Nueva imagen subida para el reporte ', r.Codigo) as Mensaje,
    NOW() as FechaCreacion,
    0 as Visto
FROM Tbl_Registro r
LIMIT 2;

-- Insertar notificaciones de prueba para SUPERVISOR (idUsuario = 2)
-- Tipo: IMAGEN_RECHAZADA (cuando administrador rechaza imagen)
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    2 as idUsuarioDestino,
    'IMAGEN_RECHAZADA' as Tipo,
    r.idRegistro,
    CONCAT('Imagen rechazada para el reporte ', r.Codigo) as Mensaje,
    NOW() as FechaCreacion,
    0 as Visto
FROM Tbl_Registro r
LIMIT 2;

SELECT '✅ Notificaciones de prueba creadas' AS Resultado;

-- ============================================
-- PASO 5: VERIFICAR NOTIFICACIONES CREADAS
-- ============================================

-- Ver todas las notificaciones
SELECT 
    n.idNotificacion,
    n.idUsuarioDestino,
    u.Dni as UsuarioDestino,
    n.Tipo,
    n.idRegistro,
    r.Codigo,
    n.Mensaje,
    n.FechaCreacion,
    n.Visto
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
ORDER BY n.FechaCreacion DESC;

-- Contar notificaciones por usuario
SELECT 
    u.Dni,
    r.NombreRol,
    COUNT(*) as TotalNotificaciones,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
GROUP BY u.Dni, r.NombreRol;

-- Reactivar modo seguro
SET SQL_SAFE_UPDATES = 1;

SELECT '✅ MIGRACIÓN COMPLETADA - Sistema de notificaciones listo' AS Resultado;
