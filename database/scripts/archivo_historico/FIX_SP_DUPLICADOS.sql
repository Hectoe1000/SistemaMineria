-- ============================================================
-- FIX: Eliminar duplicados en sp_obtener_registros
-- ============================================================
-- Problema: Cuando un reporte tiene múltiples imágenes pendientes,
-- el LEFT JOIN genera una fila por cada imagen.
-- Solución: Usar subconsulta para verificar si tiene imágenes pendientes
-- ============================================================

USE sistema_reportes;

DROP PROCEDURE IF EXISTS sp_obtener_registros;

DELIMITER //

CREATE PROCEDURE sp_obtener_registros(
    IN p_estado_filtro VARCHAR(50),
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    -- Resultado 1: Total de registros (para paginación)
    IF p_estado_filtro IS NULL OR p_estado_filtro = '' THEN
        SELECT COUNT(*) as total FROM Tbl_Registro;
    ELSE
        SELECT COUNT(*) as total 
        FROM Tbl_Registro r
        INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        WHERE e.Estado = p_estado_filtro;
    END IF;
    
    -- Resultado 2: Registros con todos los datos relacionados
    IF p_estado_filtro IS NULL OR p_estado_filtro = '' THEN
        SELECT 
            r.idRegistro,
            r.Codigo,
            r.FechaInicio,
            r.FechaEjecucion,
            r.Descripcion,
            r.Accion,
            r.PersonalResponsable,
            r.Evidencia,
            r.EvidenciaLevantamiento,
            -- Datos relacionados
            ar.AreaReportante,
            u.Zona,
            u.Sector,
            u.Detalle,
            CONCAT_WS(' - ', 
                IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
                u.Sector,
                u.Detalle
            ) as Ubicacion,
            ri.Riesgo,
            dt.DescripcionTipo,
            e.Estado,
            aresp.AreaResponsable,
            -- CORREGIDO: Usar subconsulta para evitar duplicados
            IF(EXISTS(
                SELECT 1 
                FROM tbl_imagenes_pendientes ip 
                WHERE ip.idRegistro = r.idRegistro 
                AND ip.Estado = 'PENDIENTE'
            ), 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    ELSE
        SELECT 
            r.idRegistro,
            r.Codigo,
            r.FechaInicio,
            r.FechaEjecucion,
            r.Descripcion,
            r.Accion,
            r.PersonalResponsable,
            r.Evidencia,
            r.EvidenciaLevantamiento,
            -- Datos relacionados
            ar.AreaReportante,
            u.Zona,
            u.Sector,
            u.Detalle,
            CONCAT_WS(' - ', 
                IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
                u.Sector,
                u.Detalle
            ) as Ubicacion,
            ri.Riesgo,
            dt.DescripcionTipo,
            e.Estado,
            aresp.AreaResponsable,
            -- CORREGIDO: Usar subconsulta para evitar duplicados
            IF(EXISTS(
                SELECT 1 
                FROM tbl_imagenes_pendientes ip 
                WHERE ip.idRegistro = r.idRegistro 
                AND ip.Estado = 'PENDIENTE'
            ), 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        WHERE e.Estado = p_estado_filtro
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    END IF;
END //

DELIMITER ;

-- ============================================================
-- VERIFICACIÓN
-- ============================================================

-- Ver reportes con imágenes pendientes
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    COUNT(ip.idImagenPendiente) as CantidadImagenesPendientes
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
GROUP BY r.idRegistro, r.Codigo, e.Estado
HAVING CantidadImagenesPendientes > 0;

-- Probar el SP corregido
CALL sp_obtener_registros(NULL, 100, 0);
