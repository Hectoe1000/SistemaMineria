-- ============================================================
-- SCRIPT: ELIMINAR UN REGISTRO ESPECÍFICO
-- Fecha: 2026-03-06
-- Propósito: Eliminar un registro y todas sus imágenes relacionadas
-- ============================================================

-- INSTRUCCIONES:
-- 1. Reemplaza el número 999 con el idRegistro que quieres eliminar
-- 2. Ejecuta todo el script

-- ============================================================
-- CONFIGURACIÓN: Cambia este número por el ID que quieres eliminar
-- ============================================================

SET @id_a_eliminar = 999;  -- ⚠️ CAMBIAR ESTE NÚMERO

-- ============================================================
-- PASO 1: VERIFICAR QUE EL REGISTRO EXISTE
-- ============================================================

SELECT '=== VERIFICANDO REGISTRO ===' AS Info;

SELECT 
    idRegistro,
    Codigo,
    Ubicacion,
    Estado,
    FechaRegistro
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
WHERE idRegistro = @id_a_eliminar;

-- Si no aparece nada arriba, el registro no existe

-- ============================================================
-- PASO 2: MOSTRAR IMÁGENES RELACIONADAS
-- ============================================================

SELECT '=== IMÁGENES DE ESTE REGISTRO ===' AS Info;

SELECT 
    'Imágenes de Evidencia' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE idRegistro = @id_a_eliminar AND TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE idRegistro = @id_a_eliminar AND TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes
WHERE idRegistro = @id_a_eliminar;

SELECT 
    'Notificaciones de Rechazo' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_notificaciones_rechazo
WHERE idRegistro = @id_a_eliminar;

-- ============================================================
-- PASO 3: ELIMINAR IMÁGENES Y NOTIFICACIONES
-- ============================================================

SELECT '=== ELIMINANDO DATOS RELACIONADOS ===' AS Info;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo 
WHERE idRegistro = @id_a_eliminar;

SELECT CONCAT('Notificaciones eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes pendientes
DELETE FROM tbl_imagenes_pendientes 
WHERE idRegistro = @id_a_eliminar;

SELECT CONCAT('Imágenes pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes de registro (evidencias y levantamientos)
DELETE FROM Tbl_Imagen_Registro 
WHERE idRegistro = @id_a_eliminar;

SELECT CONCAT('Imágenes de registro eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 4: ELIMINAR EL REGISTRO
-- ============================================================

SELECT '=== ELIMINANDO REGISTRO ===' AS Info;

DELETE FROM Tbl_Registro 
WHERE idRegistro = @id_a_eliminar;

SELECT CONCAT('Registro eliminado: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 5: VERIFICAR ELIMINACIÓN
-- ============================================================

SELECT '=== VERIFICACIÓN FINAL ===' AS Info;

SELECT 
    CASE 
        WHEN COUNT(*) = 0 THEN 'Registro eliminado exitosamente'
        ELSE 'ERROR: El registro aún existe'
    END AS Estado
FROM Tbl_Registro
WHERE idRegistro = @id_a_eliminar;

-- ============================================================
-- RESUMEN
-- ============================================================

SELECT '=== ELIMINACIÓN COMPLETADA ===' AS Info;
SELECT CONCAT('Registro ID ', @id_a_eliminar, ' eliminado') AS Resumen;
SELECT 'Todas las imágenes relacionadas eliminadas' AS Nota;
SELECT 'Los archivos físicos en static/uploads NO se eliminan automáticamente' AS Advertencia;

-- ============================================================
-- NOTAS:
-- ============================================================
-- 1. Este script elimina el registro y TODAS sus imágenes
-- 2. Los archivos físicos en static/uploads permanecen
-- 3. Para eliminar archivos físicos, hazlo manualmente
-- 4. El auto_increment NO se resetea (los IDs no se reutilizan)
-- ============================================================
