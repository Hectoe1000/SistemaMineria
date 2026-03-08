-- ============================================================
-- ELIMINAR RUTAS - VERSIÓN SIMPLE (MODO SEGURO)
-- ============================================================
-- Copia y pega en MySQL Workbench
-- Funciona con SQL_SAFE_UPDATES activado
-- ============================================================

-- Opción 1: Eliminar SOLO levantamientos (mantiene evidencias)
DELETE FROM Tbl_Imagen_Registro WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;
DELETE FROM tbl_notificaciones_rechazo WHERE idRechazo > 0;

-- Verificar
SELECT COUNT(*) AS 'Levantamientos (debe ser 0)' FROM Tbl_Imagen_Registro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT COUNT(*) AS 'Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;

-- ============================================================
-- Opción 2: Eliminar TODAS las imágenes (descomenta las siguientes líneas)
-- ============================================================

-- DELETE FROM Tbl_Imagen_Registro WHERE idImagen > 0;
-- DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;
-- DELETE FROM tbl_notificaciones_rechazo WHERE idRechazo > 0;

-- SELECT COUNT(*) AS 'Total Imágenes (debe ser 0)' FROM Tbl_Imagen_Registro;
