-- ============================================================
-- RESET SIMPLE: Eliminar imágenes y resetear a PENDIENTE
-- ============================================================

-- Deshabilitar modo seguro temporalmente
SET SQL_SAFE_UPDATES = 0;

-- 1. Eliminar imágenes de levantamiento
DELETE FROM Tbl_Imagen_Registro WHERE TipoImagen = 'LEVANTAMIENTO';

-- 2. Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;

-- 3. Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo;

-- 4. Cambiar todos los reportes a PENDIENTE (idEstado = 1)
UPDATE Tbl_Registro SET idEstado = 1;

-- Rehabilitar modo seguro
SET SQL_SAFE_UPDATES = 1;

-- Verificar
SELECT 'RESET COMPLETADO' AS Estado;
SELECT COUNT(*) AS 'Reportes en PENDIENTE' FROM Tbl_Registro WHERE idEstado = 1;
SELECT COUNT(*) AS 'Imágenes Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;
