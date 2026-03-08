# Requirements: Control de Acceso por Roles y Flujo de Validación

**Feature:** control-acceso-roles  
**Fecha:** 2026-03-05  
**Estado:** Draft

---

## 1. Descripción General

Implementar un sistema de control de acceso basado en roles (ADMINISTRADOR y SUPERVISOR) que permita diferentes niveles de permisos en el sistema. Incluye un flujo de validación de imágenes de levantamiento donde el SUPERVISOR sube evidencia y el ADMINISTRADOR la valida, con cambios automáticos de estado del reporte.

---

## 2. Roles del Sistema

### 2.1 ADMINISTRADOR
**Permisos:**
- ✅ Acceso completo al dashboard principal
- ✅ Ver, crear, editar y eliminar reportes
- ✅ Ver detalles de reportes
- ✅ Exportar a Excel
- ✅ **NUEVO:** Validar imágenes de levantamiento (Aprobar/Rechazar)
- ✅ **NUEVO:** Ver indicador de reportes en estado PROCESO (pendientes de validación)

### 2.2 SUPERVISOR
**Permisos:**
- ❌ NO puede acceder al dashboard principal
- ✅ Ver tabla de reportes (solo lectura)
- ✅ Ver detalles de reportes
- ✅ **NUEVO:** Subir imágenes de levantamiento para reportes en estado PENDIENTE
- ❌ NO puede crear, editar ni eliminar reportes
- ❌ NO puede validar imágenes

### 2.3 VISUALIZADOR (Futuro)
**Permisos:**
- ❌ NO puede acceder al dashboard
- ✅ Solo ver tabla de reportes (sin acciones)
- ✅ Ver detalles (solo lectura)

---

## 3. Flujo de Estados del Reporte

### 3.1 Estados Disponibles
1. **PENDIENTE**: Reporte creado sin imagen de levantamiento o imagen rechazada
2. **PROCESO**: Imagen de levantamiento subida, esperando validación del administrador
3. **CULMINADO**: Imagen de levantamiento aprobada por el administrador

### 3.2 Transiciones de Estado

#### Estado Inicial: PENDIENTE
- **Trigger:** Creación de nuevo reporte
- **Actor:** ADMINISTRADOR
- **Siguiente estado:** PENDIENTE

#### PENDIENTE → PROCESO
- **Trigger:** SUPERVISOR sube imagen de levantamiento
- **Actor:** SUPERVISOR
- **Acción:** Sistema cambia automáticamente el estado a PROCESO
- **Siguiente estado:** PROCESO

#### PROCESO → CULMINADO
- **Trigger:** ADMINISTRADOR aprueba la imagen
- **Actor:** ADMINISTRADOR
- **Acción:** 
  - Imagen se guarda definitivamente en campo "EvidenciaLevantamiento"
  - Estado cambia a CULMINADO
- **Siguiente estado:** CULMINADO

#### PROCESO → PENDIENTE
- **Trigger:** ADMINISTRADOR rechaza la imagen
- **Actor:** ADMINISTRADOR
- **Acción:**
  - Imagen se elimina
  - Estado vuelve a PENDIENTE
  - SUPERVISOR puede volver a subir imagen
- **Siguiente estado:** PENDIENTE

### 3.3 Diagrama de Flujo de Estados

```
┌─────────────┐
│   CREAR     │ (Admin crea reporte)
│   REPORTE   │
└──────┬──────┘
       ↓
┌─────────────┐
│  PENDIENTE  │ ←──────────────┐
└──────┬──────┘                │
       │                       │
       │ Supervisor sube       │ Admin rechaza
       │ imagen levantamiento  │ imagen
       ↓                       │
┌─────────────┐                │
│   PROCESO   │ ───────────────┘
└──────┬──────┘
       │
       │ Admin aprueba imagen
       ↓
┌─────────────┐
│  CULMINADO  │
└─────────────┘
```

---

## 4. Funcionalidades por Rol

### 4.1 Vista del ADMINISTRADOR

#### 4.1.1 Dashboard Principal
- **Acceso:** Completo
- **Contenido:** Estadísticas, gráficos, resumen de reportes
- **Indicador nuevo:** Badge o contador de reportes en estado PROCESO (pendientes de validación)

#### 4.1.2 Tabla de Reportes
- **Acceso:** Completo
- **Acciones disponibles:**
  - Crear nuevo reporte
  - Editar reporte
  - Eliminar reporte
  - Ver detalles
  - Exportar a Excel
  - **NUEVO:** Botón "Validar" para reportes en estado PROCESO

#### 4.1.3 Modal de Validación (NUEVO)
- **Trigger:** Click en botón "Validar" de un reporte en PROCESO
- **Contenido:**
  - Información del reporte
  - Imagen de levantamiento subida por el supervisor
  - Fecha y hora de subida
  - Usuario que subió (DNI del supervisor)
  - Botones de acción:
    - ✅ **APROBAR**: Guarda imagen en EvidenciaLevantamiento, cambia estado a CULMINADO
    - ❌ **RECHAZAR**: Elimina imagen, cambia estado a PENDIENTE
    - 🚫 **CANCELAR**: Cierra modal sin cambios

### 4.2 Vista del SUPERVISOR

#### 4.2.1 Dashboard Principal
- **Acceso:** DENEGADO
- **Redirección:** Al iniciar sesión, redirigir directamente a la tabla de reportes

#### 4.2.2 Tabla de Reportes
- **Acceso:** Solo lectura
- **Acciones disponibles:**
  - Ver detalles
  - **NUEVO:** Botón "Subir Levantamiento" solo para reportes en estado PENDIENTE
- **Acciones NO disponibles:**
  - Crear nuevo reporte (botón oculto)
  - Editar reporte (botón oculto)
  - Eliminar reporte (botón oculto)
  - Exportar a Excel (botón oculto)

#### 4.2.3 Modal de Subir Levantamiento (NUEVO)
- **Trigger:** Click en botón "Subir Levantamiento" de un reporte en PENDIENTE
- **Contenido:**
  - Información del reporte
  - Campo para subir imagen (drag & drop o click)
  - Preview de la imagen antes de subir
  - Botones de acción:
    - 📤 **SUBIR**: Sube imagen, cambia estado a PROCESO
    - 🚫 **CANCELAR**: Cierra modal sin cambios

---

## 5. Requisitos Técnicos

### 5.1 Base de Datos

**IMPORTANTE:** Sistema optimizado para zonas con baja conectividad. Todas las operaciones deben usar Stored Procedures para minimizar el número de requests y reducir latencia.

#### 5.1.1 Nueva Tabla: tbl_imagenes_pendientes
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
    INDEX idx_registro (idRegistro)
);
```

#### 5.1.2 Stored Procedures Nuevos (CRÍTICO para baja conectividad)

**Principio:** Cada operación debe completarse en UNA SOLA llamada al servidor.

1. **sp_subir_imagen_levantamiento**
   - **Input:** idRegistro, RutaArchivo, idUsuarioSubio
   - **Output:** Resultado completo (éxito/error, nuevo estado, datos actualizados)
   - **Operaciones:**
     - Validar que reporte esté en PENDIENTE
     - Insertar en tbl_imagenes_pendientes
     - Cambiar estado del reporte a PROCESO
     - Retornar datos completos del reporte actualizado
   - **Ventaja:** 1 request en lugar de 3-4 queries separadas

2. **sp_aprobar_imagen_levantamiento**
   - **Input:** idImagenPendiente, idUsuarioValido
   - **Output:** Resultado completo (éxito/error, nuevo estado, datos actualizados)
   - **Operaciones:**
     - Validar que imagen esté en PENDIENTE
     - Actualizar EvidenciaLevantamiento del reporte
     - Cambiar estado del reporte a CULMINADO
     - Marcar imagen como APROBADA
     - Registrar fecha y usuario de validación
     - Retornar datos completos del reporte actualizado
   - **Ventaja:** 1 request en lugar de 4-5 queries separadas

3. **sp_rechazar_imagen_levantamiento**
   - **Input:** idImagenPendiente, idUsuarioValido, MotivoRechazo (opcional)
   - **Output:** Resultado completo (éxito/error, nuevo estado, ruta de imagen a eliminar)
   - **Operaciones:**
     - Validar que imagen esté en PENDIENTE
     - Cambiar estado del reporte a PENDIENTE
     - Marcar imagen como RECHAZADA
     - Registrar fecha, usuario y motivo de rechazo
     - Retornar ruta de archivo para eliminación física
     - Retornar datos completos del reporte actualizado
   - **Ventaja:** 1 request en lugar de 3-4 queries separadas

4. **sp_obtener_reportes_con_permisos**
   - **Input:** idUsuario, Rol, estado_filtro, limit, offset
   - **Output:** Reportes + permisos específicos del usuario
   - **Operaciones:**
     - Obtener reportes según filtros
     - Calcular permisos por reporte según rol
     - Incluir indicadores de imágenes pendientes
     - Retornar todo en un solo resultado
   - **Ventaja:** 1 request con toda la información necesaria

5. **sp_obtener_imagenes_pendientes_validacion**
   - **Input:** idUsuario (admin)
   - **Output:** Lista completa de imágenes pendientes con datos del reporte
   - **Operaciones:**
     - Obtener todas las imágenes en estado PENDIENTE
     - JOIN con datos del reporte
     - JOIN con datos del usuario que subió
     - Retornar todo en un solo resultado
   - **Ventaja:** 1 request en lugar de múltiples queries

6. **sp_obtener_detalle_reporte_con_permisos**
   - **Input:** idRegistro, idUsuario, Rol
   - **Output:** Detalle completo + permisos + imágenes pendientes
   - **Operaciones:**
     - Obtener datos completos del reporte
     - Calcular permisos según rol
     - Incluir imágenes pendientes si existen
     - Retornar todo en un solo resultado
   - **Ventaja:** 1 request con toda la información del modal

### 5.2 Backend (Python/Flask)

**IMPORTANTE:** Minimizar lógica en Python. Delegar operaciones complejas a Stored Procedures.

#### 5.2.1 Decorador de Roles
```python
@role_required('ADMINISTRADOR', 'SUPERVISOR')
def funcion_protegida():
    pass
```

#### 5.2.2 Nuevas Rutas

**Principio:** Cada ruta debe hacer UNA SOLA llamada a un Stored Procedure.

- `POST /reporte/<id>/subir-levantamiento` 
  - Llama a: `sp_subir_imagen_levantamiento`
  - Retorna: Resultado completo en 1 request
  
- `POST /reporte/<id>/aprobar-levantamiento`
  - Llama a: `sp_aprobar_imagen_levantamiento`
  - Retorna: Resultado completo en 1 request
  
- `POST /reporte/<id>/rechazar-levantamiento`
  - Llama a: `sp_rechazar_imagen_levantamiento`
  - Retorna: Resultado completo en 1 request
  
- `GET /reportes/pendientes-validacion`
  - Llama a: `sp_obtener_imagenes_pendientes_validacion`
  - Retorna: Lista completa en 1 request
  
- `GET /reporte/<id>/detalle-con-permisos`
  - Llama a: `sp_obtener_detalle_reporte_con_permisos`
  - Retorna: Detalle completo + permisos en 1 request

#### 5.2.3 Optimización para Baja Conectividad
- Usar Stored Procedures para TODAS las operaciones de BD
- Retornar datos completos en cada response (evitar requests adicionales)
- Implementar cache en frontend para datos estáticos (catálogos)
- Comprimir responses JSON cuando sea posible

### 5.3 Frontend (HTML/JavaScript)

#### 5.3.1 Renderizado Condicional por Rol
```javascript
{% if session.get('rol') == 'ADMINISTRADOR' %}
    <!-- Botones de admin -->
{% elif session.get('rol') == 'SUPERVISOR' %}
    <!-- Botones de supervisor -->
{% endif %}
```

#### 5.3.2 Nuevos Modales
1. **Modal de Validación** (Admin)
2. **Modal de Subir Levantamiento** (Supervisor)

---

## 6. User Stories

### US-1: Como ADMINISTRADOR quiero validar imágenes de levantamiento
**Criterios de Aceptación:**
- [ ] Puedo ver un indicador de reportes en estado PROCESO en el dashboard
- [ ] Puedo ver un botón "Validar" en reportes con estado PROCESO
- [ ] Al hacer click en "Validar", se abre un modal con la imagen
- [ ] Puedo ver la información del reporte y quién subió la imagen
- [ ] Puedo aprobar la imagen (guarda en EvidenciaLevantamiento, estado → CULMINADO)
- [ ] Puedo rechazar la imagen (elimina imagen, estado → PENDIENTE)
- [ ] Recibo confirmación visual de la acción realizada

### US-2: Como SUPERVISOR quiero subir imágenes de levantamiento
**Criterios de Aceptación:**
- [ ] Al iniciar sesión, soy redirigido a la tabla de reportes (no al dashboard)
- [ ] Puedo ver la tabla de reportes en modo solo lectura
- [ ] Puedo ver un botón "Subir Levantamiento" solo en reportes PENDIENTES
- [ ] Al hacer click, se abre un modal para subir imagen
- [ ] Puedo arrastrar o seleccionar una imagen
- [ ] Puedo ver un preview de la imagen antes de subir
- [ ] Al subir, el estado del reporte cambia automáticamente a PROCESO
- [ ] Recibo confirmación visual de que la imagen fue subida
- [ ] NO puedo ver botones de crear, editar o eliminar reportes

### US-3: Como ADMINISTRADOR quiero ver reportes pendientes de validación
**Criterios de Aceptación:**
- [ ] Puedo ver un contador/badge en el dashboard con reportes en PROCESO
- [ ] Puedo filtrar la tabla por estado PROCESO
- [ ] Los reportes en PROCESO tienen un indicador visual distintivo
- [ ] Puedo hacer click en el indicador para ir directamente a validar

### US-4: Como SUPERVISOR quiero que el sistema cambie automáticamente el estado
**Criterios de Aceptación:**
- [ ] Cuando subo una imagen de levantamiento, el estado cambia automáticamente a PROCESO
- [ ] No puedo cambiar manualmente el estado del reporte
- [ ] Puedo ver el estado actualizado inmediatamente después de subir

### US-5: Como ADMINISTRADOR quiero que el flujo de estados sea automático
**Criterios de Aceptación:**
- [ ] Cuando apruebo una imagen, el estado cambia automáticamente a CULMINADO
- [ ] Cuando rechazo una imagen, el estado vuelve automáticamente a PENDIENTE
- [ ] La imagen aprobada se guarda en el campo EvidenciaLevantamiento
- [ ] La imagen rechazada se elimina del servidor
- [ ] Puedo ver el historial de validaciones (opcional)

---

## 7. Reglas de Negocio

### RN-1: Control de Acceso
- Solo ADMINISTRADOR y SUPERVISOR pueden acceder al sistema
- SUPERVISOR no puede acceder al dashboard principal
- SUPERVISOR solo puede ver y subir imágenes, no puede modificar reportes

### RN-2: Flujo de Validación
- Solo se puede subir imagen de levantamiento si el reporte está en PENDIENTE
- Solo se puede validar imagen si el reporte está en PROCESO
- Un reporte solo puede tener una imagen de levantamiento pendiente a la vez
- Si se rechaza una imagen, el supervisor puede volver a subir otra

### RN-3: Cambios de Estado Automáticos
- PENDIENTE → PROCESO: Automático al subir imagen (Supervisor)
- PROCESO → CULMINADO: Automático al aprobar (Admin)
- PROCESO → PENDIENTE: Automático al rechazar (Admin)
- No se permite cambio manual de estados en este flujo

### RN-4: Persistencia de Imágenes
- Imágenes pendientes se guardan en carpeta temporal: `static/uploads/temp/`
- Imágenes aprobadas se mueven a: `static/uploads/`
- Imágenes rechazadas se eliminan del servidor
- Al aprobar, la ruta se guarda en el campo EvidenciaLevantamiento del reporte

---

## 8. Casos de Uso Detallados

### CU-1: Supervisor Sube Imagen de Levantamiento

**Actor:** SUPERVISOR  
**Precondiciones:**
- Usuario autenticado como SUPERVISOR
- Existe un reporte en estado PENDIENTE

**Flujo Principal:**
1. Supervisor accede a la tabla de reportes
2. Identifica un reporte en estado PENDIENTE
3. Hace click en botón "Subir Levantamiento"
4. Se abre modal con formulario de subida
5. Supervisor selecciona o arrastra imagen
6. Sistema muestra preview de la imagen
7. Supervisor hace click en "SUBIR"
8. Sistema valida la imagen (formato, tamaño)
9. Sistema guarda imagen en carpeta temporal
10. Sistema crea registro en tbl_imagenes_pendientes
11. Sistema cambia estado del reporte a PROCESO
12. Sistema muestra mensaje de éxito
13. Modal se cierra
14. Tabla se actualiza mostrando nuevo estado

**Flujos Alternativos:**
- **FA-1:** Imagen inválida (formato no permitido)
  - Sistema muestra error
  - Usuario puede seleccionar otra imagen
- **FA-2:** Imagen muy grande (>5MB)
  - Sistema muestra error
  - Usuario debe reducir tamaño
- **FA-3:** Usuario cancela
  - Modal se cierra sin cambios

**Postcondiciones:**
- Imagen guardada en carpeta temporal
- Registro creado en tbl_imagenes_pendientes
- Estado del reporte cambiado a PROCESO
- Admin puede ver el reporte en lista de pendientes

---

### CU-2: Administrador Aprueba Imagen de Levantamiento

**Actor:** ADMINISTRADOR  
**Precondiciones:**
- Usuario autenticado como ADMINISTRADOR
- Existe un reporte en estado PROCESO con imagen pendiente

**Flujo Principal:**
1. Admin accede al dashboard o tabla de reportes
2. Ve indicador de reportes en PROCESO
3. Identifica un reporte en estado PROCESO
4. Hace click en botón "Validar"
5. Se abre modal con información del reporte e imagen
6. Admin revisa la imagen de levantamiento
7. Admin hace click en "APROBAR"
8. Sistema solicita confirmación
9. Admin confirma
10. Sistema mueve imagen de carpeta temporal a definitiva
11. Sistema actualiza campo EvidenciaLevantamiento del reporte
12. Sistema cambia estado del reporte a CULMINADO
13. Sistema actualiza registro en tbl_imagenes_pendientes (Estado=APROBADA)
14. Sistema muestra mensaje de éxito
15. Modal se cierra
16. Tabla se actualiza mostrando nuevo estado

**Flujos Alternativos:**
- **FA-1:** Admin cancela confirmación
  - Modal permanece abierto
  - No se realizan cambios
- **FA-2:** Error al mover imagen
  - Sistema muestra error
  - Estado no cambia
  - Admin puede reintentar

**Postcondiciones:**
- Imagen movida a carpeta definitiva
- Campo EvidenciaLevantamiento actualizado
- Estado del reporte cambiado a CULMINADO
- Registro en tbl_imagenes_pendientes marcado como APROBADA

---

### CU-3: Administrador Rechaza Imagen de Levantamiento

**Actor:** ADMINISTRADOR  
**Precondiciones:**
- Usuario autenticado como ADMINISTRADOR
- Existe un reporte en estado PROCESO con imagen pendiente

**Flujo Principal:**
1. Admin accede al dashboard o tabla de reportes
2. Ve indicador de reportes en PROCESO
3. Identifica un reporte en estado PROCESO
4. Hace click en botón "Validar"
5. Se abre modal con información del reporte e imagen
6. Admin revisa la imagen de levantamiento
7. Admin hace click en "RECHAZAR"
8. Sistema solicita confirmación y motivo (opcional)
9. Admin confirma
10. Sistema elimina imagen de carpeta temporal
11. Sistema cambia estado del reporte a PENDIENTE
12. Sistema actualiza registro en tbl_imagenes_pendientes (Estado=RECHAZADA)
13. Sistema muestra mensaje de éxito
14. Modal se cierra
15. Tabla se actualiza mostrando nuevo estado

**Flujos Alternativos:**
- **FA-1:** Admin cancela confirmación
  - Modal permanece abierto
  - No se realizan cambios
- **FA-2:** Admin agrega motivo de rechazo
  - Motivo se guarda en tbl_imagenes_pendientes
  - Supervisor puede ver el motivo (opcional)

**Postcondiciones:**
- Imagen eliminada del servidor
- Estado del reporte cambiado a PENDIENTE
- Registro en tbl_imagenes_pendientes marcado como RECHAZADA
- Supervisor puede volver a subir imagen

---

## 9. Validaciones y Restricciones

### 9.1 Validaciones de Imagen
- **Formatos permitidos:** JPG, JPEG, PNG
- **Tamaño máximo:** 5MB
- **Dimensiones mínimas:** 800x600 px
- **Nombre de archivo:** Sanitizado, sin caracteres especiales

### 9.2 Restricciones de Acceso
- SUPERVISOR no puede acceder a rutas de admin
- SUPERVISOR no puede cambiar estados manualmente
- SUPERVISOR no puede validar sus propias imágenes
- Solo un usuario con rol ADMINISTRADOR puede validar imágenes

### 9.3 Restricciones de Estado
- No se puede subir imagen si el reporte no está en PENDIENTE
- No se puede validar imagen si el reporte no está en PROCESO
- No se puede editar un reporte en estado PROCESO (solo validar)
- No se puede eliminar un reporte en estado PROCESO sin rechazar primero la imagen

---

## 10. Mensajes y Notificaciones

### 10.1 Mensajes de Éxito
- "Imagen de levantamiento subida correctamente. El reporte está ahora en PROCESO."
- "Imagen aprobada. El reporte ha sido marcado como CULMINADO."
- "Imagen rechazada. El reporte ha vuelto a estado PENDIENTE."

### 10.2 Mensajes de Error
- "No tienes permisos para realizar esta acción."
- "El reporte debe estar en estado PENDIENTE para subir imagen."
- "El reporte debe estar en estado PROCESO para validar."
- "Formato de imagen no permitido. Use JPG, JPEG o PNG."
- "La imagen es muy grande. Tamaño máximo: 5MB."
- "Error al subir la imagen. Intente nuevamente."

### 10.3 Mensajes de Confirmación
- "¿Está seguro que desea aprobar esta imagen de levantamiento?"
- "¿Está seguro que desea rechazar esta imagen? El supervisor deberá subir una nueva."

---

## 11. Consideraciones de Seguridad

### 11.1 Autenticación y Autorización
- Validar rol en cada request (backend)
- No confiar en validaciones del frontend
- Usar decoradores de rol en todas las rutas protegidas

### 11.2 Manejo de Archivos
- Validar tipo MIME real del archivo (no solo extensión)
- Sanitizar nombres de archivo
- Almacenar en carpetas con permisos restringidos
- Eliminar archivos huérfanos periódicamente

### 11.3 Auditoría
- Registrar quién subió cada imagen (idUsuarioSubio)
- Registrar quién validó cada imagen (idUsuarioValido)
- Registrar fecha y hora de cada acción
- Mantener historial de validaciones

---

## 12. Criterios de Aceptación Globales

- [ ] ADMINISTRADOR puede acceder a todas las funcionalidades actuales sin cambios
- [ ] ADMINISTRADOR puede validar imágenes de levantamiento
- [ ] SUPERVISOR solo puede ver tabla y subir imágenes
- [ ] SUPERVISOR no puede acceder al dashboard
- [ ] Estados cambian automáticamente según el flujo definido
- [ ] Imágenes se guardan correctamente según su estado
- [ ] Sistema muestra mensajes claros en cada acción
- [ ] No hay errores en consola del navegador
- [ ] No hay errores en logs del servidor
- [ ] Todos los botones y acciones funcionan según el rol
- [ ] La interfaz es responsive y funciona en móviles
- [ ] Los cambios son visibles inmediatamente sin recargar página

---

## 13. Fuera de Alcance (Out of Scope)

- Notificaciones por email o push
- Historial detallado de validaciones en UI
- Comentarios en validaciones
- Múltiples imágenes de levantamiento por reporte
- Rol VISUALIZADOR (se implementará en el futuro)
- Edición de imágenes en el navegador
- Compresión automática de imágenes
- Integración con sistemas externos

---

## 14. Optimización para Baja Conectividad

### 14.1 Principios de Diseño
1. **Una operación = Un Stored Procedure = Un request**
2. **Retornar datos completos** en cada response (evitar requests adicionales)
3. **Cache en frontend** para datos que no cambian frecuentemente
4. **Validaciones en backend** usando SPs (no múltiples queries)

### 14.2 Estrategias Implementadas

#### 14.2.1 Stored Procedures Atómicos
Cada SP debe:
- Realizar TODAS las operaciones necesarias
- Validar datos internamente
- Retornar resultado completo (éxito/error + datos actualizados)
- Manejar transacciones (COMMIT/ROLLBACK)

Ejemplo:
```sql
-- MAL: Múltiples queries desde Python
SELECT estado FROM Tbl_Registro WHERE id = 1;  -- Query 1
INSERT INTO tbl_imagenes_pendientes ...;        -- Query 2
UPDATE Tbl_Registro SET estado = 'PROCESO' ...; -- Query 3
SELECT * FROM Tbl_Registro WHERE id = 1;        -- Query 4

-- BIEN: Un solo SP
CALL sp_subir_imagen_levantamiento(1, 'ruta.jpg', 123);
-- Retorna: {success: true, estado: 'PROCESO', reporte: {...}}
```

#### 14.2.2 Datos Completos en Responses
Cada response debe incluir:
- Resultado de la operación (éxito/error)
- Datos actualizados completos
- Permisos del usuario para ese recurso
- Información adicional necesaria para UI

Ejemplo:
```json
{
  "success": true,
  "message": "Imagen subida correctamente",
  "reporte": {
    "idRegistro": 1,
    "Codigo": "001-01",
    "Estado": "PROCESO",
    "...": "..."
  },
  "permisos": {
    "puede_validar": false,
    "puede_editar": false,
    "puede_subir_levantamiento": true
  },
  "imagen_pendiente": {
    "idImagenPendiente": 5,
    "RutaArchivo": "uploads/temp/imagen.jpg",
    "FechaSubida": "2026-03-05 10:30:00"
  }
}
```

#### 14.2.3 Cache de Catálogos
Datos que no cambian frecuentemente:
- Roles
- Estados
- Áreas Reportantes
- Ubicaciones
- Riesgos
- Tipos de Descripción

Estrategia:
- Cargar una vez al inicio de sesión
- Guardar en localStorage
- Usar versión cacheada en formularios
- Actualizar solo si hay cambios (header ETag)

#### 14.2.4 Reducción de Requests
| Operación | Sin Optimizar | Optimizado |
|-----------|---------------|------------|
| Subir imagen | 4 requests | 1 request (SP) |
| Aprobar imagen | 5 requests | 1 request (SP) |
| Rechazar imagen | 4 requests | 1 request (SP) |
| Cargar tabla | 7 requests | 2 requests (SP + cache) |
| Ver detalle | 3 requests | 1 request (SP) |

### 14.3 Métricas de Éxito
- Reducir requests por operación en 70%
- Tiempo de respuesta < 2 segundos en red 3G
- Funcionalidad completa con latencia de 500ms
- Sin errores de timeout en operaciones críticas

---

**Documento creado por:** Kiro AI  
**Fecha:** 2026-03-05  
**Versión:** 1.0
