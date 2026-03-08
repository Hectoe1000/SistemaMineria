-- ============================================================
-- SCRIPT: LIMPIAR RUTAS DE IMÁGENES EN BASE DE DATOS
-- Fecha: 2026-03-06
-- Propósito: Eliminar registros de imágenes de la BD
-- ============================================================

-- Deshabilitar modo seguro
SET SQL_SAFE_UPDATES = 0;

SELECT '=== LIMPIEZA DE RUTAS DE IMÁGENES ===' AS Info;

-- ============================================================
-- PASO 1: MOSTRAR ESTADO ACTUAL
-- ============================================================

SELECT '=== ESTADO ANTES DE LA LIMPIEZA ===' AS Info;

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

SELECT 
    'Total de Rutas en BD' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro;

-- ============================================================
-- PASO 2: ELIMINAR TODAS LAS RUTAS DE IMÁGENES
-- ============================================================

SELECT '=== ELIMINANDO RUTAS DE IMÁGENES ===' AS Info;

-- Opción 1: Eliminar SOLO imágenes de levantamiento
DELETE FROM Tbl_Imagen_Registro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT CONCAT('Rutas de levantamiento eliminadas: ', ROW_COUNT()) AS Resultado;

-- Opción 2: Eliminar TODAS las imágenes (evidencias + levantamientos)
-- Descomenta la siguiente línea si quieres eliminar TODAS
-- DELETE FROM Tbl_Imagen_Registro;
-- SELECT CONCAT('Todas las rutas eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;
SELECT CONCAT('Rutas pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo;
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
    'Total de Rutas en BD' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro;

-- Rehabilitar modo seguro
SET SQL_SAFE_UPDATES = 1;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== LIMPIEZA COMPLETADA ===' AS Info;
SELECT 'Rutas de imágenes eliminadas de la base de datos' AS Estado;
SELECT 'Los archivos físicos en static/uploads NO se eliminan' AS Nota;
SELECT 'Para eliminar archivos físicos, ejecuta el script Python o Batch' AS Instruccion;

-- ============================================================
-- NOTAS:
-- ============================================================
-- 1. Este script elimina los REGISTROS de imágenes en la BD
-- 2. Los archivos físicos en static/uploads permanecen
-- 3. Para eliminar archivos físicos:
--    - Windows: ejecuta scripts/limpiar_imagenes.bat
--    - PowerShell: ejecuta scripts/limpiar_imagenes.ps1
--    - Python: ejecuta python scripts/limpiar_imagenes_uploads.py
-- ============================================================
