# Instrucciones para Corregir el Sistema de Notificaciones

## 📋 Resumen del Problema

El sistema de notificaciones (campana en el header) no funciona porque:
1. La tabla `tbl_notificaciones` no existe en la base de datos
2. El código de la aplicación ya está correctamente implementado
3. Solo falta aplicar la migración SQL

## ✅ Solución: Aplicar Migración

### Paso 1: Aplicar la Migración Completa

Ejecuta este script en MySQL Workbench:

```
database/scripts/APLICAR_MIGRACION_NOTIFICACIONES.sql
```

Este script:
- ✅ Crea la tabla `tbl_notificaciones` con la estructura correcta
- ✅ Crea notificaciones de prueba para ADMINISTRADOR y SUPERVISOR
- ✅ Verifica que todo se creó correctamente

### Paso 2: Verificar que Funciona

Ejecuta este script para verificar:

```
database/scripts/VERIFICAR_SISTEMA_NOTIFICACIONES.sql
```

Deberías ver:
- ✅ Tabla existe
- ✅ Estructura correcta (8 campos)
- ✅ Notificaciones de prueba creadas
- ✅ Queries del endpoint funcionan

### Paso 3: Probar en la Aplicación

1. **Reinicia el servidor Flask** (si está corriendo)
2. **Haz login como ADMINISTRADOR** (DNI: 12345678)
3. **Verifica la campana** en el header - deberías ver:
   - Badge rojo con número de notificaciones
   - Al hacer clic, dropdown con lista de notificaciones
4. **Haz login como SUPERVISOR** (DNI: 87654321)
5. **Verifica la campana** - deberías ver notificaciones de rechazo

## 🧪 Scripts Disponibles

### Crear Notificaciones de Prueba
```sql
database/scripts/CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql
```

### Limpiar Notificaciones
```sql
database/scripts/LIMPIAR_NOTIFICACIONES.sql
```

### Verificar Sistema Completo
```sql
database/scripts/VERIFICAR_SISTEMA_NOTIFICACIONES.sql
```

## 🔍 Cómo Funciona el Sistema

### Cuando un SUPERVISOR sube imágenes:
1. Las imágenes se guardan en `tbl_imagenes_pendientes`
2. Se crea una notificación tipo `IMAGEN_SUBIDA` para TODOS los ADMINISTRADORES
3. Los administradores ven la campana con badge rojo

### Cuando un ADMINISTRADOR rechaza imágenes:
1. Las imágenes se eliminan de `tbl_imagenes_pendientes`
2. El motivo se guarda en `tbl_historial_rechazos`
3. Se crea una notificación tipo `IMAGEN_RECHAZADA` para TODOS los SUPERVISORES
4. Los supervisores ven la campana con badge rojo

### Cuando un usuario hace clic en la campana:
1. Se abre el dropdown con la lista de notificaciones
2. Muestra: tipo, mensaje, fecha, código del reporte
3. Al hacer clic en "Marcar todas como vistas", se actualiza el campo `Visto = 1`

## 📊 Estructura de la Tabla

```sql
CREATE TABLE tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL,           -- Usuario que recibe la notificación
    Tipo VARCHAR(50) NOT NULL,               -- 'IMAGEN_SUBIDA', 'IMAGEN_RECHAZADA'
    idRegistro INT NOT NULL,                 -- Reporte relacionado
    Mensaje TEXT NOT NULL,                   -- Mensaje descriptivo
    FechaCreacion DATETIME DEFAULT NOW(),    -- Cuándo se creó
    Visto TINYINT DEFAULT 0,                 -- 0 = No vista, 1 = Vista
    FechaVisto DATETIME NULL,                -- Cuándo se marcó como vista
    
    FOREIGN KEY (idUsuarioDestino) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE
);
```

## 🐛 Solución de Problemas

### Error: "Table doesn't exist"
- **Causa**: No se aplicó la migración
- **Solución**: Ejecuta `APLICAR_MIGRACION_NOTIFICACIONES.sql`

### Error: "Unknown column 'Rol'"
- **Causa**: Intentar acceder a columna `Rol` directamente en `tbl_usuario`
- **Solución**: El código ya está corregido, usa JOIN con `tbl_usuariorol` y `tbl_roles`

### Error: "Safe update mode"
- **Causa**: MySQL Workbench tiene modo seguro activado
- **Solución**: Los scripts ya incluyen `SET SQL_SAFE_UPDATES = 0/1`

### No aparecen notificaciones en la campana
1. Verifica que la tabla existe: `SHOW TABLES LIKE 'tbl_notificaciones'`
2. Verifica que hay notificaciones: `SELECT COUNT(*) FROM tbl_notificaciones WHERE Visto = 0`
3. Verifica el endpoint: Abre DevTools → Network → busca `/api/notificaciones`
4. Verifica la consola del navegador por errores JavaScript

### El badge no se actualiza
- El sistema hace polling cada 30 segundos
- Espera hasta 30 segundos o recarga la página
- Verifica que el JavaScript no tiene errores en la consola

## ✨ Características del Sistema

- ✅ Notificaciones en tiempo real (polling cada 30 segundos)
- ✅ Badge contador animado
- ✅ Dropdown con lista de notificaciones
- ✅ Click en notificación abre modal correspondiente
- ✅ Marcar todas como vistas
- ✅ Sonido de notificación (opcional)
- ✅ Notificaciones específicas por rol (ADMINISTRADOR vs SUPERVISOR)
- ✅ Historial completo de notificaciones

## 📝 Notas Importantes

1. **No se necesitan cambios en el código** - El código de `app.py` y `base.html` ya está correctamente implementado
2. **Solo falta la tabla** - La migración crea la tabla con la estructura correcta
3. **Las notificaciones se crean automáticamente** - Cuando se suben o rechazan imágenes
4. **El sistema es robusto** - Si falla crear notificaciones, no afecta la operación principal

## 🎯 Próximos Pasos

Después de aplicar la migración:
1. ✅ Prueba subir imágenes como SUPERVISOR
2. ✅ Verifica que el ADMINISTRADOR recibe notificación
3. ✅ Prueba rechazar imágenes como ADMINISTRADOR
4. ✅ Verifica que el SUPERVISOR recibe notificación
5. ✅ Prueba marcar notificaciones como vistas
6. ✅ Verifica que el badge se actualiza correctamente
