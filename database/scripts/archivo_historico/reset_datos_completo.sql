-- ============================================================
-- SCRIPT: Limpiar imágenes y resetear estados
-- Fecha: 2026-03-05
-- Propósito: Mantener registros pero limpiar imágenes y poner todo en PENDIENTE
-- ============================================================

USE sistema_reportes;

-- Deshabilitar modo seguro temporalmente
SET SQL_SAFE_UPDATES = 0;

-- ============================================================
-- PASO 1: Eliminar imágenes pendientes (PRIMERO)
-- ============================================================

-- Deshabilitar verificación de foreign keys temporalmente
SET FOREIGN_KEY_CHECKS = 0;

-- Eliminar TODAS las imágenes pendientes sin importar FK
TRUNCATE TABLE tbl_imagenes_pendientes;

SET FOREIGN_KEY_CHECKS = 1;

SELECT '✅ Imágenes pendientes eliminadas' AS Resultado;

-- ============================================================
-- PASO 2: Limpiar campos de imágenes y cambiar a PENDIENTE
-- ============================================================

-- Obtener ID del estado PENDIENTE
SET @id_estado_pendiente = (SELECT idEstado FROM Tbl_Estado WHERE Estado = 'PENDIENTE' LIMIT 1);

-- Actualizar todos los registros
UPDATE Tbl_Registro
SET 
    Evidencia = NULL,
    EvidenciaLevantamiento = NULL,
    idEstado = @id_estado_pendiente;

-- Habilitar modo seguro nuevamente
SET SQL_SAFE_UPDATES = 1;

SELECT '✅ Todos los registros actualizados' AS Resultado;
SELECT '📋 Imágenes eliminadas (Evidencia y EvidenciaLevantamiento = NULL)' AS Detalle1;
SELECT '🔄 Todos los estados cambiados a PENDIENTE' AS Detalle2;

-- ============================================================
-- PASO 3: Verificar resultados
-- ============================================================

SELECT 
    r.idRegistro,
    r.Codigo,
    r.Descripcion,
    e.Estado,
    r.Evidencia,
    r.EvidenciaLevantamiento,
    r.PersonalResponsable
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
ORDER BY r.idRegistro;

SELECT COUNT(*) as 'Total Registros' FROM Tbl_Registro;
SELECT COUNT(*) as 'Registros PENDIENTE' FROM Tbl_Registro r 
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado 
WHERE e.Estado = 'PENDIENTE';
SELECT COUNT(*) as 'Imágenes Pendientes' FROM tbl_imagenes_pendientes;
