-- ============================================================
-- ELIMINAR UN REGISTRO - VERSIÓN SIMPLE
-- ============================================================
-- Reemplaza 999 con el ID del registro que quieres eliminar
-- ============================================================

-- Opción 1: Eliminar registro específico (ejemplo: ID = 5)
SET @id = 5;  -- ⚠️ CAMBIAR ESTE NÚMERO

DELETE FROM tbl_notificaciones_rechazo WHERE idRegistro = @id;
DELETE FROM tbl_imagenes_pendientes WHERE idRegistro = @id;
DELETE FROM Tbl_Imagen_Registro WHERE idRegistro = @id;
DELETE FROM Tbl_Registro WHERE idRegistro = @id;

SELECT CONCAT('Registro ID ', @id, ' eliminado') AS Resultado;

-- ============================================================
-- Opción 2: Eliminar directamente sin variable
-- ============================================================
-- Descomenta las líneas siguientes y cambia el número 5 por el ID que quieres

-- DELETE FROM tbl_notificaciones_rechazo WHERE idRegistro = 5;
-- DELETE FROM tbl_imagenes_pendientes WHERE idRegistro = 5;
-- DELETE FROM Tbl_Imagen_Registro WHERE idRegistro = 5;
-- DELETE FROM Tbl_Registro WHERE idRegistro = 5;

-- ============================================================
-- Opción 3: Eliminar por código de reporte
-- ============================================================
-- Si conoces el código del reporte (ejemplo: 'DA-2024-001')

-- DELETE FROM tbl_notificaciones_rechazo WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = 'DA-2024-001');
-- DELETE FROM tbl_imagenes_pendientes WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = 'DA-2024-001');
-- DELETE FROM Tbl_Imagen_Registro WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = 'DA-2024-001');
-- DELETE FROM Tbl_Registro WHERE Codigo = 'DA-2024-001';

-- ============================================================
-- Opción 4: Eliminar múltiples registros por IDs
-- ============================================================
-- Para eliminar varios registros a la vez (ejemplo: IDs 5, 6, 7)

-- DELETE FROM tbl_notificaciones_rechazo WHERE idRegistro IN (5, 6, 7);
-- DELETE FROM tbl_imagenes_pendientes WHERE idRegistro IN (5, 6, 7);
-- DELETE FROM Tbl_Imagen_Registro WHERE idRegistro IN (5, 6, 7);
-- DELETE FROM Tbl_Registro WHERE idRegistro IN (5, 6, 7);

-- ============================================================
-- Opción 5: Eliminar registros por fecha
-- ============================================================
-- Eliminar todos los registros de una fecha específica

-- DELETE FROM tbl_notificaciones_rechazo WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE DATE(FechaRegistro) = '2024-03-06');
-- DELETE FROM tbl_imagenes_pendientes WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE DATE(FechaRegistro) = '2024-03-06');
-- DELETE FROM Tbl_Imagen_Registro WHERE idRegistro IN (SELECT idRegistro FROM Tbl_Registro WHERE DATE(FechaRegistro) = '2024-03-06');
-- DELETE FROM Tbl_Registro WHERE DATE(FechaRegistro) = '2024-03-06';
