-- ============================================================
-- ELIMINAR IMÁGENES DE LA TABLA Tbl_ImagenesRegistro
-- Elimina los registros de rutas de imágenes
-- Compatible con modo seguro de MySQL
-- ============================================================

SELECT '=== LIMPIEZA DE Tbl_ImagenesRegistro ===' AS Info;

-- ============================================================
-- PASO 1: VER ESTADO ACTUAL
-- ============================================================

SELECT 'ESTADO ANTES DE ELIMINAR' AS Info;

SELECT 
    TipoImagen,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
GROUP BY TipoImagen;

SELECT 
    'Total de Imágenes' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro;

-- Ver algunas rutas de ejemplo
SELECT 
    idImagen,
    idRegistro,
    TipoImagen,
    RutaArchivo,
    FechaSubida
FROM Tbl_ImagenesRegistro
ORDER BY idImagen DESC
LIMIT 10;

-- ============================================================
-- PASO 2: ELIMINAR IMÁGENES
-- ============================================================

SELECT '=== ELIMINANDO IMÁGENES ===' AS Info;

-- Opción 1: Eliminar SOLO levantamientos (mantiene evidencias)
DELETE FROM Tbl_ImagenesRegistro 
WHERE idImagen > 0 AND TipoImagen = 'LEVANTAMIENTO';

SELECT CONCAT('Levantamientos eliminados: ', ROW_COUNT()) AS Resultado;

-- Opción 2: Eliminar TODAS las imágenes (descomenta la siguiente línea)
-- DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0;
-- SELECT CONCAT('Total de imágenes eliminadas: ', ROW_COUNT()) AS Resultado;

-- También eliminar de tabla de pendientes
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;
SELECT CONCAT('Imágenes pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT 'ESTADO DESPUÉS DE ELIMINAR' AS Info;

SELECT 
    TipoImagen,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro
GROUP BY TipoImagen;

SELECT 
    'Total de Imágenes Restantes' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_ImagenesRegistro;

SELECT 
    'Imágenes Pendientes Restantes' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== LIMPIEZA COMPLETADA ===' AS Info;
SELECT 'Registros de imágenes eliminados de Tbl_ImagenesRegistro' AS Estado;
SELECT 'Los archivos físicos en static/uploads NO se eliminan' AS Nota;
SELECT 'Para eliminar archivos físicos, ejecuta el script Python o Batch' AS Instruccion;
