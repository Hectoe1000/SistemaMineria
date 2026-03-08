-- ============================================================
-- SCRIPT: REESTRUCTURAR Y LIMPIAR REGISTROS
-- Fecha: 2026-03-06
-- Propósito: Mantener registros, eliminar imágenes, resetear estados
-- ============================================================

SELECT '=== INICIANDO REESTRUCTURACIÓN ===' AS Info;

-- Deshabilitar modo seguro temporalmente
SET SQL_SAFE_UPDATES = 0;

-- ============================================================
-- PASO 1: MOSTRAR ESTADO ACTUAL
-- ============================================================

SELECT '=== ESTADO ANTES DE LA LIMPIEZA ===' AS Info;

SELECT 
    'Total de Registros' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Registro;

SELECT 
    'Registros por Estado' AS Info,
    e.Estado,
    COUNT(*) AS Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado
ORDER BY e.idEstado;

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
-- PASO 2: ELIMINAR TODAS LAS IMÁGENES
-- ============================================================

SELECT '=== ELIMINANDO IMÁGENES ===' AS Info;

-- Eliminar imágenes de levantamiento
DELETE FROM Tbl_Imagen_Registro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT CONCAT('Imágenes de levantamiento eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar imágenes de evidencia (opcional - descomenta si quieres eliminar también las evidencias)
-- DELETE FROM Tbl_Imagen_Registro WHERE TipoImagen = 'EVIDENCIA';
-- SELECT CONCAT('Imágenes de evidencia eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar todas las imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;
SELECT CONCAT('Imágenes pendientes eliminadas: ', ROW_COUNT()) AS Resultado;

-- Eliminar notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo;
SELECT CONCAT('Notificaciones de rechazo eliminadas: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 3: RESETEAR TODOS LOS ESTADOS A PENDIENTE
-- ============================================================

SELECT '=== RESETEANDO ESTADOS ===' AS Info;

UPDATE Tbl_Registro SET idEstado = 1;
SELECT CONCAT('Registros actualizados a PENDIENTE: ', ROW_COUNT()) AS Resultado;

-- ============================================================
-- PASO 4: ORDENAR Y REESTRUCTURAR DATOS (OPCIONAL)
-- ============================================================

SELECT '=== ORDENANDO DATOS ===' AS Info;

-- Actualizar correlativo si es necesario (opcional)
-- SET @contador = 0;
-- UPDATE Tbl_Registro 
-- SET Correlativo = (@contador := @contador + 1)
-- ORDER BY idRegistro;

-- Limpiar campos de texto (eliminar espacios extras)
UPDATE Tbl_Registro 
SET 
    Ubicacion = TRIM(Ubicacion),
    Descripcion = TRIM(Descripcion),
    Observaciones = TRIM(Observaciones);

SELECT 'Campos de texto limpiados (espacios extras eliminados)' AS Resultado;

-- ============================================================
-- PASO 5: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT '=== ESTADO DESPUÉS DE LA REESTRUCTURACIÓN ===' AS Info;

SELECT 
    'Total de Registros (sin cambios)' AS Tipo,
    COUNT(*) AS Cantidad
FROM Tbl_Registro;

SELECT 
    'Registros por Estado' AS Info,
    e.Estado,
    COUNT(*) AS Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado
ORDER BY e.idEstado;

SELECT 
    'Imágenes de Evidencia (mantenidas)' AS Tipo,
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
    'Notificaciones de Rechazo (debe ser 0)' AS Tipo,
    COUNT(*) AS Cantidad
FROM tbl_notificaciones_rechazo;

-- ============================================================
-- PASO 6: LISTAR REGISTROS ORDENADOS
-- ============================================================

SELECT '=== REGISTROS REESTRUCTURADOS ===' AS Info;

SELECT 
    r.idRegistro,
    r.Codigo,
    r.Ubicacion,
    e.Estado AS EstadoActual,
    r.FechaRegistro,
    r.idUsuarioRegistro,
    (SELECT COUNT(*) FROM Tbl_Imagen_Registro WHERE idRegistro = r.idRegistro) AS TotalImagenes
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
ORDER BY r.idRegistro ASC;

-- ============================================================
-- RESUMEN FINAL
-- ============================================================

SELECT '=== REESTRUCTURACIÓN COMPLETADA ===' AS Info;
SELECT 'Registros mantenidos intactos' AS Paso1;
SELECT 'Todas las imágenes de levantamiento eliminadas' AS Paso2;
SELECT 'Todas las imágenes pendientes eliminadas' AS Paso3;
SELECT 'Todas las notificaciones eliminadas' AS Paso4;
SELECT 'Todos los estados cambiados a PENDIENTE' AS Paso5;
SELECT 'Campos de texto limpiados' AS Paso6;
SELECT 'Imágenes de EVIDENCIA mantenidas' AS Nota;

-- ============================================================
-- NOTAS IMPORTANTES:
-- ============================================================
-- 1. Los REGISTROS se mantienen (no se eliminan)
-- 2. Solo se eliminan las IMÁGENES y NOTIFICACIONES
-- 3. Todos los estados se resetean a PENDIENTE (idEstado = 1)
-- 4. Las imágenes de EVIDENCIA se mantienen (descomenta línea 60 para eliminarlas)
-- 5. Los archivos físicos en static/uploads NO se eliminan
-- 6. Los IDs de los registros NO cambian
-- 7. El auto_increment NO se resetea
-- ============================================================
