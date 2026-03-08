-- ============================================================
-- ELIMINAR RUTAS DE IMÁGENES - VERSIÓN FINAL
-- Solo elimina de tablas que existen
-- Compatible con modo seguro de MySQL
-- ============================================================

SELECT '=== LIMPIEZA DE RUTAS DE IMÁGENES ===' AS Info;

-- ============================================================
-- PASO 1: VERIFICAR QUÉ TABLAS EXISTEN
-- ============================================================

SELECT 
    TABLE_NAME AS 'Tablas de Imágenes Disponibles'
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'sistema_reportes' 
AND (TABLE_NAME LIKE '%imagen%' OR TABLE_NAME LIKE '%Imagen%')
ORDER BY TABLE_NAME;

-- ============================================================
-- PASO 2: MOSTRAR ESTADO ACTUAL (solo tablas que existen)
-- ============================================================

-- Verificar Tbl_ImagenesRegistro
SELECT 
    'Tbl_ImagenesRegistro - Evidencias' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Tbl_ImagenesRegistro - Levantamientos' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'LEVANTAMIENTO';

-- Verificar tbl_imagenes_pendientes (si existe)
SELECT 
    'tbl_imagenes_pendientes' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes
WHERE idImagenPendiente > 0;

-- Si la tabla de notificaciones no existe, esta consulta fallará
-- Puedes comentarla si no tienes esa tabla
-- SELECT 
--     'tbl_notificaciones_rechazo' AS Tipo,
--     COUNT(*) AS Cantidad
-- FROM tbl_notificaciones_rechazo;

-- ============================================================
-- PASO 3: ELIMINAR RUTAS (MODO SEGURO)
-- ============================================================

SELECT '=== ELIMINANDO RUTAS ===' AS Info;

-- Eliminar solo levantamientos de Tbl_ImagenesRegistro
DELETE FROM Tbl_ImagenesRegistro 
WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';

SELECT CONCAT('Levantamientos eliminados: ', ROW_COUNT()) AS Resultado;

-- Eliminar TODAS las imágenes (descomenta si quieres eliminar evidencias también)
-- DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes 
WHERE idImagenPendiente > 0;

SELECT CONCAT('Pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar notificaciones (solo si la tabla existe - comenta si no existe)
-- DELETE FROM tbl_notificaciones_rechazo WHERE idRechazo > 0;
-- SELECT CONCAT('Notificaciones eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 4: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT '=== ESTADO DESPUÉS DE LA LIMPIEZA ===' AS Info;

SELECT 
    'Evidencias (mantenidas)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Levantamientos (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Pendientes (debe ser 0)' AS Tipo,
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
SELECT 'Rutas de levantamientos eliminadas' AS Estado;
SELECT 'Imágenes de evidencia mantenidas' AS Nota1;
SELECT 'Los archivos físicos NO se eliminan' AS Nota2;
