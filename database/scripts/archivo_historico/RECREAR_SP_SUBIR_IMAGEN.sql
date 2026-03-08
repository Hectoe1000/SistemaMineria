-- ============================================================
-- RECREAR SP: sp_subir_imagen_levantamiento
-- ============================================================
-- Este SP debe insertar en tbl_imagenes_pendientes (NO en Tbl_ImagenesRegistro)
-- ============================================================

USE sistema_reportes;

DROP PROCEDURE IF EXISTS sp_subir_imagen_levantamiento;

DELIMITER //

CREATE PROCEDURE sp_subir_imagen_levantamiento(
    IN p_id_registro INT,
    IN p_ruta_archivo VARCHAR(255),
    IN p_id_usuario_subio INT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_estado_actual VARCHAR(50);
    DECLARE v_id_estado_proceso INT;
    DECLARE v_nueva_imagen_id INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al subir imagen de levantamiento';
    END;
    
    START TRANSACTION;
    
    -- 1. Validar que el reporte existe y obtener su estado actual
    SELECT e.Estado INTO v_estado_actual
    FROM Tbl_Registro r
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE r.idRegistro = p_id_registro;
    
    -- 2. Validar que el estado sea PENDIENTE
    IF v_estado_actual IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Reporte no encontrado';
    ELSEIF v_estado_actual != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PENDIENTE. Estado actual: ', v_estado_actual);
    ELSE
        -- 3. Obtener ID del estado PROCESO
        SELECT idEstado INTO v_id_estado_proceso
        FROM Tbl_Estado
        WHERE Estado = 'PROCESO'
        LIMIT 1;
        
        -- 4. Insertar registro en tbl_imagenes_pendientes (TEMPORAL)
        INSERT INTO tbl_imagenes_pendientes (
            idRegistro,
            RutaArchivo,
            idUsuarioSubio,
            Estado,
            FechaSubida
        ) VALUES (
            p_id_registro,
            p_ruta_archivo,
            p_id_usuario_subio,
            'PENDIENTE',
            NOW()
        );
        
        SET v_nueva_imagen_id = LAST_INSERT_ID();
        
        -- 5. Cambiar estado del reporte a PROCESO
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_proceso
        WHERE idRegistro = p_id_registro;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen subida exitosamente. Estado cambiado a PROCESO';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado + ID de imagen
    SELECT 
        r.idRegistro,
        r.Codigo,
        e.Estado,
        v_nueva_imagen_id as idImagenPendiente,
        p_success as success,
        p_mensaje as mensaje
    FROM Tbl_Registro r
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE r.idRegistro = p_id_registro;
END//

DELIMITER ;

-- Verificar que se creó correctamente
SELECT '✅ SP sp_subir_imagen_levantamiento recreado' AS Resultado;

-- Probar con un reporte de prueba (ajusta el ID según tu base de datos)
-- CALL sp_subir_imagen_levantamiento(1, 'uploads/temp/test.jpg', 2, @success, @mensaje);
-- SELECT @success, @mensaje;
