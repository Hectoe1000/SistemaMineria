-- ============================================
-- VERIFICAR DATOS PARA NOTIFICACIONES
-- ============================================

-- 1. Verificar rechazos pendientes (para supervisores)
SELECT 
    'RECHAZOS PENDIENTES' as Tipo,
    hr.idRechazo,
    hr.idRegistro,
    hr.MotivoRechazo,
    hr.FechaRechazo,
    hr.Visto,
    r.Codigo,
    r.idUsuarioRegistro,
    u.Dni as SupervisorDni
FROM tbl_historial_rechazos hr
INNER JOIN Tbl_Registro r ON hr.idRegistro = r.idRegistro
INNER JOIN tbl_usuario u ON r.idUsuarioRegistro = u.idUsuario
WHERE hr.Visto = 0
ORDER BY hr.FechaRechazo DESC;

-- 2. Verificar imágenes pendientes de validación (para administradores)
SELECT 
    'IMAGENES PENDIENTES' as Tipo,
    ip.idImagenPendiente,
    ip.idRegistro,
    ip.Estado,
    ip.FechaSubida,
    r.Codigo,
    r.Ubicacion,
    r.idEstado
FROM tbl_imagenes_pendientes ip
INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
WHERE ip.Estado = 'PENDIENTE'
ORDER BY ip.FechaSubida DESC;

-- 3. Verificar todos los registros y sus estados
SELECT 
    'TODOS LOS REGISTROS' as Tipo,
    r.idRegistro,
    r.Codigo,
    r.Ubicacion,
    e.Nombre as Estado,
    r.idUsuarioRegistro,
    u.Dni as SupervisorDni
FROM Tbl_Registro r
INNER JOIN Cat_Estado e ON r.idEstado = e.idEstado
INNER JOIN tbl_usuario u ON r.idUsuarioRegistro = u.idUsuario
ORDER BY r.idRegistro DESC;

-- 4. Contar notificaciones por tipo
SELECT 
    'RESUMEN' as Tipo,
    (SELECT COUNT(*) FROM tbl_historial_rechazos WHERE Visto = 0) as RechazosNoVistos,
    (SELECT COUNT(*) FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE') as ImagenesPendientes,
    (SELECT COUNT(*) FROM Tbl_Registro WHERE idEstado = 2) as RegistrosEnProceso;
