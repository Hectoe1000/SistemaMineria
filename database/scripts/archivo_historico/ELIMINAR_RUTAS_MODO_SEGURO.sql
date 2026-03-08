-- ============================================================
-- ELIMINAR RUTAS DE IMÁGENES - MODO SEGURO ACTIVADO
-- Fecha: 2026-03-06
-- Compatible con SQL_SAFE_UPDATES = 1
-- ============================================================

SELECT '=== ELIMINANDO RUTAS DE IMÁGENES (MODO SEGURO) ===' AS Info;

-- ============================================================
-- PASO 1: MOSTRAR ESTADO ACTUAL
-- ============================================================

SELECT 
    'Imágenes de Evidencia' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

-- ============================================================
-- PASO 2: ELIMINAR IMÁGENES (MODO SEGURO)
-- ============================================================

-- Eliminar imágenes de levantamiento (usa WHERE con columna clave)
DELETE FROM Tbl_Imagen_Registro 
WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';

SELECT CONCAT('Levantamientos eliminados: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes de evidencia (opcional - descomenta si quieres)
-- DELETE FROM Tbl_Imagen_Registro 
-- WHERE idImagen > 0 AND TipoImagen = 'EVIDENCIA';

-- Eliminar TODAS las imágenes (evidencias + levantamientos)
-- DELETE FROM Tbl_Imagen_Registro WHERE idImagen > 0;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;
SELECT CONCAT('Pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo WHERE idRechazo > 0;
SELECT CONCAT('Notificaciones eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT '=== ESTADO DESPUÉS DE LA LIMPIEZA ===' AS Info;

SELECT 
    'Imágenes de Evidencia' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

SELECT 
    'Total Imágenes en BD' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== LIMPIEZA COMPLETADA ===' AS Info;
SELECT 'Rutas eliminadas con modo seguro activado' AS Estado;

-- ============================================================
-- NOTAS:
-- ============================================================
-- Este script funciona con SQL_SAFE_UPDATES = 1 (modo seguro)
-- Usa WHERE con columnas clave (idImagen > 0, etc.)
-- Los archivos físicos NO se eliminan
-- ============================================================
