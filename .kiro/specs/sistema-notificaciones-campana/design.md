# Sistema de Notificaciones - Campana Bugfix Design

## Overview

El sistema de notificaciones (campana/bell icon) en el header falla debido a que la tabla `tbl_notificaciones` no existe en la base de datos MySQL. El endpoint `/api/notificaciones` retorna error 500, y las consultas SQL fallan por columnas faltantes. La migración `004_sistema_notificaciones_general.sql` existe pero no ha sido aplicada. La estrategia de fix es aplicar la migración para crear la tabla con la estructura correcta, y verificar que el código existente que crea notificaciones funcione correctamente con la nueva tabla.

## Glossary

- **Bug_Condition (C)**: La condición que dispara el bug - cuando se intenta acceder a notificaciones pero la tabla `tbl_notificaciones` no existe en la base de datos
- **Property (P)**: El comportamiento deseado - el sistema debe retornar notificaciones exitosamente desde una tabla existente con estructura correcta
- **Preservation**: El comportamiento existente de login, carga de imágenes, aprobación/rechazo, y otras funcionalidades debe permanecer sin cambios
- **obtener_notificaciones()**: La función en `app.py` (línea 1203) que consulta notificaciones desde `tbl_notificaciones`
- **subir_levantamiento()**: La función en `app.py` (línea 561) que crea notificaciones tipo 'IMAGEN_SUBIDA' para administradores
- **rechazar_levantamiento()**: La función en `app.py` (línea 837) que crea notificaciones tipo 'IMAGEN_RECHAZADA' para supervisores
- **tbl_notificaciones**: Tabla que almacena notificaciones generales con campos: idNotificacion, idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto, FechaVisto
- **Polling**: El JavaScript del frontend que consulta `/api/notificaciones` cada 30 segundos

## Bug Details

### Fault Condition

El bug se manifiesta cuando cualquier usuario intenta acceder al sistema de notificaciones (ya sea por polling automático cada 30 segundos o por clic en la campana). El endpoint `/api/notificaciones` intenta consultar la tabla `tbl_notificaciones` que no existe en la base de datos, causando error 1146 de MySQL.

**Formal Specification:**
```
FUNCTION isBugCondition(input)
  INPUT: input of type HTTPRequest
  OUTPUT: boolean
  
  RETURN input.endpoint == '/api/notificaciones'
         AND input.method == 'GET'
         AND input.authenticated == true
         AND NOT tableExists('tbl_notificaciones')
END FUNCTION
```

### Examples

- **Ejemplo 1**: Usuario ADMINISTRADOR hace login → JavaScript inicia polling cada 30 segundos → Primer request a `/api/notificaciones` → Error 500: "Table 'sistema_reportes.tbl_notificaciones' doesn't exist"
- **Ejemplo 2**: Usuario SUPERVISOR hace clic en icono de campana → Request a `/api/notificaciones` → Error 500 con mismo mensaje
- **Ejemplo 3**: SUPERVISOR sube imagen de levantamiento → Código intenta crear notificación en `tbl_notificaciones` → Error 1146 pero no falla la operación principal (imagen se sube correctamente)
- **Ejemplo 4**: ADMINISTRADOR rechaza imagen → Código intenta crear notificación en `tbl_notificaciones` → Error 1146 pero el rechazo se procesa correctamente

## Expected Behavior

### Preservation Requirements

**Unchanged Behaviors:**
- El sistema de autenticación debe continuar funcionando correctamente usando `tbl_usuario`
- La carga de otras secciones (dashboard, desvíos) debe continuar funcionando normalmente
- La subida de imágenes de levantamiento debe continuar guardando archivos correctamente en el sistema de archivos y en `tbl_imagenes_pendientes`
- La aprobación de imágenes debe continuar actualizando el estado del registro correctamente
- El rechazo de imágenes debe continuar guardando el motivo en `tbl_historial_rechazos`
- Las consultas a reportes existentes deben continuar retornando datos correctamente desde `Tbl_Registro`
- El cierre de sesión debe continuar limpiando la sesión correctamente
- Otras migraciones de base de datos deben continuar aplicándose sin conflictos
- El frontend debe continuar renderizando correctamente el icono de campana y otros elementos del header

**Scope:**
Todas las operaciones que NO involucran el sistema de notificaciones general (`tbl_notificaciones`) deben permanecer completamente sin cambios. Esto incluye:
- Operaciones CRUD en otras tablas (Tbl_Registro, tbl_usuario, tbl_imagenes_pendientes, tbl_historial_rechazos)
- Flujos de trabajo de validación de imágenes
- Sistema de roles y permisos
- Exportación de reportes a Excel
- Gestión de catálogos

## Hypothesized Root Cause

Basado en la descripción del bug, las causas más probables son:

1. **Migración No Aplicada**: La migración `004_sistema_notificaciones_general.sql` existe en `database/migrations/` pero nunca fue ejecutada contra la base de datos MySQL
   - El archivo contiene el CREATE TABLE correcto con todos los campos necesarios
   - Los índices están definidos correctamente
   - Las foreign keys están configuradas apropiadamente

2. **Código Ya Preparado**: El código en `app.py` ya está implementado para usar `tbl_notificaciones`
   - `obtener_notificaciones()` consulta correctamente la tabla con JOIN a `Tbl_Registro`
   - `subir_levantamiento()` crea notificaciones tipo 'IMAGEN_SUBIDA' para administradores
   - `rechazar_levantamiento()` crea notificaciones tipo 'IMAGEN_RECHAZADA' para supervisores
   - El código usa try-except para no fallar si las notificaciones fallan

3. **Consulta de Roles Correcta**: El código ya usa correctamente las tablas relacionales
   - Usa JOIN entre `tbl_usuario`, `tbl_usuariorol` y `tbl_roles`
   - No intenta acceder a columna `Rol` directamente en `tbl_usuario`

4. **Frontend Preparado**: El JavaScript en `base.html` ya está implementado
   - Polling cada 30 segundos
   - Manejo de badge contador
   - Dropdown de notificaciones
   - Función para marcar como vistas

## Correctness Properties

Property 1: Fault Condition - Notificaciones Retornan Exitosamente

_For any_ HTTP request to `/api/notificaciones` where the user is authenticated and the table `tbl_notificaciones` exists with correct structure, the fixed system SHALL return status 200 with a JSON response containing the user's unread notifications, including fields: idNotificacion, tipo, idRegistro, mensaje, fecha, and codigo.

**Validates: Requirements 2.1, 2.2, 2.7, 2.8**

Property 2: Preservation - Existing Functionality Unchanged

_For any_ operation that does NOT involve querying or inserting into `tbl_notificaciones` (login, image upload to filesystem, image approval, report queries, session management), the fixed system SHALL produce exactly the same behavior as the original system, preserving all existing functionality for non-notification operations.

**Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8**

## Fix Implementation

### Changes Required

Asumiendo que nuestro análisis de causa raíz es correcto:

**File**: `database/migrations/004_sistema_notificaciones_general.sql`

**Action**: Aplicar la migración existente a la base de datos

**Specific Changes**:
1. **Ejecutar Migración SQL**: Aplicar el script de migración que ya existe
   - Conectar a la base de datos `sistema_reportes`
   - Ejecutar el CREATE TABLE para `tbl_notificaciones`
   - Verificar que la tabla se creó con todos los campos: idNotificacion, idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto, FechaVisto
   - Verificar que los índices se crearon: idx_usuario_visto, idx_fecha, idx_tipo
   - Verificar que las foreign keys se crearon correctamente

2. **Verificar Estructura de Tabla**: Confirmar que la tabla tiene la estructura esperada
   - Campo `Tipo` VARCHAR(50) para almacenar 'IMAGEN_SUBIDA', 'IMAGEN_RECHAZADA', 'IMAGEN_APROBADA'
   - Campo `Visto` TINYINT con default 0
   - Campo `FechaVisto` DATETIME NULL
   - Foreign keys a `tbl_usuario(idUsuario)` y `Tbl_Registro(idRegistro)`

3. **No Cambios en Código**: El código en `app.py` ya está correctamente implementado
   - `obtener_notificaciones()` ya usa la query correcta con JOIN
   - `subir_levantamiento()` ya crea notificaciones para administradores
   - `rechazar_levantamiento()` ya crea notificaciones para supervisores
   - Todos usan try-except para manejar errores gracefully

4. **No Cambios en Frontend**: El JavaScript en `base.html` ya está correctamente implementado
   - Polling configurado correctamente
   - Badge y dropdown implementados
   - Funciones de renderizado y marcado como visto ya existen

5. **Verificar Datos de Prueba**: Opcionalmente, insertar datos de prueba para validar
   - Usar scripts existentes en `database/scripts/` para crear notificaciones de prueba
   - Verificar que las notificaciones aparecen correctamente en el frontend

## Testing Strategy

### Validation Approach

La estrategia de testing sigue un enfoque de dos fases: primero, confirmar que el bug existe en el código sin fix (tabla no existe), luego verificar que el fix funciona correctamente (tabla existe y notificaciones se crean/consultan) y que el comportamiento existente se preserva.

### Exploratory Fault Condition Checking

**Goal**: Confirmar que el bug existe ANTES de aplicar la migración. Verificar que el error es exactamente "Table doesn't exist" y entender el comportamiento actual del sistema.

**Test Plan**: Intentar acceder al endpoint `/api/notificaciones` con la base de datos en su estado actual (sin la tabla). Observar el error 500 y el mensaje específico de MySQL. Verificar que el código de creación de notificaciones también falla pero no interrumpe las operaciones principales.

**Test Cases**:
1. **GET /api/notificaciones sin tabla**: Hacer request al endpoint (fallará con error 1146)
2. **Subir imagen sin tabla**: SUPERVISOR sube imagen, verificar que se guarda pero notificación falla (fallará al insertar en tbl_notificaciones)
3. **Rechazar imagen sin tabla**: ADMINISTRADOR rechaza imagen, verificar que se procesa pero notificación falla (fallará al insertar en tbl_notificaciones)
4. **Verificar tabla no existe**: Ejecutar `SHOW TABLES LIKE 'tbl_notificaciones'` (retornará empty set)

**Expected Counterexamples**:
- Error 1146: "Table 'sistema_reportes.tbl_notificaciones' doesn't exist"
- Logs en Flask mostrando excepciones al intentar INSERT o SELECT en tabla inexistente
- Frontend mostrando error en consola del navegador al hacer polling

### Fix Checking

**Goal**: Verificar que después de aplicar la migración, todas las operaciones de notificaciones funcionan correctamente.

**Pseudocode:**
```
FOR ALL request WHERE isBugCondition(request) DO
  -- Aplicar migración
  EXECUTE migration_004
  
  -- Verificar tabla existe
  result := SELECT * FROM tbl_notificaciones LIMIT 1
  ASSERT result.success == true
  
  -- Verificar endpoint funciona
  response := GET /api/notificaciones
  ASSERT response.status == 200
  ASSERT response.json.success == true
  ASSERT response.json.total >= 0
END FOR
```

### Preservation Checking

**Goal**: Verificar que todas las operaciones que NO involucran `tbl_notificaciones` producen exactamente el mismo resultado antes y después de aplicar la migración.

**Pseudocode:**
```
FOR ALL operation WHERE NOT involvesNotificationsTable(operation) DO
  -- Capturar comportamiento antes de migración
  result_before := executeOperation(operation)
  
  -- Aplicar migración
  EXECUTE migration_004
  
  -- Capturar comportamiento después de migración
  result_after := executeOperation(operation)
  
  -- Verificar que son idénticos
  ASSERT result_before == result_after
END FOR
```

**Testing Approach**: Property-based testing es recomendado para preservation checking porque:
- Genera muchos casos de prueba automáticamente a través del dominio de entrada
- Detecta edge cases que las pruebas unitarias manuales podrían perder
- Proporciona garantías fuertes de que el comportamiento no cambia para todas las operaciones no relacionadas con notificaciones

**Test Plan**: Ejecutar operaciones existentes ANTES de aplicar la migración y capturar sus resultados. Luego aplicar la migración y ejecutar las mismas operaciones, verificando que los resultados son idénticos.

**Test Cases**:
1. **Login Preservation**: Verificar que login funciona igual antes y después (usuario se autentica correctamente)
2. **Image Upload Preservation**: Verificar que subir imagen guarda archivo y registro en BD igual que antes
3. **Image Approval Preservation**: Verificar que aprobar imagen actualiza estado igual que antes
4. **Report Query Preservation**: Verificar que consultar reportes retorna mismos datos
5. **Session Management Preservation**: Verificar que logout limpia sesión igual que antes
6. **Role Query Preservation**: Verificar que consultas de roles funcionan igual
7. **Other Tables Preservation**: Verificar que operaciones en otras tablas no se afectan

### Unit Tests

- Test que la tabla `tbl_notificaciones` existe después de aplicar migración
- Test que la tabla tiene todos los campos esperados (idNotificacion, idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto, FechaVisto)
- Test que los índices existen (idx_usuario_visto, idx_fecha, idx_tipo)
- Test que las foreign keys están configuradas correctamente
- Test que el endpoint `/api/notificaciones` retorna 200 con tabla existente
- Test que crear notificación tipo 'IMAGEN_SUBIDA' funciona correctamente
- Test que crear notificación tipo 'IMAGEN_RECHAZADA' funciona correctamente
- Test que consultar notificaciones con JOIN a Tbl_Registro funciona
- Test que marcar notificaciones como vistas actualiza campo Visto

### Property-Based Tests

- Generar múltiples usuarios con diferentes roles y verificar que cada uno recibe solo sus notificaciones
- Generar múltiples reportes y verificar que las notificaciones se asocian correctamente al idRegistro
- Generar secuencias aleatorias de subidas y rechazos, verificar que todas las notificaciones se crean correctamente
- Generar estados aleatorios de base de datos y verificar que operaciones no relacionadas con notificaciones producen mismos resultados antes y después de la migración

### Integration Tests

- Test de flujo completo: SUPERVISOR sube imagen → notificación se crea para ADMINISTRADOR → ADMINISTRADOR consulta notificaciones → ve la notificación nueva
- Test de flujo de rechazo: ADMINISTRADOR rechaza imagen → notificación se crea para SUPERVISOR → SUPERVISOR consulta notificaciones → ve el rechazo
- Test de polling: Dejar frontend abierto → crear notificación desde backend → verificar que badge se actualiza en máximo 30 segundos
- Test de marcar como visto: Abrir dropdown de notificaciones → hacer clic en "Marcar todas como vistas" → verificar que campo Visto se actualiza a 1
- Test de navegación: Hacer clic en notificación → verificar que navega a la sección correcta y abre el modal apropiado
