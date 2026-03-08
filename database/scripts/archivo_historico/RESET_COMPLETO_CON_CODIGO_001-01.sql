-- ============================================================
-- RESET COMPLETO - El próximo registro será 001-01
-- ============================================================

SELECT '=== RESET COMPLETO PARA EMPEZAR EN 001-01 ===' AS Info;

-- Ver estado actual
SELECT COUNT(*) AS 'Total Registros' FROM Tbl_Registro;

-- Eliminar primero las imágenes (por foreign key)
DELETE FROM Tbl_ImagenesRegistro WHERE idImagen > 0;
DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente > 0;

-- Eliminar todos los registros
DELETE FROM Tbl_Registro WHERE idRegistro > 0;

-- IMPORTANTE: Resetear auto_increment a 1
ALTER TABLE Tbl_Registro AUTO_INCREMENT = 1;
ALTER TABLE Tbl_ImagenesRegistro AUTO_INCREMENT = 1;
ALTER TABLE tbl_imagenes_pendientes AUTO_INCREMENT = 1;

-- Verificar
SELECT 'RESET COMPLETADO' AS Estado;
SELECT COUNT(*) AS 'Registros (debe ser 0)' FROM Tbl_Registro;
SELECT 'El próximo registro tendrá código: 001-01' AS ProximoCodigo;
SELECT 'El próximo idRegistro será: 1' AS ProximoID;
