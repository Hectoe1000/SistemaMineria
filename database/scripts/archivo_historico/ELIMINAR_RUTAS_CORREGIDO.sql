-- ============================================================
-- ELIMINAR RUTAS DE IMÁGENES - NOMBRES CORRECTOS
-- Compatible con modo seguro de MySQL
-- ============================================================

SELECT '=== ELIMINANDO RUTAS DE IMÁGENES ===' AS Info;

-- ============================================================
-- PASO 1: VERIFICAR ESTADO ACTUAL
-- ============================================================

SELECT 
    'Imágenes de Evidencia' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

SELECT 
    'Notificaciones de Rechazo' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_notificaciones_rechazo;

-- ============================================================
-- PASO 2: ELIMINAR RUTAS (MODO SEGURO)
-- ============================================================

-- Eliminar solo levantamientos (mantiene evidencias)
DELETE FROM Tbl_ImagenesRegistro 
WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';

SELECT CONCAT('Levantamientos eliminados: ', ROW_COUNT()) AS Resultado;

-- Eliminar TODAS las imágenes (descomenta si quieres eliminar evidencias también)
-- DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes 
WHERE idImagenPendiente > 0;

SELECT CONCAT('Pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo 
WHERE idRechazo > 0;

SELECT CONCAT('Notificaciones eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT '=== ESTADO DESPUÉS DE LA LIMPIEZA ===' AS Info;

SELECT 
    'Imágenes de Evidencia' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

SELECT 
    'Total Imágenes en BD' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== LIMPIEZA COMPLETADA ===' AS Info;
SELECT 'Rutas eliminadas correctamente' AS Estado;
SELECT 'Los archivos físicos NO se eliminan automáticamente' AS Nota;
