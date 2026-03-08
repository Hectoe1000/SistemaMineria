-- ============================================================
-- SCRIPT DE RESET: Restablecer Base de Datos para Pruebas
-- ============================================================
-- Este script:
-- 1. Cambia todos los reportes a estado PENDIENTE
-- 2. Elimina todas las imágenes de tbl_imagenes_pendientes
-- 3. Elimina todas las imágenes de Tbl_ImagenesRegistro
-- 4. Limpia los campos de evidencia legacy
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- Desactivar modo seguro temporalmente
-- ============================================================
SET SQL_SAFE_UPDATES = 0;

-- ============================================================
-- PASO 1: Mostrar estado actual
-- ============================================================
SELECT '📊 ESTADO ACTUAL' AS Info;

SELECT 
    e.Estado,
    COUNT(*) as Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

SELECT 
    'Imágenes en tbl_imagenes_pendientes' as Tabla,
    COUNT(*) as Total
FROM tbl_imagenes_pendientes
UNION ALL
SELECT 
    'Imágenes en Tbl_ImagenesRegistro' as Tabla,
    COUNT(*) as Total
FROM Tbl_ImagenesRegistro;

-- ============================================================
-- PASO 2: Hacer backup de seguridad (opcional)
-- ============================================================
-- Descomentar si quieres guardar un backup antes de limpiar

-- CREATE TABLE IF NOT EXISTS backup_registro_20260306 AS SELECT * FROM Tbl_Registro;
-- CREATE TABLE IF NOT EXISTS backup_imagenes_pendientes_20260306 AS SELECT * FROM tbl_imagenes_pendientes;
-- CREATE TABLE IF NOT EXISTS backup_imagenes_registro_20260306 AS SELECT * FROM Tbl_ImagenesRegistro;

-- ============================================================
-- PASO 3: Limpiar tablas de imágenes
-- ============================================================
SELECT '🗑️ LIMPIANDO IMÁGENES...' AS Info;

-- Eliminar todas las imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;

-- Eliminar todas las imágenes registradas
DELETE FROM Tbl_ImagenesRegistro;

SELECT '✅ Imágenes eliminadas' AS Resultado;

-- ============================================================
-- PASO 4: Cambiar TODOS los reportes a PENDIENTE
-- ============================================================
SELECT '🔄 CAMBIANDO TODOS LOS REPORTES A PENDIENTE...' AS Info;

-- Obtener ID del estado PENDIENTE
SET @id_pendiente = (SELECT idEstado FROM Tbl_Estado WHERE Estado = 'PENDIENTE' LIMIT 1);

-- Actualizar TODOS los reportes a PENDIENTE (sin condición)
UPDATE Tbl_Registro
SET idEstado = @id_pendiente,
    Evidencia = NULL,
    EvidenciaLevantamiento = NULL;

SELECT CONCAT('✅ ', ROW_COUNT(), ' reportes cambiados a PENDIENTE') AS Resultado;

-- ============================================================
-- PASO 5: Verificar resultado final
-- ============================================================
SELECT '📊 ESTADO FINAL' AS Info;

SELECT 
    e.Estado,
    COUNT(*) as Cantidad
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

SELECT 
    'Imágenes en tbl_imagenes_pendientes' as Tabla,
    COUNT(*) as Total
FROM tbl_imagenes_pendientes
UNION ALL
SELECT 
    'Imágenes en Tbl_ImagenesRegistro' as Tabla,
    COUNT(*) as Total
FROM Tbl_ImagenesRegistro;

-- ============================================================
-- PASO 6: Mostrar reportes listos para prueba
-- ============================================================
SELECT '✅ REPORTES LISTOS PARA PRUEBA' AS Info;

SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    r.Descripcion
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
ORDER BY r.idRegistro DESC
LIMIT 10;

SELECT '
🎯 INSTRUCCIONES PARA PROBAR:

1. Como SUPERVISOR (usuario 2):
   - Busca un reporte en PENDIENTE
   - Haz clic en "Subsanar"
   - Sube UNA imagen
   - Verifica que el estado cambie a PROCESO

2. Como ADMINISTRADOR (usuario 1):
   - Busca el reporte en PROCESO
   - Haz clic en el botón verde "Validar"
   - Verifica que se muestre la imagen
   - Aprueba o rechaza la imagen

3. Verifica el flujo completo:
   - PENDIENTE → Supervisor sube → PROCESO
   - PROCESO → Admin aprueba → CULMINADO
   - PROCESO → Admin rechaza → PENDIENTE

' AS Instrucciones;

-- ============================================================
-- Reactivar modo seguro
-- ============================================================
SET SQL_SAFE_UPDATES = 1;
