-- ============================================================
-- ELIMINAR REGISTROS DE Tbl_Registro
-- Elimina todos los registros (reportes) de la tabla principal
-- Compatible con modo seguro de MySQL
-- ============================================================

SELECT '=== ELIMINANDO REGISTROS DE Tbl_Registro ===' AS Info;

-- ============================================================
-- PASO 1: VER ESTADO ACTUAL
-- ============================================================

SELECT 'ESTADO ANTES DE ELIMINAR' AS Info;

SELECT COUNT(*) AS 'Total de Registros' FROM Tbl_Registro;

SELECT 
    e.Estado,
    COUNT(*) AS Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

-- Ver algunos registros de ejemplo
SELECT 
    idRegistro,
    Codigo,
    Ubicacion,
    FechaRegistro
FROM Tbl_Registro
ORDER BY idRegistro DESC
LIMIT 10;

-- ============================================================
-- PASO 2: ELIMINAR PRIMERO LAS TABLAS RELACIONADAS
-- ============================================================

SELECT '=== ELIMINANDO DATOS RELACIONADOS ===' AS Info;

-- Eliminar imágenes asociadas
DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0;
SELECT CONCAT('Imágenes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;
SELECT CONCAT('Imágenes pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: ELIMINAR TODOS LOS REGISTROS
-- ============================================================

SELECT '=== ELIMINANDO REGISTROS ===' AS Info;

DELETE FROM Tbl_Registro WHERE idRegistro > 0;
SELECT CONCAT('Registros eliminados: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 4: RESETEAR AUTO_INCREMENT (OPCIONAL)
-- ============================================================

-- Descomenta si quieres que el próximo registro empiece en ID = 1
-- ALTER TABLE Tbl_Registro AUTO_INCREMENT = 1;
-- ALTER TABLE Tbl_ImagenesRegistro AUTO_INCREMENT = 1;
-- ALTER TABLE tbl_imagenes_pendientes AUTO_INCREMENT = 1;
-- SELECT 'Auto_increment reseteado a 1' AS Resultado;

-- ============================================================
-- PASO 5: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT 'ESTADO DESPUÉS DE ELIMINAR' AS Info;

SELECT COUNT(*) AS 'Total de Registros (debe ser 0)' FROM Tbl_Registro;
SELECT COUNT(*) AS 'Total de Imágenes (debe ser 0)' FROM Tbl_ImagenesRegistro;
SELECT COUNT(*) AS 'Total de Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== LIMPIEZA COMPLETADA ===' AS Info;
SELECT 'Todos los registros eliminados de Tbl_Registro' AS Estado;
SELECT 'Todas las imágenes relacionadas eliminadas' AS Nota1;
SELECT 'Los archivos físicos en static/uploads NO se eliminan' AS Nota2;
SELECT 'Puedes empezar a crear registros desde cero' AS Nota3;
