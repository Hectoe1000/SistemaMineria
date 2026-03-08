# Resumen: Corrección del Sistema de Notificaciones

## 🎯 Objetivo
Hacer funcionar el sistema de notificaciones (campana en el header) que actualmente falla con error 500.

## 🔍 Diagnóstico

### Problema Identificado
- ❌ La tabla `tbl_notificaciones` NO existe en la base de datos
- ✅ El código de la aplicación YA está correctamente implementado
- ✅ El frontend (JavaScript) YA está correctamente implementado
- ✅ Solo falta aplicar la migración SQL

### Evidencia del Bug
```
Error Code: 1146
Table 'sistema_reportes.tbl_notificaciones' doesn't exist
```

## ✅ Solución Preparada

### 1. Script Principal de Migración
**Archivo**: `database/scripts/APLICAR_MIGRACION_NOTIFICACIONES.sql`

**Qué hace**:
- Elimina tabla si existe (para empezar limpio)
- Crea tabla `tbl_notificaciones` con estructura correcta
- Crea notificaciones de prueba para ADMINISTRADOR y SUPERVISOR
- Verifica que todo se creó correctamente

**Cómo ejecutar**:
1. Abrir MySQL Workbench
2. Conectar a la base de datos `sistema_reportes`
3. Abrir el archivo `database/scripts/APLICAR_MIGRACION_NOTIFICACIONES.sql`
4. Ejecutar todo el script (Ctrl+Shift+Enter)
5. Verificar que aparece: "✅ MIGRACIÓN COMPLETADA"

### 2. Script de Verificación
**Archivo**: `database/scripts/VERIFICAR_SISTEMA_NOTIFICACIONES.sql`

**Qué hace**:
- Verifica que la tabla existe
- Muestra la estructura de la tabla
- Lista usuarios y roles
- Muestra notificaciones existentes
- Prueba las queries del endpoint
- Verifica foreign keys e índices

**Cómo ejecutar**:
1. Después de aplicar la migración
2. Ejecutar este script en MySQL Workbench
3. Revisar los resultados de cada sección

### 3. Scripts Auxiliares

**Crear notificaciones de prueba**:
```
database/scripts/CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql
```

**Limpiar notificaciones**:
```
database/scripts/LIMPIAR_NOTIFICACIONES.sql
```

## 📋 Pasos para Aplicar la Corrección

### Paso 1: Aplicar Migración (5 minutos)
```sql
-- Ejecutar en MySQL Workbench
database/scripts/APLICAR_MIGRACION_NOTIFICACIONES.sql
```

### Paso 2: Verificar (2 minutos)
```sql
-- Ejecutar en MySQL Workbench
database/scripts/VERIFICAR_SISTEMA_NOTIFICACIONES.sql
```

### Paso 3: Reiniciar Servidor Flask
```bash
# Detener el servidor (Ctrl+C)
# Iniciar nuevamente
python app.py
```

### Paso 4: Probar en la Aplicación (5 minutos)

**Como ADMINISTRADOR** (DNI: 12345678):
1. Login
2. Verificar campana en header
3. Debería ver badge rojo con número
4. Hacer clic → ver dropdown con notificaciones
5. Hacer clic en "Marcar todas como vistas"

**Como SUPERVISOR** (DNI: 87654321):
1. Login
2. Verificar campana en header
3. Debería ver notificaciones de rechazo

### Paso 5: Probar Flujo Completo (10 minutos)

**Test 1: SUPERVISOR → ADMINISTRADOR**
1. Login como SUPERVISOR
2. Ir a "Desvíos Ambientales"
3. Subir imagen de levantamiento para un reporte
4. Logout
5. Login como ADMINISTRADOR
6. Verificar que aparece notificación: "Nueva imagen subida..."
7. Hacer clic en notificación → debe abrir modal de validación

**Test 2: ADMINISTRADOR → SUPERVISOR**
1. Login como ADMINISTRADOR
2. Ir a "Validar Levantamientos"
3. Rechazar una imagen con motivo
4. Logout
5. Login como SUPERVISOR
6. Verificar que aparece notificación: "Imagen rechazada..."
7. Hacer clic en notificación → debe abrir modal de subir levantamiento

## 🎉 Resultado Esperado

Después de aplicar la corrección:

✅ La tabla `tbl_notificaciones` existe en la base de datos
✅ El endpoint `/api/notificaciones` retorna 200 (no 500)
✅ La campana muestra badge con contador de notificaciones
✅ El dropdown muestra lista de notificaciones
✅ Las notificaciones se crean automáticamente al subir/rechazar imágenes
✅ El sistema hace polling cada 30 segundos
✅ Marcar como vistas funciona correctamente
✅ Todo el flujo end-to-end funciona

## 📊 Estructura de la Tabla Creada

```sql
CREATE TABLE tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL,           -- Usuario que recibe
    Tipo VARCHAR(50) NOT NULL,               -- IMAGEN_SUBIDA, IMAGEN_RECHAZADA
    idRegistro INT NOT NULL,                 -- Reporte relacionado
    Mensaje TEXT NOT NULL,                   -- Mensaje descriptivo
    FechaCreacion DATETIME DEFAULT NOW(),    -- Cuándo se creó
    Visto TINYINT DEFAULT 0,                 -- 0 = No vista, 1 = Vista
    FechaVisto DATETIME NULL,                -- Cuándo se marcó como vista
    
    FOREIGN KEY (idUsuarioDestino) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    
    INDEX idx_usuario_visto (idUsuarioDestino, Visto),
    INDEX idx_fecha (FechaCreacion),
    INDEX idx_tipo (Tipo)
);
```

## 🔧 Código Ya Implementado (No Requiere Cambios)

### Backend (app.py)
- ✅ Endpoint `/api/notificaciones` - Obtiene notificaciones del usuario
- ✅ Endpoint `/api/notificaciones/marcar-todas-vistas` - Marca como vistas
- ✅ Creación de notificaciones al subir imágenes (línea ~687)
- ✅ Creación de notificaciones al rechazar imágenes (línea ~940)
- ✅ Queries correctas con JOIN a `tbl_usuariorol` y `tbl_roles`

### Frontend (base.html)
- ✅ Icono de campana en header
- ✅ Badge contador animado
- ✅ Dropdown con lista de notificaciones
- ✅ Polling cada 30 segundos
- ✅ Función para marcar como vistas
- ✅ Navegación al hacer clic en notificación

## 📚 Documentación Creada

1. **INSTRUCCIONES_CORRECCION_NOTIFICACIONES.md** - Guía detallada paso a paso
2. **RESUMEN_CORRECCION_NOTIFICACIONES.md** - Este documento (resumen ejecutivo)
3. **Spec de Bugfix** en `.kiro/specs/sistema-notificaciones-campana/`
   - `bugfix.md` - Requerimientos del bug
   - `design.md` - Diseño técnico de la solución
   - `tasks.md` - Plan de implementación

## ⏱️ Tiempo Estimado

- Aplicar migración: 5 minutos
- Verificar: 2 minutos
- Reiniciar servidor: 1 minuto
- Probar en aplicación: 5 minutos
- Probar flujo completo: 10 minutos

**Total: ~25 minutos**

## 🚀 Siguiente Paso

**EJECUTAR AHORA**:
```sql
database/scripts/APLICAR_MIGRACION_NOTIFICACIONES.sql
```

Luego seguir los pasos de verificación y prueba.
