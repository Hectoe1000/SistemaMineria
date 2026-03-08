-- ============================================
-- INSERTAR DATOS DE PRUEBA PARA NOTIFICACIONES
-- ============================================

-- IMPORTANTE: Ajusta los IDs según tu base de datos

-- 1. Insertar un rechazo de prueba (para supervisores)
-- Asegúrate de que exista un registro con idRegistro válido
-- y que el supervisor tenga ese registro asignado

INSERT INTO tbl_historial_rechazos 
(idRegistro, idUsuarioRechazo, MotivoRechazo, FechaRechazo, Visto)
VALUES 
(
    1,  -- idRegistro (ajusta según tu base de datos)
    1,  -- idUsuarioRechazo (ID del administrador que rechaza)
    'Imagen borrosa, por favor tomar nueva fotografía con mejor iluminación',
    NOW(),
    0   -- Visto = 0 (no visto)
);

-- 2. Insertar una imagen pendiente de validación (para administradores)
-- Primero asegúrate de que el registro esté en estado PROCESO (idEstado = 2)

-- Actualizar un registro a estado PROCESO
UPDATE Tbl_Registro 
SET idEstado = 2 
WHERE idRegistro = 1;

-- Insertar imagen pendiente
INSERT INTO tbl_imagenes_pendientes 
(idRegistro, RutaArchivo, idUsuarioSubio, FechaSubida, Estado)
VALUES 
(
    1,  -- idRegistro
    '/static/uploads/evidencia_test.jpg',  -- Ruta de prueba
    2,  -- idUsuarioSubio (ID del supervisor que sube)
    NOW(),
    'PENDIENTE'
);

-- 3. Verificar que se insertaron correctamente
SELECT 
    'RECHAZOS INSERTADOS' as Tipo,
    COUNT(*) as Total
FROM tbl_historial_rechazos
WHERE Visto = 0;

SELECT 
    'IMAGENES PENDIENTES INSERTADAS' as Tipo,
    COUNT(*) as Total
FROM tbl_imagenes_pendientes
WHERE Estado = 'PENDIENTE';

-- 4. Ver los datos insertados
SELECT * FROM tbl_historial_rechazos ORDER BY idRechazo DESC LIMIT 5;
SELECT * FROM tbl_imagenes_pendientes ORDER BY idImagenPendiente DESC LIMIT 5;
