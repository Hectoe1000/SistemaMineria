# Diseño Técnico: Control de Acceso por Roles y Flujo de Validación

**Feature:** control-acceso-roles  
**Fecha:** 2026-03-05  
**Estado:** Draft  
**Workflow:** Requirements-First

---

## 1. Overview

Este documento describe el diseño técnico completo para implementar un sistema de control de acceso basado en roles (ADMINISTRADOR y SUPERVISOR) con un flujo de validación de imágenes de levantamiento. El sistema está optimizado para operar en zonas con baja conectividad, utilizando Stored Procedures para minimizar el número de requests al servidor.

### 1.1 Objetivos del Diseño

- Implementar control de acceso granular basado en roles
- Crear flujo automático de estados (PENDIENTE → PROCESO → CULMINADO)
- Optimizar operaciones para baja conectividad (1 operación = 1 SP = 1 request)
- Mantener compatibilidad con el sistema existente
- Garantizar seguridad en validación de imágenes

### 1.2 Principios de Diseño

1. **Atomicidad**: Cada operación se completa en un solo Stored Procedure
2. **Datos Completos**: Cada response incluye toda la información necesaria
3. **Validación en Backend**: Toda lógica crítica en SQL/Python, no en JavaScript
4. **Separación de Responsabilidades**: Frontend renderiza, Backend valida y procesa

---

## 2. Architecture

### 2.1 Arquitectura General

```
┌─────────────────────────────────────────────────────────────┐
│                        FRONTEND                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  Dashboard   │  │   Tabla de   │  │   Modales    │      │
│  │  (Admin)     │  │   Reportes   │  │  Validación  │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                  │              │
└─────────┼─────────────────┼──────────────────┼──────────────┘
          │                 │                  │
          │    AJAX/Fetch   │                  │
          ▼                 ▼                  ▼
┌─────────────────────────────────────────────────────────────┐
│                    BACKEND (Flask)                           │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Decoradores de Roles (@role_required)              │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Rutas de   │  │   Modelos    │  │   Utils      │      │
│  │  Validación  │  │   Python     │  │  (Files)     │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                  │              │
└─────────┼─────────────────┼──────────────────┼──────────────┘
          │                 │                  │
          │   Stored        │                  │
          │   Procedures    │                  │
          ▼                 ▼                  ▼
┌─────────────────────────────────────────────────────────────┐
│                    DATABASE (MySQL)                          │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  Stored Procedures (Lógica de Negocio)              │   │
│  └──────────────────────────────────────────────────────┘   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Tbl_Registro │  │tbl_imagenes_ │  │ tbl_usuario  │      │
│  │              │  │  pendientes  │  │  + roles     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```


### 2.2 Flujo de Datos por Operación

#### 2.2.1 Flujo: Supervisor Sube Imagen

```
Usuario (Supervisor)
    │
    │ 1. Click "Subir Levantamiento"
    ▼
Frontend (Modal)
    │
    │ 2. Selecciona imagen + Preview
    │ 3. POST /reporte/<id>/subir-levantamiento
    ▼
Backend (Flask)
    │
    │ 4. Validar rol (SUPERVISOR)
    │ 5. Guardar archivo físico
    │ 6. CALL sp_subir_imagen_levantamiento(id, ruta, user_id)
    ▼
Database (MySQL SP)
    │
    │ 7. BEGIN TRANSACTION
    │ 8. Validar estado = PENDIENTE
    │ 9. INSERT tbl_imagenes_pendientes
    │ 10. UPDATE Tbl_Registro SET Estado = PROCESO
    │ 11. COMMIT
    │ 12. SELECT datos completos
    ▼
Backend (Flask)
    │
    │ 13. Retornar JSON con datos completos
    ▼
Frontend (Modal)
    │
    │ 14. Actualizar UI
    │ 15. Cerrar modal
    │ 16. Refrescar tabla
```

#### 2.2.2 Flujo: Administrador Aprueba Imagen

```
Usuario (Admin)
    │
    │ 1. Click "Validar"
    ▼
Frontend (Modal)
    │
    │ 2. Mostrar imagen + datos
    │ 3. Click "APROBAR"
    │ 4. POST /reporte/<id>/aprobar-levantamiento
    ▼
Backend (Flask)
    │
    │ 5. Validar rol (ADMINISTRADOR)
    │ 6. CALL sp_aprobar_imagen_levantamiento(id_imagen, user_id)
    ▼
Database (MySQL SP)
    │
    │ 7. BEGIN TRANSACTION
    │ 8. Validar estado = PROCESO
    │ 9. UPDATE Tbl_Registro SET EvidenciaLevantamiento, Estado = CULMINADO
    │ 10. UPDATE tbl_imagenes_pendientes SET Estado = APROBADA
    │ 11. COMMIT
    │ 12. SELECT datos completos
    ▼
Backend (Flask)
    │
    │ 13. Mover archivo de temp/ a uploads/
    │ 14. Retornar JSON con datos completos
    ▼
Frontend (Modal)
    │
    │ 15. Actualizar UI
    │ 16. Cerrar modal
    │ 17. Refrescar tabla
```

#### 2.2.3 Flujo: Administrador Rechaza Imagen

```
Usuario (Admin)
    │
    │ 1. Click "RECHAZAR"
    ▼
Frontend (Modal)
    │
    │ 2. Confirmar + motivo (opcional)
    │ 3. POST /reporte/<id>/rechazar-levantamiento
    ▼
Backend (Flask)
    │
    │ 4. Validar rol (ADMINISTRADOR)
    │ 5. CALL sp_rechazar_imagen_levantamiento(id_imagen, user_id, motivo)
    ▼
Database (MySQL SP)
    │
    │ 6. BEGIN TRANSACTION
    │ 7. Validar estado = PROCESO
    │ 8. UPDATE Tbl_Registro SET Estado = PENDIENTE
    │ 9. UPDATE tbl_imagenes_pendientes SET Estado = RECHAZADA
    │ 10. COMMIT
    │ 11. SELECT ruta archivo + datos completos
    ▼
Backend (Flask)
    │
    │ 12. Eliminar archivo físico
    │ 13. Retornar JSON con datos completos
    ▼
Frontend (Modal)
    │
    │ 14. Actualizar UI
    │ 15. Cerrar modal
    │ 16. Refrescar tabla
```

### 2.3 Optimización para Baja Conectividad

| Operación | Requests Sin Optimizar | Requests Optimizados | Reducción |
|-----------|------------------------|----------------------|-----------|
| Subir imagen | 4 (validar + insert + update + select) | 1 (SP) | 75% |
| Aprobar imagen | 5 (validar + update x2 + move + select) | 1 (SP) | 80% |
| Rechazar imagen | 4 (validar + update x2 + select) | 1 (SP) | 75% |
| Cargar tabla | 7 (registros + 6 catálogos) | 2 (SP + cache) | 71% |
| Ver detalle | 3 (registro + permisos + imágenes) | 1 (SP) | 67% |

**Total de reducción promedio: 73.6%**

---

## 3. Components and Interfaces

### 3.1 Database Layer

#### 3.1.1 Nueva Tabla: tbl_imagenes_pendientes

```sql
CREATE TABLE tbl_imagenes_pendientes (
    idImagenPendiente INT AUTO_INCREMENT PRIMARY KEY,
    idRegistro INT NOT NULL,
    RutaArchivo VARCHAR(255) NOT NULL,
    FechaSubida DATETIME DEFAULT CURRENT_TIMESTAMP,
    idUsuarioSubio INT NOT NULL,
    Estado ENUM('PENDIENTE', 'APROBADA', 'RECHAZADA') DEFAULT 'PENDIENTE',
    FechaValidacion DATETIME NULL,
    idUsuarioValido INT NULL,
    MotivoRechazo TEXT NULL,
    
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    FOREIGN KEY (idUsuarioSubio) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idUsuarioValido) REFERENCES tbl_usuario(idUsuario),
    
    INDEX idx_estado (Estado),
    INDEX idx_registro (idRegistro),
    INDEX idx_fecha_subida (FechaSubida)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Campos:**
- `idImagenPendiente`: ID único de la imagen pendiente
- `idRegistro`: FK al reporte asociado
- `RutaArchivo`: Ruta del archivo en el servidor
- `FechaSubida`: Timestamp automático de subida
- `idUsuarioSubio`: FK al supervisor que subió la imagen
- `Estado`: Estado de validación (PENDIENTE/APROBADA/RECHAZADA)
- `FechaValidacion`: Timestamp de cuando se validó
- `idUsuarioValido`: FK al admin que validó
- `MotivoRechazo`: Texto opcional con razón del rechazo

**Índices:**
- `idx_estado`: Para filtrar por estado rápidamente
- `idx_registro`: Para buscar imágenes de un reporte
- `idx_fecha_subida`: Para ordenar por fecha


#### 3.1.2 Stored Procedure: sp_subir_imagen_levantamiento

**Propósito:** Subir imagen de levantamiento y cambiar estado a PROCESO en una sola transacción.

```sql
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
        
        -- 4. Insertar registro en tbl_imagenes_pendientes
        INSERT INTO tbl_imagenes_pendientes (
            idRegistro,
            RutaArchivo,
            idUsuarioSubio,
            Estado
        ) VALUES (
            p_id_registro,
            p_ruta_archivo,
            p_id_usuario_subio,
            'PENDIENTE'
        );
        
        -- 5. Cambiar estado del reporte a PROCESO
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_proceso
        WHERE idRegistro = p_id_registro;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen subida exitosamente. Estado cambiado a PROCESO';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de la imagen pendiente
        ip.idImagenPendiente,
        ip.RutaArchivo as ImagenPendienteRuta,
        ip.FechaSubida as ImagenPendienteFecha,
        us.Dni as UsuarioSubioDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
    LEFT JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    WHERE r.idRegistro = p_id_registro;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_registro`: ID del reporte
- `p_ruta_archivo`: Ruta donde se guardó la imagen
- `p_id_usuario_subio`: ID del supervisor que sube

**Parámetros de Salida:**
- `p_success`: TRUE si exitoso, FALSE si error
- `p_mensaje`: Mensaje descriptivo del resultado

**Operaciones Atómicas:**
1. Validar que reporte existe
2. Validar que estado = PENDIENTE
3. Insertar en tbl_imagenes_pendientes
4. Cambiar estado a PROCESO
5. Retornar datos completos

**Manejo de Errores:**
- Si reporte no existe → ROLLBACK + mensaje
- Si estado != PENDIENTE → ROLLBACK + mensaje
- Si error SQL → ROLLBACK + mensaje genérico


#### 3.1.3 Stored Procedure: sp_aprobar_imagen_levantamiento

**Propósito:** Aprobar imagen, moverla a definitiva y cambiar estado a CULMINADO.

```sql
DELIMITER //

CREATE PROCEDURE sp_aprobar_imagen_levantamiento(
    IN p_id_imagen_pendiente INT,
    IN p_id_usuario_valido INT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_id_registro INT;
    DECLARE v_ruta_archivo VARCHAR(255);
    DECLARE v_estado_imagen VARCHAR(50);
    DECLARE v_estado_reporte VARCHAR(50);
    DECLARE v_id_estado_culminado INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al aprobar imagen de levantamiento';
    END;
    
    START TRANSACTION;
    
    -- 1. Obtener datos de la imagen pendiente
    SELECT 
        ip.idRegistro,
        ip.RutaArchivo,
        ip.Estado,
        e.Estado as EstadoReporte
    INTO 
        v_id_registro,
        v_ruta_archivo,
        v_estado_imagen,
        v_estado_reporte
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE ip.idImagenPendiente = p_id_imagen_pendiente;
    
    -- 2. Validar que la imagen existe y está en estado PENDIENTE
    IF v_id_registro IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Imagen pendiente no encontrada';
    ELSEIF v_estado_imagen != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('La imagen ya fue validada. Estado: ', v_estado_imagen);
    ELSEIF v_estado_reporte != 'PROCESO' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PROCESO. Estado actual: ', v_estado_reporte);
    ELSE
        -- 3. Obtener ID del estado CULMINADO
        SELECT idEstado INTO v_id_estado_culminado
        FROM Tbl_Estado
        WHERE Estado = 'CULMINADO'
        LIMIT 1;
        
        -- 4. Actualizar campo EvidenciaLevantamiento del reporte
        UPDATE Tbl_Registro
        SET 
            EvidenciaLevantamiento = v_ruta_archivo,
            idEstado = v_id_estado_culminado
        WHERE idRegistro = v_id_registro;
        
        -- 5. Marcar imagen como APROBADA
        UPDATE tbl_imagenes_pendientes
        SET 
            Estado = 'APROBADA',
            FechaValidacion = NOW(),
            idUsuarioValido = p_id_usuario_valido
        WHERE idImagenPendiente = p_id_imagen_pendiente;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen aprobada exitosamente. Estado cambiado a CULMINADO';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de validación
        ip.FechaValidacion,
        uv.Dni as UsuarioValidoDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON ip.idImagenPendiente = p_id_imagen_pendiente
    LEFT JOIN tbl_usuario uv ON ip.idUsuarioValido = uv.idUsuario
    WHERE r.idRegistro = v_id_registro;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_imagen_pendiente`: ID de la imagen a aprobar
- `p_id_usuario_valido`: ID del admin que aprueba

**Parámetros de Salida:**
- `p_success`: TRUE si exitoso, FALSE si error
- `p_mensaje`: Mensaje descriptivo del resultado

**Operaciones Atómicas:**
1. Obtener datos de imagen y reporte
2. Validar estado imagen = PENDIENTE
3. Validar estado reporte = PROCESO
4. Actualizar EvidenciaLevantamiento del reporte
5. Cambiar estado reporte a CULMINADO
6. Marcar imagen como APROBADA
7. Registrar fecha y usuario de validación
8. Retornar datos completos


#### 3.1.4 Stored Procedure: sp_rechazar_imagen_levantamiento

**Propósito:** Rechazar imagen, eliminarla y volver estado a PENDIENTE.

```sql
DELIMITER //

CREATE PROCEDURE sp_rechazar_imagen_levantamiento(
    IN p_id_imagen_pendiente INT,
    IN p_id_usuario_valido INT,
    IN p_motivo_rechazo TEXT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255),
    OUT p_ruta_archivo VARCHAR(255)
)
BEGIN
    DECLARE v_id_registro INT;
    DECLARE v_estado_imagen VARCHAR(50);
    DECLARE v_estado_reporte VARCHAR(50);
    DECLARE v_id_estado_pendiente INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al rechazar imagen de levantamiento';
        SET p_ruta_archivo = NULL;
    END;
    
    START TRANSACTION;
    
    -- 1. Obtener datos de la imagen pendiente
    SELECT 
        ip.idRegistro,
        ip.RutaArchivo,
        ip.Estado,
        e.Estado as EstadoReporte
    INTO 
        v_id_registro,
        p_ruta_archivo,
        v_estado_imagen,
        v_estado_reporte
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE ip.idImagenPendiente = p_id_imagen_pendiente;
    
    -- 2. Validar que la imagen existe y está en estado PENDIENTE
    IF v_id_registro IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Imagen pendiente no encontrada';
        SET p_ruta_archivo = NULL;
    ELSEIF v_estado_imagen != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('La imagen ya fue validada. Estado: ', v_estado_imagen);
        SET p_ruta_archivo = NULL;
    ELSEIF v_estado_reporte != 'PROCESO' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PROCESO. Estado actual: ', v_estado_reporte);
        SET p_ruta_archivo = NULL;
    ELSE
        -- 3. Obtener ID del estado PENDIENTE
        SELECT idEstado INTO v_id_estado_pendiente
        FROM Tbl_Estado
        WHERE Estado = 'PENDIENTE'
        LIMIT 1;
        
        -- 4. Cambiar estado del reporte a PENDIENTE
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_pendiente
        WHERE idRegistro = v_id_registro;
        
        -- 5. Marcar imagen como RECHAZADA
        UPDATE tbl_imagenes_pendientes
        SET 
            Estado = 'RECHAZADA',
            FechaValidacion = NOW(),
            idUsuarioValido = p_id_usuario_valido,
            MotivoRechazo = p_motivo_rechazo
        WHERE idImagenPendiente = p_id_imagen_pendiente;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen rechazada exitosamente. Estado cambiado a PENDIENTE';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de rechazo
        ip.FechaValidacion,
        ip.MotivoRechazo,
        uv.Dni as UsuarioValidoDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON ip.idImagenPendiente = p_id_imagen_pendiente
    LEFT JOIN tbl_usuario uv ON ip.idUsuarioValido = uv.idUsuario
    WHERE r.idRegistro = v_id_registro;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_imagen_pendiente`: ID de la imagen a rechazar
- `p_id_usuario_valido`: ID del admin que rechaza
- `p_motivo_rechazo`: Texto opcional con razón del rechazo

**Parámetros de Salida:**
- `p_success`: TRUE si exitoso, FALSE si error
- `p_mensaje`: Mensaje descriptivo del resultado
- `p_ruta_archivo`: Ruta del archivo a eliminar (para backend)

**Operaciones Atómicas:**
1. Obtener datos de imagen y reporte
2. Validar estado imagen = PENDIENTE
3. Validar estado reporte = PROCESO
4. Cambiar estado reporte a PENDIENTE
5. Marcar imagen como RECHAZADA
6. Registrar fecha, usuario y motivo
7. Retornar ruta de archivo para eliminación física
8. Retornar datos completos


#### 3.1.5 Stored Procedure: sp_obtener_reportes_con_permisos

**Propósito:** Obtener reportes con permisos calculados según el rol del usuario.

```sql
DELIMITER //

CREATE PROCEDURE sp_obtener_reportes_con_permisos(
    IN p_id_usuario INT,
    IN p_rol VARCHAR(50),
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
    
    -- Resultado 2: Registros con permisos calculados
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
            -- Permisos calculados según rol
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_crear,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_editar,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_eliminar,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' AND e.Estado = 'PROCESO' THEN TRUE
                ELSE FALSE
            END as puede_validar,
            CASE 
                WHEN p_rol = 'SUPERVISOR' AND e.Estado = 'PENDIENTE' THEN TRUE
                ELSE FALSE
            END as puede_subir_levantamiento,
            -- Indicador de imagen pendiente
            CASE 
                WHEN ip.idImagenPendiente IS NOT NULL THEN TRUE
                ELSE FALSE
            END as tiene_imagen_pendiente,
            ip.idImagenPendiente,
            ip.RutaArchivo as ImagenPendienteRuta,
            ip.FechaSubida as ImagenPendienteFecha
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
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
            -- Permisos calculados según rol
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_crear,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_editar,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
                ELSE FALSE
            END as puede_eliminar,
            CASE 
                WHEN p_rol = 'ADMINISTRADOR' AND e.Estado = 'PROCESO' THEN TRUE
                ELSE FALSE
            END as puede_validar,
            CASE 
                WHEN p_rol = 'SUPERVISOR' AND e.Estado = 'PENDIENTE' THEN TRUE
                ELSE FALSE
            END as puede_subir_levantamiento,
            -- Indicador de imagen pendiente
            CASE 
                WHEN ip.idImagenPendiente IS NOT NULL THEN TRUE
                ELSE FALSE
            END as tiene_imagen_pendiente,
            ip.idImagenPendiente,
            ip.RutaArchivo as ImagenPendienteRuta,
            ip.FechaSubida as ImagenPendienteFecha
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
        WHERE e.Estado = p_estado_filtro
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    END IF;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_usuario`: ID del usuario actual
- `p_rol`: Rol del usuario (ADMINISTRADOR/SUPERVISOR)
- `p_estado_filtro`: Filtro opcional por estado
- `p_limit`: Límite de registros
- `p_offset`: Offset para paginación

**Campos de Permisos Calculados:**
- `puede_crear`: TRUE si puede crear reportes
- `puede_editar`: TRUE si puede editar reportes
- `puede_eliminar`: TRUE si puede eliminar reportes
- `puede_validar`: TRUE si puede validar imágenes (Admin + Estado PROCESO)
- `puede_subir_levantamiento`: TRUE si puede subir imagen (Supervisor + Estado PENDIENTE)
- `tiene_imagen_pendiente`: TRUE si hay imagen pendiente de validación


#### 3.1.6 Stored Procedure: sp_obtener_imagenes_pendientes_validacion

**Propósito:** Obtener todas las imágenes pendientes de validación para el dashboard del admin.

```sql
DELIMITER //

CREATE PROCEDURE sp_obtener_imagenes_pendientes_validacion(
    IN p_id_usuario_admin INT
)
BEGIN
    SELECT 
        ip.idImagenPendiente,
        ip.RutaArchivo,
        ip.FechaSubida,
        ip.Estado as EstadoImagen,
        -- Datos del reporte
        r.idRegistro,
        r.Codigo,
        r.Descripcion,
        e.Estado as EstadoReporte,
        -- Datos del usuario que subió
        us.idUsuario as idUsuarioSubio,
        us.Dni as UsuarioSubioDni,
        -- Datos de ubicación
        CONCAT_WS(' - ', 
            IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
            u.Sector,
            u.Detalle
        ) as Ubicacion,
        ri.Riesgo
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    INNER JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    WHERE ip.Estado = 'PENDIENTE'
    AND e.Estado = 'PROCESO'
    ORDER BY ip.FechaSubida ASC;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_usuario_admin`: ID del administrador (para auditoría)

**Retorna:**
- Lista completa de imágenes pendientes con datos del reporte y usuario

#### 3.1.7 Stored Procedure: sp_obtener_detalle_reporte_con_permisos

**Propósito:** Obtener detalle completo de un reporte con permisos y datos de imágenes pendientes.

```sql
DELIMITER //

CREATE PROCEDURE sp_obtener_detalle_reporte_con_permisos(
    IN p_id_registro INT,
    IN p_id_usuario INT,
    IN p_rol VARCHAR(50)
)
BEGIN
    SELECT 
        r.*,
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
        -- Permisos calculados
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
            ELSE FALSE
        END as puede_editar,
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
            ELSE FALSE
        END as puede_eliminar,
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' AND e.Estado = 'PROCESO' THEN TRUE
            ELSE FALSE
        END as puede_validar,
        CASE 
            WHEN p_rol = 'SUPERVISOR' AND e.Estado = 'PENDIENTE' THEN TRUE
            ELSE FALSE
        END as puede_subir_levantamiento,
        -- Datos de imagen pendiente (si existe)
        ip.idImagenPendiente,
        ip.RutaArchivo as ImagenPendienteRuta,
        ip.FechaSubida as ImagenPendienteFecha,
        ip.Estado as ImagenPendienteEstado,
        us.Dni as UsuarioSubioDni,
        -- Datos de validación (si existe)
        ip.FechaValidacion,
        ip.MotivoRechazo,
        uv.Dni as UsuarioValidoDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro 
        AND ip.Estado IN ('PENDIENTE', 'APROBADA', 'RECHAZADA')
    LEFT JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    LEFT JOIN tbl_usuario uv ON ip.idUsuarioValido = uv.idUsuario
    WHERE r.idRegistro = p_id_registro
    ORDER BY ip.FechaSubida DESC
    LIMIT 1;
END//

DELIMITER ;
```

**Parámetros de Entrada:**
- `p_id_registro`: ID del reporte
- `p_id_usuario`: ID del usuario actual
- `p_rol`: Rol del usuario

**Retorna:**
- Detalle completo del reporte
- Permisos calculados
- Datos de imagen pendiente (si existe)
- Historial de validación

---

### 3.2 Backend Layer (Python/Flask)

#### 3.2.1 Modelo: ImagenPendienteModel

```python
"""Modelo para tbl_imagenes_pendientes"""
from models.database import get_db_connection


class ImagenPendienteModel:
    """Model for managing tbl_imagenes_pendientes using Stored Procedures"""
    
    @staticmethod
    def subir_imagen(id_registro, ruta_archivo, id_usuario_subio):
        """
        Subir imagen de levantamiento usando SP
        
        Args:
            id_registro: ID del reporte
            ruta_archivo: Ruta donde se guardó la imagen
            id_usuario_subio: ID del supervisor que sube
            
        Returns:
            dict: {
                'success': bool,
                'mensaje': str,
                'reporte': dict (datos completos del reporte actualizado)
            }
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Preparar parámetros OUT
            args = [
                id_registro,
                ruta_archivo,
                id_usuario_subio,
                False,  # OUT p_success
                ''      # OUT p_mensaje
            ]
            
            # Llamar SP
            result = cursor.callproc('sp_subir_imagen_levantamiento', args)
            
            # Obtener valores OUT
            success = result[3]
            mensaje = result[4]
            
            # Obtener datos del reporte actualizado
            reporte = None
            for result_set in cursor.stored_results():
                rows = result_set.fetchall()
                if rows:
                    reporte = rows[0]
                    break
            
            cursor.close()
            
            return {
                'success': success,
                'mensaje': mensaje,
                'reporte': reporte
            }
    
    @staticmethod
    def aprobar_imagen(id_imagen_pendiente, id_usuario_valido):
        """
        Aprobar imagen de levantamiento usando SP
        
        Args:
            id_imagen_pendiente: ID de la imagen a aprobar
            id_usuario_valido: ID del admin que aprueba
            
        Returns:
            dict: {
                'success': bool,
                'mensaje': str,
                'reporte': dict (datos completos del reporte actualizado)
            }
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Preparar parámetros OUT
            args = [
                id_imagen_pendiente,
                id_usuario_valido,
                False,  # OUT p_success
                ''      # OUT p_mensaje
            ]
            
            # Llamar SP
            result = cursor.callproc('sp_aprobar_imagen_levantamiento', args)
            
            # Obtener valores OUT
            success = result[2]
            mensaje = result[3]
            
            # Obtener datos del reporte actualizado
            reporte = None
            for result_set in cursor.stored_results():
                rows = result_set.fetchall()
                if rows:
                    reporte = rows[0]
                    break
            
            cursor.close()
            
            return {
                'success': success,
                'mensaje': mensaje,
                'reporte': reporte
            }
    
    @staticmethod
    def rechazar_imagen(id_imagen_pendiente, id_usuario_valido, motivo_rechazo=None):
        """
        Rechazar imagen de levantamiento usando SP
        
        Args:
            id_imagen_pendiente: ID de la imagen a rechazar
            id_usuario_valido: ID del admin que rechaza
            motivo_rechazo: Texto opcional con razón del rechazo
            
        Returns:
            dict: {
                'success': bool,
                'mensaje': str,
                'ruta_archivo': str (para eliminar físicamente),
                'reporte': dict (datos completos del reporte actualizado)
            }
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Preparar parámetros OUT
            args = [
                id_imagen_pendiente,
                id_usuario_valido,
                motivo_rechazo,
                False,  # OUT p_success
                '',     # OUT p_mensaje
                ''      # OUT p_ruta_archivo
            ]
            
            # Llamar SP
            result = cursor.callproc('sp_rechazar_imagen_levantamiento', args)
            
            # Obtener valores OUT
            success = result[3]
            mensaje = result[4]
            ruta_archivo = result[5]
            
            # Obtener datos del reporte actualizado
            reporte = None
            for result_set in cursor.stored_results():
                rows = result_set.fetchall()
                if rows:
                    reporte = rows[0]
                    break
            
            cursor.close()
            
            return {
                'success': success,
                'mensaje': mensaje,
                'ruta_archivo': ruta_archivo,
                'reporte': reporte
            }
    
    @staticmethod
    def obtener_imagenes_pendientes_validacion(id_usuario_admin):
        """
        Obtener todas las imágenes pendientes de validación
        
        Args:
            id_usuario_admin: ID del administrador
            
        Returns:
            list: Lista de imágenes pendientes con datos del reporte
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_obtener_imagenes_pendientes_validacion', [id_usuario_admin])
            
            # Obtener result set
            imagenes = []
            for result_set in cursor.stored_results():
                imagenes = result_set.fetchall()
                break
            
            cursor.close()
            
            return imagenes
```


#### 3.2.2 Decorador de Roles

```python
"""Decorador para control de acceso por roles"""
from functools import wraps
from flask import session, jsonify, redirect, url_for, flash


def role_required(*roles):
    """
    Decorador para proteger rutas por rol
    
    Args:
        *roles: Lista de roles permitidos (ej: 'ADMINISTRADOR', 'SUPERVISOR')
        
    Usage:
        @app.route('/admin-only')
        @role_required('ADMINISTRADOR')
        def admin_function():
            pass
            
        @app.route('/admin-or-supervisor')
        @role_required('ADMINISTRADOR', 'SUPERVISOR')
        def shared_function():
            pass
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            # Verificar si el usuario está autenticado
            if 'user_id' not in session:
                # Para requests AJAX, retornar JSON
                if request.is_json or request.headers.get('X-Requested-With') == 'XMLHttpRequest':
                    return jsonify({
                        'error': 'No autenticado',
                        'redirect': url_for('login')
                    }), 401
                # Para requests normales, redirigir a login
                flash('Debes iniciar sesión para acceder', 'error')
                return redirect(url_for('login'))
            
            # Verificar si el usuario tiene el rol requerido
            user_role = session.get('rol', 'VISUALIZADOR')
            
            if user_role not in roles:
                # Para requests AJAX, retornar JSON
                if request.is_json or request.headers.get('X-Requested-With') == 'XMLHttpRequest':
                    return jsonify({
                        'error': 'No tienes permisos para realizar esta acción',
                        'required_roles': list(roles),
                        'your_role': user_role
                    }), 403
                # Para requests normales, mostrar error y redirigir
                flash(f'No tienes permisos para acceder. Se requiere rol: {", ".join(roles)}', 'error')
                return redirect(url_for('dashboard'))
            
            return f(*args, **kwargs)
        return decorated_function
    return decorator


def admin_only(f):
    """Shortcut para rutas solo de administrador"""
    return role_required('ADMINISTRADOR')(f)


def supervisor_or_admin(f):
    """Shortcut para rutas de supervisor o administrador"""
    return role_required('ADMINISTRADOR', 'SUPERVISOR')(f)
```

#### 3.2.3 Actualización del Modelo RegistroModel

```python
"""Actualización del modelo Registro para incluir permisos"""

class RegistroModel:
    # ... métodos existentes ...
    
    @staticmethod
    def get_all_con_permisos(id_usuario, rol, estado_filtro=None, page=1, per_page=10):
        """
        Get all registros with permissions using SP
        
        Args:
            id_usuario: ID del usuario actual
            rol: Rol del usuario (ADMINISTRADOR/SUPERVISOR)
            estado_filtro: Filtro opcional por estado
            page: Número de página
            per_page: Registros por página
            
        Returns:
            tuple: (registros, total_registros)
        """
        offset = (page - 1) * per_page
        
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Llamar SP que retorna 2 result sets
            cursor.callproc('sp_obtener_reportes_con_permisos', [
                id_usuario,
                rol,
                estado_filtro,
                per_page,
                offset
            ])
            
            # Obtener todos los result sets
            total = 0
            registros = []
            
            # Iterar sobre todos los result sets
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    # Primer result set: total (tiene columna 'total')
                    if 'total' in rows[0]:
                        total = rows[0]['total']
                    # Segundo result set: registros (tiene columna 'idRegistro')
                    elif 'idRegistro' in rows[0]:
                        registros = rows
            
            cursor.close()
            
            return registros, total
    
    @staticmethod
    def get_by_id_con_permisos(registro_id, id_usuario, rol):
        """
        Get a single registro by ID with permissions using SP
        
        Args:
            registro_id: ID del reporte
            id_usuario: ID del usuario actual
            rol: Rol del usuario
            
        Returns:
            dict: Datos del reporte con permisos
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_obtener_detalle_reporte_con_permisos', [
                registro_id,
                id_usuario,
                rol
            ])
            
            # Obtener el result set
            registro = None
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    registro = rows[0]
                    break
            
            cursor.close()
            
            return registro
```


#### 3.2.4 Nuevas Rutas Flask

```python
"""Nuevas rutas para control de acceso y validación de imágenes"""
from flask import Flask, request, jsonify, session
from models.imagen_pendiente import ImagenPendienteModel
from models.registro import RegistroModel
from utils.file_handler import handle_image_upload, delete_file
import os


# ============================================================
# RUTA: Subir imagen de levantamiento (SUPERVISOR)
# ============================================================
@app.route('/reporte/<int:id>/subir-levantamiento', methods=['POST'])
@role_required('SUPERVISOR', 'ADMINISTRADOR')
def subir_levantamiento(id):
    """
    Subir imagen de levantamiento para un reporte en estado PENDIENTE
    
    Permisos: SUPERVISOR, ADMINISTRADOR
    Estado requerido: PENDIENTE
    Cambio de estado: PENDIENTE → PROCESO
    """
    try:
        # Validar que se subió un archivo
        if 'imagen' not in request.files:
            return jsonify({
                'success': False,
                'error': 'No se proporcionó ninguna imagen'
            }), 400
        
        archivo = request.files['imagen']
        
        if archivo.filename == '':
            return jsonify({
                'success': False,
                'error': 'No se seleccionó ningún archivo'
            }), 400
        
        # Guardar archivo en carpeta temporal
        ruta_archivo = handle_image_upload(
            archivo, 
            'levantamiento',
            subfolder='temp'  # Guardar en static/uploads/temp/
        )
        
        if not ruta_archivo:
            return jsonify({
                'success': False,
                'error': 'Error al guardar la imagen'
            }), 500
        
        # Llamar SP para subir imagen
        resultado = ImagenPendienteModel.subir_imagen(
            id_registro=id,
            ruta_archivo=ruta_archivo,
            id_usuario_subio=session.get('user_id')
        )
        
        if not resultado['success']:
            # Si falla, eliminar archivo
            delete_file(ruta_archivo)
            return jsonify({
                'success': False,
                'error': resultado['mensaje']
            }), 400
        
        return jsonify({
            'success': True,
            'mensaje': resultado['mensaje'],
            'reporte': resultado['reporte']
        }), 200
    
    except Exception as e:
        return jsonify({
            'success': False,
            'error': f'Error al subir imagen: {str(e)}'
        }), 500


# ============================================================
# RUTA: Aprobar imagen de levantamiento (ADMINISTRADOR)
# ============================================================
@app.route('/reporte/<int:id>/aprobar-levantamiento', methods=['POST'])
@admin_only
def aprobar_levantamiento(id):
    """
    Aprobar imagen de levantamiento
    
    Permisos: ADMINISTRADOR
    Estado requerido: PROCESO
    Cambio de estado: PROCESO → CULMINADO
    """
    try:
        data = request.get_json()
        id_imagen_pendiente = data.get('id_imagen_pendiente')
        
        if not id_imagen_pendiente:
            return jsonify({
                'success': False,
                'error': 'ID de imagen pendiente no proporcionado'
            }), 400
        
        # Llamar SP para aprobar imagen
        resultado = ImagenPendienteModel.aprobar_imagen(
            id_imagen_pendiente=id_imagen_pendiente,
            id_usuario_valido=session.get('user_id')
        )
        
        if not resultado['success']:
            return jsonify({
                'success': False,
                'error': resultado['mensaje']
            }), 400
        
        # Mover archivo de temp/ a uploads/
        reporte = resultado['reporte']
        ruta_temp = reporte.get('EvidenciaLevantamiento')
        
        if ruta_temp and 'temp/' in ruta_temp:
            # Mover archivo
            ruta_definitiva = ruta_temp.replace('temp/', '')
            
            try:
                os.makedirs(os.path.dirname(ruta_definitiva), exist_ok=True)
                os.rename(ruta_temp, ruta_definitiva)
                
                # Actualizar ruta en BD (opcional, ya está en EvidenciaLevantamiento)
                # El SP ya actualizó la ruta correctamente
            except Exception as e:
                print(f"Error al mover archivo: {e}")
                # No fallar la operación si no se puede mover
        
        return jsonify({
            'success': True,
            'mensaje': resultado['mensaje'],
            'reporte': resultado['reporte']
        }), 200
    
    except Exception as e:
        return jsonify({
            'success': False,
            'error': f'Error al aprobar imagen: {str(e)}'
        }), 500


# ============================================================
# RUTA: Rechazar imagen de levantamiento (ADMINISTRADOR)
# ============================================================
@app.route('/reporte/<int:id>/rechazar-levantamiento', methods=['POST'])
@admin_only
def rechazar_levantamiento(id):
    """
    Rechazar imagen de levantamiento
    
    Permisos: ADMINISTRADOR
    Estado requerido: PROCESO
    Cambio de estado: PROCESO → PENDIENTE
    """
    try:
        data = request.get_json()
        id_imagen_pendiente = data.get('id_imagen_pendiente')
        motivo_rechazo = data.get('motivo_rechazo', None)
        
        if not id_imagen_pendiente:
            return jsonify({
                'success': False,
                'error': 'ID de imagen pendiente no proporcionado'
            }), 400
        
        # Llamar SP para rechazar imagen
        resultado = ImagenPendienteModel.rechazar_imagen(
            id_imagen_pendiente=id_imagen_pendiente,
            id_usuario_valido=session.get('user_id'),
            motivo_rechazo=motivo_rechazo
        )
        
        if not resultado['success']:
            return jsonify({
                'success': False,
                'error': resultado['mensaje']
            }), 400
        
        # Eliminar archivo físico
        ruta_archivo = resultado.get('ruta_archivo')
        if ruta_archivo:
            delete_file(ruta_archivo)
        
        return jsonify({
            'success': True,
            'mensaje': resultado['mensaje'],
            'reporte': resultado['reporte']
        }), 200
    
    except Exception as e:
        return jsonify({
            'success': False,
            'error': f'Error al rechazar imagen: {str(e)}'
        }), 500


# ============================================================
# RUTA: Obtener imágenes pendientes de validación (ADMINISTRADOR)
# ============================================================
@app.route('/reportes/pendientes-validacion', methods=['GET'])
@admin_only
def obtener_pendientes_validacion():
    """
    Obtener todas las imágenes pendientes de validación
    
    Permisos: ADMINISTRADOR
    Uso: Dashboard para mostrar contador de pendientes
    """
    try:
        imagenes = ImagenPendienteModel.obtener_imagenes_pendientes_validacion(
            id_usuario_admin=session.get('user_id')
        )
        
        return jsonify({
            'success': True,
            'total': len(imagenes),
            'imagenes': imagenes
        }), 200
    
    except Exception as e:
        return jsonify({
            'success': False,
            'error': f'Error al obtener pendientes: {str(e)}'
        }), 500


# ============================================================
# RUTA: Actualizar login para redirigir según rol
# ============================================================
@app.route('/login', methods=['GET', 'POST'])
def login():
    """Login page - con redirección según rol"""
    if request.method == 'POST':
        dni = request.form.get('usuario', '').strip()
        contraseña = request.form.get('contraseña', '').strip()
        
        if not dni or not contraseña:
            flash('Por favor ingresa DNI y contraseña', 'error')
            return render_template('login.html')
        
        if not dni.isdigit() or len(dni) != 8:
            flash('El DNI debe tener 8 dígitos', 'error')
            return render_template('login.html')
        
        try:
            user = UsuarioModel.authenticate(dni, contraseña)
            
            if user:
                session['user_id'] = user['idUsuario']
                session['usuario'] = user['Dni']
                session['dni'] = user['Dni']
                session['rol'] = user['Rol'] if user['Rol'] else 'VISUALIZADOR'
                session.permanent = True
                
                flash('Inicio de sesión exitoso', 'success')
                
                # Redirigir según rol
                if session['rol'] == 'SUPERVISOR':
                    # Supervisor va directo a tabla de reportes
                    return redirect(url_for('dashboard', seccion='desvios'))
                else:
                    # Admin y otros van al dashboard
                    return redirect(url_for('dashboard'))
            else:
                flash('DNI o contraseña incorrectos', 'error')
        
        except Exception as e:
            flash('Error de conexión a la base de datos', 'error')
            print(f"Error en login: {e}")
    
    return render_template('login.html')


# ============================================================
# RUTA: Actualizar lista de reportes para usar permisos
# ============================================================
@app.route('/desvios-ambientales', methods=['GET', 'POST'])
@login_required
def desvios_ambientales():
    """Environmental deviations management - con permisos por rol"""
    if request.method == 'POST':
        # Solo ADMINISTRADOR puede crear reportes
        if session.get('rol') != 'ADMINISTRADOR':
            flash('No tienes permisos para crear reportes', 'error')
            return redirect(url_for('dashboard', seccion='desvios'))
        
        return _create_reporte()
    
    return _list_reportes_con_permisos()


def _list_reportes_con_permisos():
    """List reportes with pagination, filters and permissions"""
    estado_filtro = request.args.get('estado', '')
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 10, type=int)
    
    if per_page not in [10, 20, 50, 100]:
        per_page = 10
    
    try:
        # Usar nuevo método con permisos
        reportes, total_reportes = RegistroModel.get_all_con_permisos(
            id_usuario=session.get('user_id'),
            rol=session.get('rol', 'VISUALIZADOR'),
            estado_filtro=estado_filtro if estado_filtro else None,
            page=page,
            per_page=per_page
        )
        
        total_pages = (total_reportes + per_page - 1) // per_page
        estados = RegistroModel.get_estados()
        catalogos = CatalogosModel.cargar_todos()
    
    except Exception as e:
        reportes = []
        estados = []
        catalogos = {}
        total_reportes = 0
        total_pages = 0
        flash(f'Error al cargar reportes: {str(e)}', 'error')
    
    return render_template('desvios_content.html', 
                         usuario=session.get('usuario'),
                         rol=session.get('rol'),  # Pasar rol al template
                         reportes=reportes,
                         estados=estados,
                         estado_filtro=estado_filtro,
                         page=page,
                         per_page=per_page,
                         total_reportes=total_reportes,
                         total_pages=total_pages,
                         catalogos=catalogos)
```


### 3.3 Frontend Layer

#### 3.3.1 Actualización de utils/file_handler.py

```python
"""Actualización para manejar carpeta temporal"""

def handle_image_upload(file, prefix, subfolder=None):
    """
    Handle image upload with optional subfolder
    
    Args:
        file: File object from request.files
        prefix: Prefix for filename (e.g., 'evidencia', 'levantamiento')
        subfolder: Optional subfolder (e.g., 'temp')
        
    Returns:
        str: Relative path to saved file or None if error
    """
    if file and allowed_file(file.filename):
        filename = secure_filename(file.filename)
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        unique_filename = f"{prefix}_{timestamp}_{filename}"
        
        # Determinar carpeta de destino
        if subfolder:
            upload_path = os.path.join(app.config['UPLOAD_FOLDER'], subfolder)
        else:
            upload_path = app.config['UPLOAD_FOLDER']
        
        # Crear carpeta si no existe
        os.makedirs(upload_path, exist_ok=True)
        
        # Guardar archivo
        file_path = os.path.join(upload_path, unique_filename)
        file.save(file_path)
        
        # Retornar ruta relativa
        if subfolder:
            return f"static/uploads/{subfolder}/{unique_filename}"
        else:
            return f"static/uploads/{unique_filename}"
    
    return None
```

#### 3.3.2 Modal de Subir Levantamiento (Supervisor)

```html
<!-- Modal para subir imagen de levantamiento -->
<div class="modal fade" id="modalSubirLevantamiento" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Subir Imagen de Levantamiento</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <!-- Información del reporte -->
                <div class="alert alert-info">
                    <strong>Reporte:</strong> <span id="subirLevCodigo"></span><br>
                    <strong>Descripción:</strong> <span id="subirLevDescripcion"></span><br>
                    <strong>Ubicación:</strong> <span id="subirLevUbicacion"></span>
                </div>
                
                <!-- Zona de subida de imagen -->
                <div class="mb-3">
                    <label class="form-label">Seleccionar Imagen</label>
                    <div class="drop-zone" id="dropZoneLevantamiento">
                        <i class="bi bi-cloud-upload" style="font-size: 3rem;"></i>
                        <p>Arrastra una imagen aquí o haz click para seleccionar</p>
                        <input type="file" id="inputImagenLevantamiento" accept="image/jpeg,image/jpg,image/png" style="display: none;">
                    </div>
                </div>
                
                <!-- Preview de la imagen -->
                <div id="previewLevantamiento" style="display: none;">
                    <label class="form-label">Vista Previa</label>
                    <div class="text-center">
                        <img id="imgPreviewLevantamiento" src="" alt="Preview" style="max-width: 100%; max-height: 400px;">
                    </div>
                    <div class="mt-2">
                        <small class="text-muted">
                            <strong>Archivo:</strong> <span id="nombreArchivoLevantamiento"></span><br>
                            <strong>Tamaño:</strong> <span id="tamanoArchivoLevantamiento"></span>
                        </small>
                    </div>
                </div>
                
                <!-- Validaciones -->
                <div class="alert alert-warning mt-3">
                    <small>
                        <strong>Requisitos:</strong><br>
                        • Formatos permitidos: JPG, JPEG, PNG<br>
                        • Tamaño máximo: 5MB<br>
                        • Dimensiones mínimas: 800x600 px
                    </small>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="bi bi-x-circle"></i> Cancelar
                </button>
                <button type="button" class="btn btn-primary" id="btnSubirLevantamiento" disabled>
                    <i class="bi bi-upload"></i> Subir Imagen
                </button>
            </div>
        </div>
    </div>
</div>

<style>
.drop-zone {
    border: 2px dashed #ccc;
    border-radius: 8px;
    padding: 40px;
    text-align: center;
    cursor: pointer;
    transition: all 0.3s;
}

.drop-zone:hover {
    border-color: #007bff;
    background-color: #f8f9fa;
}

.drop-zone.dragover {
    border-color: #28a745;
    background-color: #d4edda;
}
</style>

<script>
// Variables globales
let archivoSeleccionado = null;
let reporteIdActual = null;

// Inicializar modal de subir levantamiento
function inicializarModalSubirLevantamiento() {
    const dropZone = document.getElementById('dropZoneLevantamiento');
    const inputFile = document.getElementById('inputImagenLevantamiento');
    const btnSubir = document.getElementById('btnSubirLevantamiento');
    
    // Click en zona de drop
    dropZone.addEventListener('click', () => {
        inputFile.click();
    });
    
    // Drag & Drop
    dropZone.addEventListener('dragover', (e) => {
        e.preventDefault();
        dropZone.classList.add('dragover');
    });
    
    dropZone.addEventListener('dragleave', () => {
        dropZone.classList.remove('dragover');
    });
    
    dropZone.addEventListener('drop', (e) => {
        e.preventDefault();
        dropZone.classList.remove('dragover');
        
        const files = e.dataTransfer.files;
        if (files.length > 0) {
            manejarArchivoSeleccionado(files[0]);
        }
    });
    
    // Selección de archivo
    inputFile.addEventListener('change', (e) => {
        if (e.target.files.length > 0) {
            manejarArchivoSeleccionado(e.target.files[0]);
        }
    });
    
    // Botón subir
    btnSubir.addEventListener('click', subirImagenLevantamiento);
}

// Manejar archivo seleccionado
function manejarArchivoSeleccionado(file) {
    // Validar tipo
    const tiposPermitidos = ['image/jpeg', 'image/jpg', 'image/png'];
    if (!tiposPermitidos.includes(file.type)) {
        mostrarError('Formato no permitido. Use JPG, JPEG o PNG');
        return;
    }
    
    // Validar tamaño (5MB)
    const tamanoMaximo = 5 * 1024 * 1024;
    if (file.size > tamanoMaximo) {
        mostrarError('La imagen es muy grande. Tamaño máximo: 5MB');
        return;
    }
    
    // Guardar archivo
    archivoSeleccionado = file;
    
    // Mostrar preview
    const reader = new FileReader();
    reader.onload = (e) => {
        document.getElementById('imgPreviewLevantamiento').src = e.target.result;
        document.getElementById('nombreArchivoLevantamiento').textContent = file.name;
        document.getElementById('tamanoArchivoLevantamiento').textContent = formatearTamano(file.size);
        document.getElementById('previewLevantamiento').style.display = 'block';
        document.getElementById('btnSubirLevantamiento').disabled = false;
    };
    reader.readAsDataURL(file);
}

// Formatear tamaño de archivo
function formatearTamano(bytes) {
    if (bytes < 1024) return bytes + ' B';
    if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB';
    return (bytes / (1024 * 1024)).toFixed(2) + ' MB';
}

// Abrir modal de subir levantamiento
function abrirModalSubirLevantamiento(idReporte) {
    reporteIdActual = idReporte;
    
    // Obtener datos del reporte
    fetch(`/reporte/${idReporte}`)
        .then(response => response.json())
        .then(data => {
            document.getElementById('subirLevCodigo').textContent = data.Codigo;
            document.getElementById('subirLevDescripcion').textContent = data.Descripcion;
            document.getElementById('subirLevUbicacion').textContent = data.Ubicacion;
            
            // Resetear formulario
            archivoSeleccionado = null;
            document.getElementById('previewLevantamiento').style.display = 'none';
            document.getElementById('btnSubirLevantamiento').disabled = true;
            document.getElementById('inputImagenLevantamiento').value = '';
            
            // Mostrar modal
            const modal = new bootstrap.Modal(document.getElementById('modalSubirLevantamiento'));
            modal.show();
        })
        .catch(error => {
            console.error('Error:', error);
            mostrarError('Error al cargar datos del reporte');
        });
}

// Subir imagen de levantamiento
function subirImagenLevantamiento() {
    if (!archivoSeleccionado || !reporteIdActual) {
        mostrarError('No se ha seleccionado ninguna imagen');
        return;
    }
    
    const btnSubir = document.getElementById('btnSubirLevantamiento');
    btnSubir.disabled = true;
    btnSubir.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Subiendo...';
    
    // Crear FormData
    const formData = new FormData();
    formData.append('imagen', archivoSeleccionado);
    
    // Enviar request
    fetch(`/reporte/${reporteIdActual}/subir-levantamiento`, {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarExito(data.mensaje);
            
            // Cerrar modal
            bootstrap.Modal.getInstance(document.getElementById('modalSubirLevantamiento')).hide();
            
            // Recargar tabla
            cargarReportes();
        } else {
            mostrarError(data.error || 'Error al subir imagen');
            btnSubir.disabled = false;
            btnSubir.innerHTML = '<i class="bi bi-upload"></i> Subir Imagen';
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarError('Error al subir imagen');
        btnSubir.disabled = false;
        btnSubir.innerHTML = '<i class="bi bi-upload"></i> Subir Imagen';
    });
}

// Inicializar al cargar página
document.addEventListener('DOMContentLoaded', () => {
    inicializarModalSubirLevantamiento();
});
</script>
```


#### 3.3.3 Modal de Validación (Administrador)

```html
<!-- Modal para validar imagen de levantamiento -->
<div class="modal fade" id="modalValidarLevantamiento" tabindex="-1">
    <div class="modal-dialog modal-xl">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Validar Imagen de Levantamiento</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="row">
                    <!-- Columna izquierda: Información del reporte -->
                    <div class="col-md-4">
                        <h6 class="mb-3">Información del Reporte</h6>
                        
                        <div class="mb-2">
                            <strong>Código:</strong><br>
                            <span id="validarCodigo"></span>
                        </div>
                        
                        <div class="mb-2">
                            <strong>Descripción:</strong><br>
                            <span id="validarDescripcion"></span>
                        </div>
                        
                        <div class="mb-2">
                            <strong>Ubicación:</strong><br>
                            <span id="validarUbicacion"></span>
                        </div>
                        
                        <div class="mb-2">
                            <strong>Riesgo:</strong><br>
                            <span id="validarRiesgo" class="badge"></span>
                        </div>
                        
                        <hr>
                        
                        <h6 class="mb-3">Información de Subida</h6>
                        
                        <div class="mb-2">
                            <strong>Subido por:</strong><br>
                            <span id="validarUsuarioSubio"></span>
                        </div>
                        
                        <div class="mb-2">
                            <strong>Fecha de subida:</strong><br>
                            <span id="validarFechaSubida"></span>
                        </div>
                        
                        <hr>
                        
                        <!-- Motivo de rechazo (opcional) -->
                        <div id="divMotivoRechazo" style="display: none;">
                            <label class="form-label">Motivo de Rechazo (Opcional)</label>
                            <textarea id="motivoRechazo" class="form-control" rows="3" 
                                      placeholder="Explica por qué se rechaza la imagen..."></textarea>
                        </div>
                    </div>
                    
                    <!-- Columna derecha: Imagen -->
                    <div class="col-md-8">
                        <h6 class="mb-3">Imagen de Levantamiento</h6>
                        
                        <div class="text-center">
                            <img id="imgValidarLevantamiento" src="" alt="Imagen de Levantamiento" 
                                 style="max-width: 100%; max-height: 600px; border: 1px solid #ddd; border-radius: 8px;">
                        </div>
                        
                        <div class="mt-3 text-center">
                            <a id="linkDescargarImagen" href="" download class="btn btn-sm btn-outline-primary">
                                <i class="bi bi-download"></i> Descargar Imagen
                            </a>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="bi bi-x-circle"></i> Cancelar
                </button>
                <button type="button" class="btn btn-danger" id="btnRechazarImagen">
                    <i class="bi bi-x-lg"></i> Rechazar
                </button>
                <button type="button" class="btn btn-success" id="btnAprobarImagen">
                    <i class="bi bi-check-lg"></i> Aprobar
                </button>
            </div>
        </div>
    </div>
</div>

<script>
// Variables globales para validación
let imagenPendienteIdActual = null;
let reporteIdValidacion = null;

// Abrir modal de validación
function abrirModalValidarLevantamiento(idReporte, idImagenPendiente) {
    reporteIdValidacion = idReporte;
    imagenPendienteIdActual = idImagenPendiente;
    
    // Obtener datos del reporte con permisos
    fetch(`/reporte/${idReporte}`)
        .then(response => response.json())
        .then(data => {
            // Llenar información del reporte
            document.getElementById('validarCodigo').textContent = data.Codigo;
            document.getElementById('validarDescripcion').textContent = data.Descripcion;
            document.getElementById('validarUbicacion').textContent = data.Ubicacion;
            
            // Riesgo con color
            const badgeRiesgo = document.getElementById('validarRiesgo');
            badgeRiesgo.textContent = data.Riesgo;
            badgeRiesgo.className = 'badge';
            if (data.Riesgo === 'ALTO') {
                badgeRiesgo.classList.add('bg-danger');
            } else if (data.Riesgo === 'MEDIO') {
                badgeRiesgo.classList.add('bg-warning');
            } else {
                badgeRiesgo.classList.add('bg-success');
            }
            
            // Información de subida
            document.getElementById('validarUsuarioSubio').textContent = data.UsuarioSubioDni || 'N/A';
            document.getElementById('validarFechaSubida').textContent = formatearFecha(data.ImagenPendienteFecha);
            
            // Imagen
            const rutaImagen = data.ImagenPendienteRuta || '';
            document.getElementById('imgValidarLevantamiento').src = '/' + rutaImagen;
            document.getElementById('linkDescargarImagen').href = '/' + rutaImagen;
            
            // Resetear motivo de rechazo
            document.getElementById('divMotivoRechazo').style.display = 'none';
            document.getElementById('motivoRechazo').value = '';
            
            // Mostrar modal
            const modal = new bootstrap.Modal(document.getElementById('modalValidarLevantamiento'));
            modal.show();
        })
        .catch(error => {
            console.error('Error:', error);
            mostrarError('Error al cargar datos del reporte');
        });
}

// Aprobar imagen
document.getElementById('btnAprobarImagen').addEventListener('click', () => {
    if (!confirm('¿Está seguro que desea APROBAR esta imagen de levantamiento?\n\nEl reporte cambiará a estado CULMINADO.')) {
        return;
    }
    
    const btn = document.getElementById('btnAprobarImagen');
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Aprobando...';
    
    fetch(`/reporte/${reporteIdValidacion}/aprobar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            id_imagen_pendiente: imagenPendienteIdActual
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarExito(data.mensaje);
            
            // Cerrar modal
            bootstrap.Modal.getInstance(document.getElementById('modalValidarLevantamiento')).hide();
            
            // Recargar tabla y dashboard
            cargarReportes();
            actualizarContadorPendientes();
        } else {
            mostrarError(data.error || 'Error al aprobar imagen');
            btn.disabled = false;
            btn.innerHTML = '<i class="bi bi-check-lg"></i> Aprobar';
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarError('Error al aprobar imagen');
        btn.disabled = false;
        btn.innerHTML = '<i class="bi bi-check-lg"></i> Aprobar';
    });
});

// Mostrar campo de motivo al hacer click en rechazar
document.getElementById('btnRechazarImagen').addEventListener('click', () => {
    const divMotivo = document.getElementById('divMotivoRechazo');
    
    if (divMotivo.style.display === 'none') {
        // Primera vez: mostrar campo de motivo
        divMotivo.style.display = 'block';
        document.getElementById('btnRechazarImagen').innerHTML = '<i class="bi bi-x-lg"></i> Confirmar Rechazo';
    } else {
        // Segunda vez: confirmar y rechazar
        rechazarImagen();
    }
});

// Rechazar imagen
function rechazarImagen() {
    if (!confirm('¿Está seguro que desea RECHAZAR esta imagen de levantamiento?\n\nEl reporte volverá a estado PENDIENTE y el supervisor deberá subir una nueva imagen.')) {
        return;
    }
    
    const btn = document.getElementById('btnRechazarImagen');
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Rechazando...';
    
    const motivoRechazo = document.getElementById('motivoRechazo').value.trim();
    
    fetch(`/reporte/${reporteIdValidacion}/rechazar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            id_imagen_pendiente: imagenPendienteIdActual,
            motivo_rechazo: motivoRechazo || null
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarExito(data.mensaje);
            
            // Cerrar modal
            bootstrap.Modal.getInstance(document.getElementById('modalValidarLevantamiento')).hide();
            
            // Recargar tabla y dashboard
            cargarReportes();
            actualizarContadorPendientes();
        } else {
            mostrarError(data.error || 'Error al rechazar imagen');
            btn.disabled = false;
            btn.innerHTML = '<i class="bi bi-x-lg"></i> Confirmar Rechazo';
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarError('Error al rechazar imagen');
        btn.disabled = false;
        btn.innerHTML = '<i class="bi bi-x-lg"></i> Confirmar Rechazo';
    });
}

// Formatear fecha
function formatearFecha(fecha) {
    if (!fecha) return 'N/A';
    const d = new Date(fecha);
    return d.toLocaleString('es-PE', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    });
}

// Actualizar contador de pendientes (para dashboard)
function actualizarContadorPendientes() {
    fetch('/reportes/pendientes-validacion')
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                const badge = document.getElementById('badgePendientesValidacion');
                if (badge) {
                    badge.textContent = data.total;
                    badge.style.display = data.total > 0 ? 'inline' : 'none';
                }
            }
        })
        .catch(error => console.error('Error al actualizar contador:', error));
}
</script>
```


#### 3.3.4 Actualización de Tabla de Reportes (Botones Condicionales)

```html
<!-- Actualización de desvios_content.html -->

<!-- Botón "Nuevo Reporte" - Solo ADMINISTRADOR -->
{% if rol == 'ADMINISTRADOR' %}
<button type="button" class="btn btn-primary" onclick="abrirModalNuevoReporte()">
    <i class="bi bi-plus-circle"></i> Nuevo Reporte
</button>
{% endif %}

<!-- Tabla de reportes con botones condicionales -->
<table class="table table-striped">
    <thead>
        <tr>
            <th>Código</th>
            <th>Fecha</th>
            <th>Descripción</th>
            <th>Ubicación</th>
            <th>Estado</th>
            <th>Acciones</th>
        </tr>
    </thead>
    <tbody>
        {% for reporte in reportes %}
        <tr>
            <td>{{ reporte.Codigo }}</td>
            <td>{{ reporte.FechaInicio }}</td>
            <td>{{ reporte.Descripcion[:50] }}...</td>
            <td>{{ reporte.Ubicacion }}</td>
            <td>
                <span class="badge 
                    {% if reporte.Estado == 'PENDIENTE' %}bg-warning
                    {% elif reporte.Estado == 'PROCESO' %}bg-info
                    {% elif reporte.Estado == 'CULMINADO' %}bg-success
                    {% endif %}">
                    {{ reporte.Estado }}
                </span>
                
                <!-- Indicador de imagen pendiente -->
                {% if reporte.tiene_imagen_pendiente %}
                <i class="bi bi-image text-info" title="Tiene imagen pendiente de validación"></i>
                {% endif %}
            </td>
            <td>
                <!-- Botón Ver Detalles - Todos -->
                <button class="btn btn-sm btn-info" onclick="verDetalleReporte({{ reporte.idRegistro }})">
                    <i class="bi bi-eye"></i>
                </button>
                
                <!-- Botón Validar - Solo ADMINISTRADOR + Estado PROCESO -->
                {% if reporte.puede_validar %}
                <button class="btn btn-sm btn-primary" 
                        onclick="abrirModalValidarLevantamiento({{ reporte.idRegistro }}, {{ reporte.idImagenPendiente }})">
                    <i class="bi bi-check-circle"></i> Validar
                </button>
                {% endif %}
                
                <!-- Botón Subir Levantamiento - Solo SUPERVISOR + Estado PENDIENTE -->
                {% if reporte.puede_subir_levantamiento %}
                <button class="btn btn-sm btn-success" 
                        onclick="abrirModalSubirLevantamiento({{ reporte.idRegistro }})">
                    <i class="bi bi-upload"></i> Subir Levantamiento
                </button>
                {% endif %}
                
                <!-- Botón Editar - Solo ADMINISTRADOR -->
                {% if reporte.puede_editar %}
                <button class="btn btn-sm btn-warning" onclick="editarReporte({{ reporte.idRegistro }})">
                    <i class="bi bi-pencil"></i>
                </button>
                {% endif %}
                
                <!-- Botón Eliminar - Solo ADMINISTRADOR -->
                {% if reporte.puede_eliminar %}
                <button class="btn btn-sm btn-danger" onclick="eliminarReporte({{ reporte.idRegistro }})">
                    <i class="bi bi-trash"></i>
                </button>
                {% endif %}
            </td>
        </tr>
        {% endfor %}
    </tbody>
</table>

<!-- Botón Exportar Excel - Solo ADMINISTRADOR -->
{% if rol == 'ADMINISTRADOR' %}
<a href="/exportar-excel?estado={{ estado_filtro }}" class="btn btn-success">
    <i class="bi bi-file-earmark-excel"></i> Exportar a Excel
</a>
{% endif %}
```

#### 3.3.5 Actualización del Dashboard (Indicador de Pendientes)

```html
<!-- Actualización de dashboard_content.html -->

<!-- Solo para ADMINISTRADOR -->
{% if session.get('rol') == 'ADMINISTRADOR' %}

<!-- Card de Reportes en Proceso (Pendientes de Validación) -->
<div class="col-md-3">
    <div class="card text-white bg-info mb-3">
        <div class="card-header">
            <i class="bi bi-hourglass-split"></i> Pendientes de Validación
        </div>
        <div class="card-body">
            <h5 class="card-title">
                <span id="totalPendientesValidacion">0</span>
                <span class="badge bg-danger" id="badgePendientesValidacion" style="display: none;">0</span>
            </h5>
            <p class="card-text">Imágenes esperando aprobación</p>
            <a href="#" onclick="filtrarPorEstado('PROCESO')" class="btn btn-light btn-sm">
                Ver Reportes
            </a>
        </div>
    </div>
</div>

<script>
// Cargar contador de pendientes al iniciar
document.addEventListener('DOMContentLoaded', () => {
    actualizarContadorPendientes();
    
    // Actualizar cada 30 segundos
    setInterval(actualizarContadorPendientes, 30000);
});

function actualizarContadorPendientes() {
    fetch('/reportes/pendientes-validacion')
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                document.getElementById('totalPendientesValidacion').textContent = data.total;
                
                const badge = document.getElementById('badgePendientesValidacion');
                if (data.total > 0) {
                    badge.textContent = data.total;
                    badge.style.display = 'inline';
                } else {
                    badge.style.display = 'none';
                }
            }
        })
        .catch(error => console.error('Error:', error));
}

function filtrarPorEstado(estado) {
    window.location.href = `/dashboard?seccion=desvios&estado=${estado}`;
}
</script>

{% endif %}
```

---

## 4. Data Models

### 4.1 Modelo de Datos Completo

```
┌─────────────────────────────────────────────────────────────┐
│                     Tbl_Registro                             │
├─────────────────────────────────────────────────────────────┤
│ idRegistro (PK)                                             │
│ Codigo                                                       │
│ FechaInicio                                                  │
│ idAreaReportante (FK)                                        │
│ FechaEjecucion                                               │
│ idUbicacion (FK)                                             │
│ Descripcion                                                  │
│ idRiesgo (FK)                                                │
│ idDescripcionTipo (FK)                                       │
│ Accion                                                       │
│ PersonalResponsable                                          │
│ idEstado (FK) ──────────────┐                               │
│ idAreaResponsable (FK)      │                               │
│ Evidencia                   │                               │
│ EvidenciaLevantamiento      │                               │
└─────────────────────────────┼───────────────────────────────┘
                              │
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Tbl_Estado                               │
├─────────────────────────────────────────────────────────────┤
│ idEstado (PK)                                               │
│ Estado (PENDIENTE / PROCESO / CULMINADO)                    │
└─────────────────────────────────────────────────────────────┘
                              ▲
                              │
                              │
┌─────────────────────────────┼───────────────────────────────┐
│              tbl_imagenes_pendientes                         │
├─────────────────────────────────────────────────────────────┤
│ idImagenPendiente (PK)                                      │
│ idRegistro (FK) ────────────┘                               │
│ RutaArchivo                                                  │
│ FechaSubida                                                  │
│ idUsuarioSubio (FK) ────────┐                               │
│ Estado (PENDIENTE/APROBADA/RECHAZADA)                       │
│ FechaValidacion             │                               │
│ idUsuarioValido (FK) ───────┼───┐                           │
│ MotivoRechazo               │   │                           │
└─────────────────────────────┼───┼───────────────────────────┘
                              │   │
                              ▼   ▼
┌─────────────────────────────────────────────────────────────┐
│                     tbl_usuario                              │
├─────────────────────────────────────────────────────────────┤
│ idUsuario (PK)                                              │
│ Dni                                                          │
│ Contrasena (MD5)                                             │
└─────────────────────────────────────────────────────────────┘
                              │
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  tbl_usuariorol                              │
├─────────────────────────────────────────────────────────────┤
│ idUsuarioRol (PK)                                           │
│ idUsuario (FK)                                              │
│ idRoles (FK) ───────────────┐                               │
└─────────────────────────────┼───────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     tbl_roles                                │
├─────────────────────────────────────────────────────────────┤
│ idRoles (PK)                                                │
│ NombreRol (ADMINISTRADOR / SUPERVISOR / VISUALIZADOR)       │
└─────────────────────────────────────────────────────────────┘
```

### 4.2 Relaciones y Cardinalidad

- **Tbl_Registro → Tbl_Estado**: N:1 (Muchos reportes, un estado)
- **Tbl_Registro → tbl_imagenes_pendientes**: 1:N (Un reporte, múltiples imágenes históricas)
- **tbl_imagenes_pendientes → tbl_usuario (Subio)**: N:1 (Muchas imágenes, un supervisor)
- **tbl_imagenes_pendientes → tbl_usuario (Valido)**: N:1 (Muchas imágenes, un admin)
- **tbl_usuario → tbl_usuariorol**: 1:1 (Un usuario, un rol)
- **tbl_usuariorol → tbl_roles**: N:1 (Muchos usuarios, un rol)

### 4.3 Estados y Transiciones

```
Estado: PENDIENTE
├─ Puede subir imagen: SUPERVISOR
├─ Transición: → PROCESO (automática al subir imagen)
└─ Acciones permitidas: Crear, Editar, Eliminar (Admin)

Estado: PROCESO
├─ Puede validar: ADMINISTRADOR
├─ Transición: → CULMINADO (aprobar) o → PENDIENTE (rechazar)
└─ Acciones permitidas: Solo validar (Admin)

Estado: CULMINADO
├─ No permite cambios de estado
└─ Acciones permitidas: Ver, Editar datos (Admin)
```


---

## 5. Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property Reflection

Después de analizar todos los criterios de aceptación, identifiqué las siguientes redundancias:

**Redundancias Identificadas:**
- US-4.1 es idéntico a US-2.7 (cambio automático a PROCESO al subir)
- US-5.1 es idéntico a US-1.5 (cambio automático a CULMINADO al aprobar)
- US-5.2 es idéntico a US-1.6 (cambio automático a PENDIENTE al rechazar)
- RN-3.1, RN-3.2, RN-3.3 repiten las transiciones de estado ya cubiertas
- US-5.4 y RN-4.3 son idénticos (eliminación de imagen rechazada)
- US-5.3 y RN-4.4 son idénticos (guardar ruta en EvidenciaLevantamiento)

**Propiedades Consolidadas:**
Las propiedades de transición de estado se consolidan en una sola propiedad de "flujo de estados" que valida todas las transiciones. Las propiedades de persistencia de archivos se consolidan en propiedades de "ubicación de archivos según estado".

### Correctness Properties

### Property 1: Transición automática PENDIENTE → PROCESO al subir imagen

*For any* reporte en estado PENDIENTE, cuando un usuario con rol SUPERVISOR sube una imagen de levantamiento válida, el sistema debe cambiar automáticamente el estado del reporte a PROCESO y crear un registro en tbl_imagenes_pendientes con estado PENDIENTE.

**Validates: Requirements US-2.7, US-4.1, RN-3.1**

### Property 2: Transición automática PROCESO → CULMINADO al aprobar

*For any* reporte en estado PROCESO con una imagen pendiente, cuando un usuario con rol ADMINISTRADOR aprueba la imagen, el sistema debe cambiar automáticamente el estado del reporte a CULMINADO, actualizar el campo EvidenciaLevantamiento con la ruta de la imagen, y marcar la imagen como APROBADA en tbl_imagenes_pendientes.

**Validates: Requirements US-1.5, US-5.1, US-5.3, RN-3.2, RN-4.4**

### Property 3: Transición automática PROCESO → PENDIENTE al rechazar

*For any* reporte en estado PROCESO con una imagen pendiente, cuando un usuario con rol ADMINISTRADOR rechaza la imagen, el sistema debe cambiar automáticamente el estado del reporte a PENDIENTE, marcar la imagen como RECHAZADA en tbl_imagenes_pendientes, y eliminar el archivo físico del servidor.

**Validates: Requirements US-1.6, US-5.2, US-5.4, RN-3.3, RN-4.3**

### Property 4: Renderizado condicional de botón "Validar" para administradores

*For any* reporte en estado PROCESO, cuando es visualizado por un usuario con rol ADMINISTRADOR, el botón "Validar" debe estar visible y habilitado; para cualquier otro rol o estado, el botón no debe renderizarse.

**Validates: Requirements US-1.2**

### Property 5: Renderizado condicional de botón "Subir Levantamiento" para supervisores

*For any* reporte en estado PENDIENTE, cuando es visualizado por un usuario con rol SUPERVISOR, el botón "Subir Levantamiento" debe estar visible y habilitado; para cualquier otro rol o estado, el botón no debe renderizarse.

**Validates: Requirements US-2.3**

### Property 6: Redirección de supervisores al login

*For any* usuario con rol SUPERVISOR, cuando inicia sesión exitosamente, el sistema debe redirigir a la ruta /dashboard?seccion=desvios en lugar de /dashboard.

**Validates: Requirements US-2.1, RN-1.2**

### Property 7: Restricción de botones de modificación para supervisores

*For any* usuario con rol SUPERVISOR, cuando visualiza la tabla de reportes, los botones de "Nuevo Reporte", "Editar" y "Eliminar" no deben renderizarse en la interfaz.

**Validates: Requirements US-2.2, US-2.9, RN-1.3**

### Property 8: Filtrado por estado retorna solo reportes del estado especificado

*For any* filtro por estado aplicado a la tabla de reportes, el sistema debe retornar únicamente reportes que coincidan exactamente con el estado especificado.

**Validates: Requirements US-3.2**

### Property 9: Control de acceso por rol

*For any* usuario sin rol ADMINISTRADOR o SUPERVISOR, el sistema debe denegar el acceso a todas las rutas protegidas y redirigir al login.

**Validates: Requirements RN-1.1**

### Property 10: Restricción de operaciones de modificación para supervisores

*For any* usuario con rol SUPERVISOR, cuando intenta realizar operaciones de crear, editar o eliminar reportes, el sistema debe retornar un error 403 (Forbidden) y no ejecutar la operación.

**Validates: Requirements RN-1.3**

### Property 11: Validación de estado PENDIENTE para subir imagen

*For any* intento de subir imagen de levantamiento, si el estado del reporte no es PENDIENTE, el stored procedure debe ejecutar ROLLBACK y retornar un mensaje de error indicando el estado actual.

**Validates: Requirements RN-2.1**

### Property 12: Validación de estado PROCESO para validar imagen

*For any* intento de aprobar o rechazar imagen de levantamiento, si el estado del reporte no es PROCESO, el stored procedure debe ejecutar ROLLBACK y retornar un mensaje de error indicando el estado actual.

**Validates: Requirements RN-2.2**

### Property 13: Unicidad de imagen pendiente por reporte

*For any* reporte, debe existir como máximo una imagen con estado PENDIENTE en tbl_imagenes_pendientes; si se intenta subir una segunda imagen sin validar la primera, el sistema debe rechazar la operación.

**Validates: Requirements RN-2.3**

### Property 14: Permitir nueva subida después de rechazo

*For any* reporte que vuelve a estado PENDIENTE después de un rechazo, el sistema debe permitir que un SUPERVISOR suba una nueva imagen de levantamiento.

**Validates: Requirements RN-2.4**

### Property 15: Ubicación de archivos según estado (temporal)

*For any* imagen subida por un SUPERVISOR, el archivo debe guardarse en la carpeta static/uploads/temp/ hasta que sea aprobada o rechazada.

**Validates: Requirements RN-4.1**

### Property 16: Movimiento de archivos al aprobar

*For any* imagen aprobada por un ADMINISTRADOR, el archivo debe moverse de static/uploads/temp/ a static/uploads/ y la ruta actualizada debe guardarse en el campo EvidenciaLevantamiento.

**Validates: Requirements RN-4.2**

### Property 17: Atomicidad de operaciones en stored procedures

*For any* operación de subir, aprobar o rechazar imagen, si ocurre un error en cualquier paso del stored procedure, el sistema debe ejecutar ROLLBACK y no debe persistir ningún cambio parcial en la base de datos.

**Validates: Requirements (Principio de diseño: Atomicidad)**

### Property 18: Datos completos en response de stored procedures

*For any* llamada exitosa a un stored procedure de validación (subir/aprobar/rechazar), el response debe incluir todos los datos actualizados del reporte, permisos del usuario, y datos de la imagen pendiente en un solo result set.

**Validates: Requirements (Principio de diseño: Optimización para baja conectividad)**

---

## 6. Error Handling

### 6.1 Categorías de Errores

#### 6.1.1 Errores de Autenticación y Autorización

**Error:** Usuario no autenticado
- **Código HTTP:** 401 Unauthorized
- **Respuesta JSON:** `{"error": "No autenticado", "redirect": "/login"}`
- **Acción:** Redirigir a página de login

**Error:** Usuario sin permisos suficientes
- **Código HTTP:** 403 Forbidden
- **Respuesta JSON:** `{"error": "No tienes permisos para realizar esta acción", "required_roles": ["ADMINISTRADOR"], "your_role": "SUPERVISOR"}`
- **Acción:** Mostrar mensaje de error, no ejecutar operación

**Error:** Rol no válido
- **Código HTTP:** 403 Forbidden
- **Respuesta JSON:** `{"error": "Rol no reconocido"}`
- **Acción:** Cerrar sesión y redirigir a login

#### 6.1.2 Errores de Validación de Estado

**Error:** Reporte no en estado PENDIENTE al subir imagen
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "El reporte debe estar en estado PENDIENTE. Estado actual: PROCESO"}`
- **Acción:** Mostrar mensaje al usuario, no ejecutar operación
- **Stored Procedure:** ROLLBACK de transacción

**Error:** Reporte no en estado PROCESO al validar imagen
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "El reporte debe estar en estado PROCESO. Estado actual: PENDIENTE"}`
- **Acción:** Mostrar mensaje al usuario, no ejecutar operación
- **Stored Procedure:** ROLLBACK de transacción

**Error:** Imagen ya validada
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "La imagen ya fue validada. Estado: APROBADA"}`
- **Acción:** Mostrar mensaje al usuario, cerrar modal
- **Stored Procedure:** ROLLBACK de transacción

#### 6.1.3 Errores de Validación de Archivos

**Error:** Formato de imagen no permitido
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "Formato no permitido. Use JPG, JPEG o PNG"}`
- **Acción:** Mostrar mensaje en modal, permitir seleccionar otro archivo
- **Frontend:** Validación antes de enviar

**Error:** Imagen muy grande (>5MB)
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "La imagen es muy grande. Tamaño máximo: 5MB"}`
- **Acción:** Mostrar mensaje en modal, permitir seleccionar otro archivo
- **Frontend:** Validación antes de enviar

**Error:** No se proporcionó archivo
- **Código HTTP:** 400 Bad Request
- **Respuesta JSON:** `{"success": false, "error": "No se proporcionó ninguna imagen"}`
- **Acción:** Mostrar mensaje al usuario

**Error:** Error al guardar archivo físico
- **Código HTTP:** 500 Internal Server Error
- **Respuesta JSON:** `{"success": false, "error": "Error al guardar la imagen"}`
- **Acción:** Mostrar mensaje al usuario, eliminar archivo parcial si existe
- **Backend:** Limpiar archivos temporales

#### 6.1.4 Errores de Base de Datos

**Error:** Reporte no encontrado
- **Código HTTP:** 404 Not Found
- **Respuesta JSON:** `{"success": false, "error": "Reporte no encontrado"}`
- **Acción:** Mostrar mensaje al usuario, cerrar modal
- **Stored Procedure:** ROLLBACK de transacción

**Error:** Imagen pendiente no encontrada
- **Código HTTP:** 404 Not Found
- **Respuesta JSON:** `{"success": false, "error": "Imagen pendiente no encontrada"}`
- **Acción:** Mostrar mensaje al usuario, cerrar modal
- **Stored Procedure:** ROLLBACK de transacción

**Error:** Error SQL genérico
- **Código HTTP:** 500 Internal Server Error
- **Respuesta JSON:** `{"success": false, "error": "Error al procesar la solicitud"}`
- **Acción:** Mostrar mensaje genérico al usuario, registrar error en logs
- **Stored Procedure:** ROLLBACK de transacción via EXIT HANDLER

**Error:** Conexión a base de datos perdida
- **Código HTTP:** 500 Internal Server Error
- **Respuesta JSON:** `{"success": false, "error": "Error de conexión a la base de datos"}`
- **Acción:** Mostrar mensaje al usuario, sugerir reintentar
- **Backend:** Intentar reconectar automáticamente

#### 6.1.5 Errores de Sistema de Archivos

**Error:** No se puede mover archivo (aprobar)
- **Código HTTP:** 500 Internal Server Error
- **Respuesta JSON:** `{"success": false, "error": "Error al mover archivo de imagen"}`
- **Acción:** Registrar en logs, no fallar la operación (archivo ya está guardado)
- **Backend:** Continuar con la operación, el archivo queda en temp/

**Error:** No se puede eliminar archivo (rechazar)
- **Código HTTP:** 200 OK (operación exitosa en BD)
- **Respuesta JSON:** `{"success": true, "mensaje": "Imagen rechazada", "warning": "No se pudo eliminar archivo físico"}`
- **Acción:** Registrar en logs, continuar con la operación
- **Backend:** Marcar archivo para limpieza posterior

**Error:** Carpeta de uploads no existe
- **Código HTTP:** 500 Internal Server Error
- **Respuesta JSON:** `{"success": false, "error": "Error de configuración del servidor"}`
- **Acción:** Crear carpeta automáticamente si es posible
- **Backend:** `os.makedirs(upload_path, exist_ok=True)`

### 6.2 Manejo de Errores en Stored Procedures

Todos los stored procedures implementan el siguiente patrón:

```sql
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
    ROLLBACK;
    SET p_success = FALSE;
    SET p_mensaje = 'Error al [operación]';
END;

START TRANSACTION;
-- Operaciones...
COMMIT;
```

**Ventajas:**
- Garantiza atomicidad (todo o nada)
- Rollback automático en caso de error
- Mensaje de error consistente
- No deja datos en estado inconsistente

### 6.3 Manejo de Errores en Frontend

**Patrón de manejo:**

```javascript
fetch('/ruta')
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarExito(data.mensaje);
            // Actualizar UI
        } else {
            mostrarError(data.error || 'Error desconocido');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarError('Error de conexión. Intente nuevamente.');
    });
```

**Funciones de feedback:**

```javascript
function mostrarExito(mensaje) {
    // Toast o alert de éxito
    Swal.fire({
        icon: 'success',
        title: 'Éxito',
        text: mensaje,
        timer: 3000
    });
}

function mostrarError(mensaje) {
    // Toast o alert de error
    Swal.fire({
        icon: 'error',
        title: 'Error',
        text: mensaje
    });
}
```

### 6.4 Logging y Auditoría

**Eventos a registrar:**
- Inicio de sesión exitoso/fallido
- Subida de imagen (usuario, reporte, timestamp)
- Aprobación de imagen (admin, reporte, timestamp)
- Rechazo de imagen (admin, reporte, motivo, timestamp)
- Errores de validación
- Errores de sistema

**Formato de log:**

```python
import logging

logging.basicConfig(
    filename='app.log',
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)

# Ejemplo de uso
logging.info(f"Usuario {dni} subió imagen para reporte {id_reporte}")
logging.error(f"Error al aprobar imagen {id_imagen}: {str(e)}")
```


---

## 7. Testing Strategy

### 7.1 Dual Testing Approach

Este sistema requiere tanto **unit tests** como **property-based tests** para garantizar correctness completa:

- **Unit tests**: Verifican ejemplos específicos, casos edge, y puntos de integración
- **Property tests**: Verifican propiedades universales a través de múltiples inputs generados

Ambos tipos de tests son complementarios y necesarios:
- Unit tests capturan bugs concretos y casos específicos
- Property tests verifican correctness general y descubren casos edge inesperados

### 7.2 Property-Based Testing

#### 7.2.1 Librería Recomendada

**Python:** `hypothesis`

```bash
pip install hypothesis
```

**Configuración:**

```python
from hypothesis import given, settings, strategies as st

# Configuración global
settings.register_profile("default", max_examples=100, deadline=None)
settings.load_profile("default")
```

#### 7.2.2 Generadores de Datos

```python
import hypothesis.strategies as st
from datetime import datetime, timedelta

# Generador de DNI válido (8 dígitos)
@st.composite
def dni_valido(draw):
    return str(draw(st.integers(min_value=10000000, max_value=99999999)))

# Generador de reportes
@st.composite
def reporte_valido(draw):
    return {
        'FechaInicio': draw(st.dates(
            min_value=datetime(2024, 1, 1).date(),
            max_value=datetime.now().date()
        )),
        'idAreaReportante': draw(st.integers(min_value=1, max_value=10)),
        'FechaEjecucion': draw(st.dates(
            min_value=datetime(2024, 1, 1).date(),
            max_value=datetime.now().date()
        )),
        'idUbicacion': draw(st.integers(min_value=1, max_value=20)),
        'Descripcion': draw(st.text(min_size=10, max_size=200)),
        'idRiesgo': draw(st.integers(min_value=1, max_value=3)),
        'idDescripcionTipo': draw(st.integers(min_value=1, max_value=15)),
        'Accion': draw(st.text(min_size=10, max_size=200)),
        'PersonalResponsable': draw(st.text(min_size=5, max_size=100)),
        'idEstado': draw(st.integers(min_value=1, max_value=3)),
        'idAreaResponsable': draw(st.integers(min_value=1, max_value=10)),
        'Evidencia': None,
        'EvidenciaLevantamiento': None
    }

# Generador de estados
estados = st.sampled_from(['PENDIENTE', 'PROCESO', 'CULMINADO'])

# Generador de roles
roles = st.sampled_from(['ADMINISTRADOR', 'SUPERVISOR'])

# Generador de rutas de archivo
@st.composite
def ruta_archivo(draw, subfolder='temp'):
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    filename = draw(st.text(alphabet=st.characters(whitelist_categories=('Lu', 'Ll', 'Nd')), min_size=5, max_size=20))
    extension = draw(st.sampled_from(['jpg', 'jpeg', 'png']))
    return f"static/uploads/{subfolder}/levantamiento_{timestamp}_{filename}.{extension}"
```

#### 7.2.3 Property Tests

**Feature: control-acceso-roles, Property 1: Transición PENDIENTE → PROCESO**

```python
from hypothesis import given, settings
import hypothesis.strategies as st
from models.imagen_pendiente import ImagenPendienteModel
from models.registro import RegistroModel

@given(
    reporte=reporte_valido(),
    ruta=ruta_archivo(),
    id_usuario=st.integers(min_value=1, max_value=100)
)
@settings(max_examples=100)
def test_property_1_transicion_pendiente_a_proceso(reporte, ruta, id_usuario):
    """
    Feature: control-acceso-roles, Property 1: Transición automática PENDIENTE → PROCESO al subir imagen
    
    For any reporte en estado PENDIENTE, cuando un SUPERVISOR sube una imagen,
    el estado debe cambiar automáticamente a PROCESO.
    """
    # Arrange: Crear reporte en estado PENDIENTE
    reporte['idEstado'] = obtener_id_estado('PENDIENTE')
    id_reporte = RegistroModel.create(reporte)
    
    # Act: Subir imagen
    resultado = ImagenPendienteModel.subir_imagen(
        id_registro=id_reporte,
        ruta_archivo=ruta,
        id_usuario_subio=id_usuario
    )
    
    # Assert: Verificar transición de estado
    assert resultado['success'] == True
    assert resultado['reporte']['Estado'] == 'PROCESO'
    
    # Assert: Verificar creación de imagen pendiente
    reporte_actualizado = RegistroModel.get_by_id(id_reporte)
    assert reporte_actualizado['Estado'] == 'PROCESO'
    
    # Cleanup
    RegistroModel.delete(id_reporte)
```

**Feature: control-acceso-roles, Property 2: Transición PROCESO → CULMINADO**

```python
@given(
    reporte=reporte_valido(),
    ruta=ruta_archivo(),
    id_usuario_subio=st.integers(min_value=1, max_value=100),
    id_usuario_admin=st.integers(min_value=1, max_value=100)
)
@settings(max_examples=100)
def test_property_2_transicion_proceso_a_culminado(reporte, ruta, id_usuario_subio, id_usuario_admin):
    """
    Feature: control-acceso-roles, Property 2: Transición automática PROCESO → CULMINADO al aprobar
    
    For any reporte en PROCESO con imagen pendiente, cuando un ADMINISTRADOR aprueba,
    el estado debe cambiar a CULMINADO y guardar la ruta en EvidenciaLevantamiento.
    """
    # Arrange: Crear reporte en PENDIENTE y subir imagen
    reporte['idEstado'] = obtener_id_estado('PENDIENTE')
    id_reporte = RegistroModel.create(reporte)
    
    resultado_subida = ImagenPendienteModel.subir_imagen(
        id_registro=id_reporte,
        ruta_archivo=ruta,
        id_usuario_subio=id_usuario_subio
    )
    
    id_imagen_pendiente = resultado_subida['reporte']['idImagenPendiente']
    
    # Act: Aprobar imagen
    resultado = ImagenPendienteModel.aprobar_imagen(
        id_imagen_pendiente=id_imagen_pendiente,
        id_usuario_valido=id_usuario_admin
    )
    
    # Assert: Verificar transición de estado
    assert resultado['success'] == True
    assert resultado['reporte']['Estado'] == 'CULMINADO'
    
    # Assert: Verificar que la ruta se guardó en EvidenciaLevantamiento
    reporte_actualizado = RegistroModel.get_by_id(id_reporte)
    assert reporte_actualizado['EvidenciaLevantamiento'] == ruta
    
    # Cleanup
    RegistroModel.delete(id_reporte)
```

**Feature: control-acceso-roles, Property 11: Validación de estado PENDIENTE**

```python
@given(
    reporte=reporte_valido(),
    estado_inicial=st.sampled_from(['PROCESO', 'CULMINADO']),
    ruta=ruta_archivo(),
    id_usuario=st.integers(min_value=1, max_value=100)
)
@settings(max_examples=100)
def test_property_11_validacion_estado_pendiente(reporte, estado_inicial, ruta, id_usuario):
    """
    Feature: control-acceso-roles, Property 11: Validación de estado PENDIENTE para subir imagen
    
    For any intento de subir imagen, si el estado no es PENDIENTE,
    el SP debe ejecutar ROLLBACK y retornar error.
    """
    # Arrange: Crear reporte en estado NO PENDIENTE
    reporte['idEstado'] = obtener_id_estado(estado_inicial)
    id_reporte = RegistroModel.create(reporte)
    
    # Act: Intentar subir imagen
    resultado = ImagenPendienteModel.subir_imagen(
        id_registro=id_reporte,
        ruta_archivo=ruta,
        id_usuario_subio=id_usuario
    )
    
    # Assert: Verificar que falló
    assert resultado['success'] == False
    assert 'PENDIENTE' in resultado['mensaje']
    
    # Assert: Verificar que el estado no cambió
    reporte_actualizado = RegistroModel.get_by_id(id_reporte)
    assert reporte_actualizado['Estado'] == estado_inicial
    
    # Cleanup
    RegistroModel.delete(id_reporte)
```

**Feature: control-acceso-roles, Property 17: Atomicidad de operaciones**

```python
@given(
    reporte=reporte_valido(),
    ruta_invalida=st.text(min_size=1, max_size=10),  # Ruta que causará error
    id_usuario=st.integers(min_value=1, max_value=100)
)
@settings(max_examples=100)
def test_property_17_atomicidad_operaciones(reporte, ruta_invalida, id_usuario):
    """
    Feature: control-acceso-roles, Property 17: Atomicidad de operaciones en stored procedures
    
    For any operación que falla, el SP debe ejecutar ROLLBACK y no persistir cambios parciales.
    """
    # Arrange: Crear reporte en PENDIENTE
    reporte['idEstado'] = obtener_id_estado('PENDIENTE')
    id_reporte = RegistroModel.create(reporte)
    
    estado_inicial = RegistroModel.get_by_id(id_reporte)['Estado']
    
    # Act: Intentar operación que fallará (simular error)
    # Nota: Esto requiere inyectar un error en el SP o usar mock
    try:
        resultado = ImagenPendienteModel.subir_imagen(
            id_registro=id_reporte,
            ruta_archivo=ruta_invalida,
            id_usuario_subio=id_usuario
        )
    except Exception:
        pass
    
    # Assert: Verificar que el estado no cambió (ROLLBACK exitoso)
    reporte_final = RegistroModel.get_by_id(id_reporte)
    assert reporte_final['Estado'] == estado_inicial
    
    # Assert: Verificar que no se creó imagen pendiente
    # (requiere query a tbl_imagenes_pendientes)
    
    # Cleanup
    RegistroModel.delete(id_reporte)
```

### 7.3 Unit Testing

#### 7.3.1 Tests de Autenticación y Autorización

```python
import pytest
from app import app
from models.usuario import UsuarioModel

class TestAutenticacionAutorizacion:
    
    def setup_method(self):
        self.client = app.test_client()
        self.client.testing = True
    
    def test_login_supervisor_redirige_a_desvios(self):
        """US-2.1: Supervisor debe ser redirigido a tabla de reportes"""
        response = self.client.post('/login', data={
            'usuario': '12345678',  # DNI de supervisor
            'contraseña': 'password123'
        }, follow_redirects=False)
        
        assert response.status_code == 302
        assert '/dashboard?seccion=desvios' in response.location
    
    def test_login_admin_redirige_a_dashboard(self):
        """Admin debe ser redirigido al dashboard principal"""
        response = self.client.post('/login', data={
            'usuario': '87654321',  # DNI de admin
            'contraseña': 'admin123'
        }, follow_redirects=False)
        
        assert response.status_code == 302
        assert response.location.endswith('/dashboard')
    
    def test_supervisor_no_puede_crear_reporte(self):
        """US-2.9, RN-1.3: Supervisor no puede crear reportes"""
        # Login como supervisor
        self.client.post('/login', data={
            'usuario': '12345678',
            'contraseña': 'password123'
        })
        
        # Intentar crear reporte
        response = self.client.post('/desvios-ambientales', data={
            'fecha': '2024-01-01',
            'area_reportante': 1,
            # ... otros campos
        })
        
        assert response.status_code == 403
        json_data = response.get_json()
        assert 'permisos' in json_data['error'].lower()
    
    def test_usuario_sin_rol_no_puede_acceder(self):
        """RN-1.1: Solo ADMINISTRADOR y SUPERVISOR pueden acceder"""
        # Intentar acceder sin login
        response = self.client.get('/desvios-ambientales')
        
        assert response.status_code == 302
        assert '/login' in response.location
```

#### 7.3.2 Tests de Validación de Estado

```python
class TestValidacionEstado:
    
    def test_no_puede_subir_imagen_en_estado_proceso(self):
        """RN-2.1: Solo se puede subir imagen si estado es PENDIENTE"""
        # Arrange: Crear reporte en PROCESO
        id_reporte = crear_reporte_test(estado='PROCESO')
        
        # Act: Intentar subir imagen
        with open('test_image.jpg', 'rb') as img:
            response = self.client.post(
                f'/reporte/{id_reporte}/subir-levantamiento',
                data={'imagen': img}
            )
        
        # Assert
        assert response.status_code == 400
        json_data = response.get_json()
        assert json_data['success'] == False
        assert 'PENDIENTE' in json_data['error']
    
    def test_no_puede_validar_imagen_en_estado_pendiente(self):
        """RN-2.2: Solo se puede validar si estado es PROCESO"""
        # Arrange: Crear reporte en PENDIENTE
        id_reporte = crear_reporte_test(estado='PENDIENTE')
        
        # Act: Intentar aprobar (sin imagen pendiente)
        response = self.client.post(
            f'/reporte/{id_reporte}/aprobar-levantamiento',
            json={'id_imagen_pendiente': 999}
        )
        
        # Assert
        assert response.status_code == 400
        json_data = response.get_json()
        assert json_data['success'] == False
```

#### 7.3.3 Tests de Manejo de Archivos

```python
class TestManejoArchivos:
    
    def test_imagen_se_guarda_en_carpeta_temp(self):
        """RN-4.1: Imágenes pendientes se guardan en temp/"""
        # Arrange
        id_reporte = crear_reporte_test(estado='PENDIENTE')
        
        # Act: Subir imagen
        with open('test_image.jpg', 'rb') as img:
            response = self.client.post(
                f'/reporte/{id_reporte}/subir-levantamiento',
                data={'imagen': img}
            )
        
        # Assert
        json_data = response.get_json()
        assert json_data['success'] == True
        ruta = json_data['reporte']['ImagenPendienteRuta']
        assert 'temp/' in ruta
        assert os.path.exists(ruta)
    
    def test_imagen_se_mueve_al_aprobar(self):
        """RN-4.2: Imágenes aprobadas se mueven a uploads/"""
        # Arrange: Crear reporte y subir imagen
        id_reporte, id_imagen = crear_reporte_con_imagen_test()
        ruta_temp = obtener_ruta_imagen(id_imagen)
        
        # Act: Aprobar imagen
        response = self.client.post(
            f'/reporte/{id_reporte}/aprobar-levantamiento',
            json={'id_imagen_pendiente': id_imagen}
        )
        
        # Assert
        json_data = response.get_json()
        assert json_data['success'] == True
        
        ruta_final = json_data['reporte']['EvidenciaLevantamiento']
        assert 'temp/' not in ruta_final
        assert os.path.exists(ruta_final)
        assert not os.path.exists(ruta_temp)
    
    def test_imagen_se_elimina_al_rechazar(self):
        """US-5.4, RN-4.3: Imágenes rechazadas se eliminan"""
        # Arrange: Crear reporte y subir imagen
        id_reporte, id_imagen = crear_reporte_con_imagen_test()
        ruta_temp = obtener_ruta_imagen(id_imagen)
        
        # Act: Rechazar imagen
        response = self.client.post(
            f'/reporte/{id_reporte}/rechazar-levantamiento',
            json={
                'id_imagen_pendiente': id_imagen,
                'motivo_rechazo': 'Imagen borrosa'
            }
        )
        
        # Assert
        json_data = response.get_json()
        assert json_data['success'] == True
        assert not os.path.exists(ruta_temp)
```

#### 7.3.4 Tests de Integración con Stored Procedures

```python
class TestStoredProcedures:
    
    def test_sp_subir_imagen_retorna_datos_completos(self):
        """Property 18: SP retorna datos completos en un solo result set"""
        # Arrange
        id_reporte = crear_reporte_test(estado='PENDIENTE')
        ruta = 'static/uploads/temp/test.jpg'
        id_usuario = 1
        
        # Act
        resultado = ImagenPendienteModel.subir_imagen(
            id_registro=id_reporte,
            ruta_archivo=ruta,
            id_usuario_subio=id_usuario
        )
        
        # Assert: Verificar que retorna todos los datos necesarios
        assert 'success' in resultado
        assert 'mensaje' in resultado
        assert 'reporte' in resultado
        
        reporte = resultado['reporte']
        assert 'idRegistro' in reporte
        assert 'Codigo' in reporte
        assert 'Estado' in reporte
        assert 'ImagenPendienteRuta' in reporte
        assert 'UsuarioSubioDni' in reporte
    
    def test_sp_rollback_en_error(self):
        """Property 17: SP ejecuta ROLLBACK en caso de error"""
        # Arrange: Crear reporte en estado incorrecto
        id_reporte = crear_reporte_test(estado='CULMINADO')
        estado_inicial = obtener_estado_reporte(id_reporte)
        
        # Act: Intentar subir imagen (debe fallar)
        resultado = ImagenPendienteModel.subir_imagen(
            id_registro=id_reporte,
            ruta_archivo='test.jpg',
            id_usuario_subio=1
        )
        
        # Assert: Verificar que el estado no cambió
        assert resultado['success'] == False
        estado_final = obtener_estado_reporte(id_reporte)
        assert estado_final == estado_inicial
```

### 7.4 Tests de UI (Opcional)

```python
from selenium import webdriver
from selenium.webdriver.common.by import By

class TestUICondicional:
    
    def test_supervisor_no_ve_boton_nuevo_reporte(self):
        """US-2.2: Supervisor no ve botón de nuevo reporte"""
        # Login como supervisor
        driver = webdriver.Chrome()
        driver.get('http://localhost:5000/login')
        # ... login ...
        
        # Navegar a tabla de reportes
        driver.get('http://localhost:5000/dashboard?seccion=desvios')
        
        # Assert: Botón no debe existir
        botones = driver.find_elements(By.XPATH, "//button[contains(text(), 'Nuevo Reporte')]")
        assert len(botones) == 0
    
    def test_admin_ve_boton_validar_en_proceso(self):
        """US-1.2: Admin ve botón Validar en reportes PROCESO"""
        # Login como admin
        # ... login ...
        
        # Navegar a tabla con filtro PROCESO
        driver.get('http://localhost:5000/dashboard?seccion=desvios&estado=PROCESO')
        
        # Assert: Botón debe existir
        botones = driver.find_elements(By.XPATH, "//button[contains(text(), 'Validar')]")
        assert len(botones) > 0
```

### 7.5 Configuración de Tests

**pytest.ini:**

```ini
[pytest]
testpaths = tests
python_files = test_*.py
python_classes = Test*
python_functions = test_*
addopts = -v --tb=short --strict-markers
markers =
    unit: Unit tests
    property: Property-based tests
    integration: Integration tests
    ui: UI tests (require Selenium)
```

**Ejecutar tests:**

```bash
# Todos los tests
pytest

# Solo unit tests
pytest -m unit

# Solo property tests
pytest -m property

# Con coverage
pytest --cov=models --cov=app --cov-report=html
```

### 7.6 Métricas de Cobertura

**Objetivos:**
- Cobertura de código: >80%
- Cobertura de stored procedures: 100% (todos los SPs deben tener tests)
- Cobertura de propiedades: 100% (todas las 18 propiedades deben tener tests)
- Cobertura de rutas críticas: 100% (subir, aprobar, rechazar)

---

**Documento completado por:** Kiro AI  
**Fecha:** 2026-03-05  
**Versión:** 1.0  
**Estado:** Ready for Implementation

