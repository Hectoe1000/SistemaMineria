# 🔧 Solución Urgente - Error en Botón de Validación

## 📋 Problema Identificado

El botón verde "Validar" no aparece para el administrador porque el stored procedure `sp_obtener_imagenes_pendientes_validacion` tiene un error:

```
Error: 1054 (42S22): Unknown column 'us.Nombre' in 'field list'
```

## 🎯 Causa Raíz

La tabla `tbl_usuario` NO tiene una columna llamada `Nombre`, solo tiene `Dni`. El stored procedure estaba intentando acceder a una columna inexistente.

## ✅ Solución

### Paso 1: Ejecutar el Script de Corrección

1. Abre **MySQL Workbench** o tu cliente MySQL
2. Conéctate a la base de datos `sistema_reportes`
3. Abre el archivo `FIX_SP_VALIDACION.sql` (está en la raíz del proyecto)
4. Ejecuta todo el script (Ctrl+Shift+Enter)
5. Verifica que aparezca el mensaje: "✅ Stored procedure corregido exitosamente"

### Paso 2: Reiniciar la Aplicación

```bash
# Detén el servidor Flask (Ctrl+C)
# Vuelve a iniciar
python app.py
```

### Paso 3: Probar el Flujo Completo

1. **Como Supervisor (usuario 2)**:
   - Entra a "Desvíos Ambientales"
   - Busca un reporte en estado PENDIENTE
   - Haz clic en el botón verde "Subsanar"
   - Sube múltiples imágenes (2-3 imágenes)
   - Confirma que se suban correctamente
   - El reporte debe cambiar a estado PROCESO automáticamente

2. **Como Administrador (usuario 1)**:
   - Entra a "Desvíos Ambientales"
   - Busca el mismo reporte (ahora en estado PROCESO)
   - Debes ver un botón verde "Validar" en la columna de acciones
   - Haz clic en "Validar"
   - Verifica las imágenes subidas por el supervisor
   - Aprueba o rechaza las imágenes

## 🔍 Qué Cambió en el Script

### Antes (INCORRECTO):
```sql
us.Nombre AS UsuarioSubio  -- ❌ Columna no existe
```

### Después (CORRECTO):
```sql
us.Dni as UsuarioSubioDni  -- ✅ Columna correcta
```

## 📊 Flujo de Validación de Imágenes

```
┌─────────────────────────────────────────────────────────────┐
│ 1. SUPERVISOR SUBE IMÁGENES                                 │
│    - Reporte en estado: PENDIENTE                           │
│    - Sube múltiples imágenes                                │
│    - Se guardan en: tbl_imagen_pendiente                    │
│    - Estado cambia a: PROCESO (automático por SP)           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. ADMINISTRADOR VALIDA                                     │
│    - Ve botón verde "Validar"                               │
│    - Revisa las imágenes pendientes                         │
│    - Opciones: Aprobar o Rechazar                           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 3A. SI APRUEBA                                              │
│    - Imágenes se mueven a: tbl_imagenesregistro             │
│    - Estado cambia a: CULMINADO                             │
│    - Se eliminan de: tbl_imagen_pendiente                   │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ 3B. SI RECHAZA                                              │
│    - Imágenes se eliminan de: tbl_imagen_pendiente          │
│    - Estado vuelve a: PENDIENTE                             │
│    - Supervisor debe volver a subir                         │
└─────────────────────────────────────────────────────────────┘
```

## 🗂️ Tablas Involucradas

### tbl_imagen_pendiente (Temporal)
- Almacena imágenes subidas por el supervisor
- Estado: PENDIENTE (esperando validación)
- Se limpia después de aprobar/rechazar

### tbl_imagenesregistro (Definitivo)
- Almacena imágenes aprobadas
- Múltiples imágenes por reporte
- Tipos: EVIDENCIA, LEVANTAMIENTO

## 🚨 Notas Importantes

1. El campo `TieneImagenPendiente` en la consulta de reportes se calcula con el SP corregido
2. El botón "Validar" solo aparece cuando `TieneImagenPendiente = 1`
3. El supervisor puede subir múltiples imágenes a la vez
4. Todas las imágenes se validan juntas (no una por una)

## 📝 Archivos Modificados

- `FIX_SP_VALIDACION.sql` - Script de corrección del SP
- `app.py` - Endpoint `/reporte/<id>/subir-levantamiento` (línea 530-600)
- `templates/desvios_content.html` - Modal del supervisor con múltiples imágenes
- `models/imagen_pendiente.py` - Métodos para gestionar imágenes pendientes

## ✅ Checklist de Verificación

- [ ] Script `FIX_SP_VALIDACION.sql` ejecutado sin errores
- [ ] Servidor Flask reiniciado
- [ ] Supervisor puede subir múltiples imágenes
- [ ] Reporte cambia a estado PROCESO automáticamente
- [ ] Administrador ve el botón verde "Validar"
- [ ] Modal de validación muestra las imágenes correctamente
- [ ] Aprobar imágenes funciona correctamente
- [ ] Rechazar imágenes funciona correctamente
- [ ] Imágenes aprobadas se visualizan en "Ver detalles"

---

**Fecha de creación**: 06/03/2026  
**Prioridad**: URGENTE  
**Estado**: Pendiente de ejecución del script
