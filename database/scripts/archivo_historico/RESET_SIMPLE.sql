-- ============================================================
-- RESET SIMPLE: Todos los reportes a PENDIENTE
-- ============================================================

USE sistema_reportes;

-- Desactivar modo seguro
SET SQL_SAFE_UPDATES = 0;

-- Limpiar imágenes
DELETE FROM tbl_imagenes_pendientes;
DELETE FROM Tbl_ImagenesRegistro;

-- Cambiar todos los reportes a PENDIENTE (idEstado = 1)
UPDATE Tbl_Registro
SET idEstado = 1,
    Evidencia = NULL,
    EvidenciaLevantamiento = NULL;

-- Reactivar modo seguro
SET SQL_SAFE_UPDATES = 1;

-- Verificar resultado
SELECT 
    e.Estado,
    COUNT(*) as Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

SELECT '✅ Reset completado - Todos los reportes en PENDIENTE' AS Resultado;
