-- ============================================================
-- ELIMINAR TODAS LAS RUTAS DE IMÁGENES - VERSIÓN SIMPLE
-- ============================================================
-- Copia y pega todo este script en MySQL Workbench
-- ============================================================

-- Deshabilitar modo seguro
SET SQL_SAFE_UPDATES = 0;

-- Eliminar todas las rutas de imágenes
DELETE FROM Tbl_Imagen_Registro;
DELETE FROM tbl_imagenes_pendientes;
DELETE FROM tbl_notificaciones_rechazo;

-- Rehabilitar modo seguro
SET SQL_SAFE_UPDATES = 1;

-- Verificar
SELECT 'RUTAS ELIMINADAS' AS Estado;
SELECT COUNT(*) AS 'Imágenes en BD (debe ser 0)' FROM Tbl_Imagen_Registro;
SELECT COUNT(*) AS 'Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;

-- ============================================================
-- IMPORTANTE: Los archivos físicos NO se eliminan
-- Para eliminar archivos físicos, ejecuta:
-- - Windows: scripts/limpiar_imagenes.bat
-- - PowerShell: scripts/limpiar_imagenes.ps1  
-- - Python: python scripts/limpiar_imagenes_uploads.py
-- ============================================================
