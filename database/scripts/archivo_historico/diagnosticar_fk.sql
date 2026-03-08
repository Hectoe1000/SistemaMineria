-- ============================================================
-- SCRIPT: Diagnosticar Foreign Keys que impiden eliminar
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- 1. Ver todas las Foreign Keys que apuntan a Tbl_Registro
-- ============================================================

SELECT 
    TABLE_NAME as 'Tabla que referencia',
    COLUMN_NAME as 'Columna',
    CONSTRAINT_NAME as 'Nombre FK',
    REFERENCED_TABLE_NAME as 'Tabla referenciada',
    REFERENCED_COLUMN_NAME as 'Columna referenciada'
FROM information_schema.KEY_COLUMN_USAGE
WHERE REFERENCED_TABLE_SCHEMA = 'sistema_reportes'
AND REFERENCED_TABLE_NAME = 'Tbl_Registro';

-- ============================================================
-- 2. Ver detalles de las FK (ON DELETE CASCADE, etc.)
-- ============================================================

SELECT 
    rc.CONSTRAINT_NAME as 'Nombre FK',
    rc.TABLE_NAME as 'Tabla',
    rc.REFERENCED_TABLE_NAME as 'Referencia',
    rc.UPDATE_RULE as 'Regla UPDATE',
    rc.DELETE_RULE as 'Regla DELETE'
FROM information_schema.REFERENTIAL_CONSTRAINTS rc
WHERE rc.CONSTRAINT_SCHEMA = 'sistema_reportes'
AND rc.REFERENCED_TABLE_NAME = 'Tbl_Registro';

-- ============================================================
-- 3. Intentar eliminar un registro específico (cambia el ID)
-- ============================================================

-- Primero ver qué registros existen
SELECT idRegistro, Codigo, Estado 
FROM Tbl_Registro 
ORDER BY idRegistro 
LIMIT 5;

-- Ver si hay imágenes pendientes para ese registro
SELECT * FROM tbl_imagenes_pendientes 
WHERE idRegistro = 15;  -- Cambia este número por el ID que quieres eliminar

-- ============================================================
-- 4. Probar eliminación con FK deshabilitadas
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

-- Intenta eliminar (cambia el ID)
-- DELETE FROM Tbl_Registro WHERE idRegistro = 15;

SET FOREIGN_KEY_CHECKS = 1;

SELECT '✅ Diagnóstico completado' AS Resultado;
SELECT 'Revisa los resultados arriba para ver qué FK están bloqueando' AS Instruccion;
