-- ============================================================
-- SCRIPT: RESET DE IMÁGENES Y ESTADOS DE REPORTES
-- Fecha: 2026-03-06
-- Propósito: Limpiar todas las imágenes y resetear reportes a PENDIENTE
-- ============================================================

-- Mostrar información antes del reset
SELECT '=== ESTADO ACTUAL ===' AS Info;

SELECT 
    'Reportes por Estado' AS Tipo,
    e.Estado,
    COUNT(*) AS Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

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
    'Notificaciones de Rechazo' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_notificaciones_rechazo;

-- ============================================================
-- PASO 1: ELIMINAR TODAS LAS IMÁGENES
-- ============================================================

SELECT '=== ELIMINANDO IMÁGENES ===' AS Info;

-- Eliminar imágenes de levantamiento de la tabla principal
DELETE FROM Tbl_Imagen_Registro 
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 'Imágenes de levantamiento eliminadas de Tbl_Imagen_Registro' AS Resultado;

-- Eliminar todas las imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;

SELECT 'Todas las imágenes pendientes eliminadas' AS Resultado;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo;

SELECT 'Notificaciones de rechazo eliminadas' AS Resultado;

-- ============================================================
-- PASO 2: RESETEAR ESTADOS DE REPORTES A PENDIENTE
-- ============================================================

SELECT '=== RESETEANDO ESTADOS ===' AS Info;

-- Cambiar todos los reportes a estado PENDIENTE (idEstado = 1)
UPDATE Tbl_Registro 
SET idEstado = 1
WHERE idEstado != 1;

SELECT 
    CONCAT('Reportes actualizados a PENDIENTE: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: VERIFICAR RESULTADOS
-- ============================================================

SELECT '=== ESTADO DESPUÉS DEL RESET ===' AS Info;

SELECT 
    'Reportes por Estado' AS Tipo,
    e.Estado,
    COUNT(*) AS Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

SELECT 
    'Imágenes de Evidencia (deben quedar)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'EVIDENCIA';

SELECT 
    'Imágenes de Levantamiento (deben ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Imagen_Registro
WHERE TipoImagen = 'LEVANTAMIENTO';

SELECT 
    'Imágenes Pendientes (deben ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_imagenes_pendientes;

SELECT 
    'Notificaciones de Rechazo (deben ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_notificaciones_rechazo;

-- ============================================================
-- RESUMEN FINAL
-- ============================================================

SELECT '=== RESUMEN FINAL ===' AS Info;
SELECT 'Script ejecutado exitosamente' AS Estado;
SELECT 'Todas las imágenes de levantamiento eliminadas' AS Paso1;
SELECT 'Todas las imágenes pendientes eliminadas' AS Paso2;
SELECT 'Todas las notificaciones de rechazo eliminadas' AS Paso3;
SELECT 'Todos los reportes cambiados a PENDIENTE (idEstado = 1)' AS Paso4;
SELECT 'Las imágenes de EVIDENCIA se mantienen intactas' AS Nota;

-- ============================================================
-- NOTAS IMPORTANTES:
-- ============================================================
-- 1. Este script NO elimina las imágenes de EVIDENCIA
-- 2. Solo elimina imágenes de LEVANTAMIENTO y pendientes
-- 3. Todos los reportes quedan en estado PENDIENTE
-- 4. Las notificaciones de rechazo se eliminan
-- 5. Los archivos físicos en static/uploads NO se eliminan
--    (debes eliminarlos manualmente si lo deseas)
-- ============================================================
