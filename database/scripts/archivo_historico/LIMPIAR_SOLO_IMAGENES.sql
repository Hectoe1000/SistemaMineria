-- ============================================================
-- LIMPIAR SOLO IMÁGENES - VERSIÓN SIMPLIFICADA
-- Solo usa las tablas que existen en tu BD
-- ============================================================

-- Ver estado actual
SELECT 'ANTES DE LIMPIAR' AS Estado;
SELECT COUNT(*) AS 'Total Imágenes' FROM Tbl_ImagenesRegistro;
SELECT COUNT(*) AS 'Evidencias' FROM Tbl_ImagenesRegistro WHERE TipoImagen = 'EVIDENCIA';
SELECT COUNT(*) AS 'Levantamientos' FROM Tbl_ImagenesRegistro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT COUNT(*) AS 'Pendientes' FROM tbl_imagenes_pendientes;

-- Eliminar solo levantamientos (mantiene evidencias)
DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;

-- Ver estado final
SELECT 'DESPUÉS DE LIMPIAR' AS Estado;
SELECT COUNT(*) AS 'Total Imágenes' FROM Tbl_ImagenesRegistro;
SELECT COUNT(*) AS 'Evidencias' FROM Tbl_ImagenesRegistro WHERE TipoImagen = 'EVIDENCIA';
SELECT COUNT(*) AS 'Levantamientos (debe ser 0)' FROM Tbl_ImagenesRegistro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT COUNT(*) AS 'Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;
