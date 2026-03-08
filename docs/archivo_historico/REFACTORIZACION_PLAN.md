# Plan de Refactorización - desvios_content.html

## Estado Actual
- **Archivo**: `templates/desvios_content.html`
- **Líneas**: 2450
- **Contenido**: HTML + CSS inline + JavaScript inline

## Objetivo
Separar en archivos modulares para mejor mantenibilidad

## Estructura Nueva

```
static/
├── css/
│   └── desvios.css                 (Estilos CSS)
├── js/
│   ├── desvios-utils.js           ✅ CREADO (Utilidades generales)
│   ├── desvios-main.js            (Carga de contenido, tabla principal)
│   ├── desvios-modales.js         (Modales: ver, crear, editar, eliminar)
│   └── desvios-validacion.js      (Sistema de validación de imágenes)
```

## Pasos de Refactorización

### PASO 1: Extraer CSS ✅ PENDIENTE
- Extraer todos los `<style>` a `static/css/desvios.css`
- Incluir en HTML: `<link rel="stylesheet" href="/static/css/desvios.css">`

### PASO 2: Extraer JavaScript - Utilidades ✅ COMPLETADO
- ✅ `desvios-utils.js` creado con:
  - Formateo de fechas
  - Sistema de notificaciones
  - Validación de archivos
  - Manejo de botones y errores

### PASO 3: Extraer JavaScript - Main ⏳ SIGUIENTE
- `desvios-main.js` contendrá:
  - `cargarContenido()`
  - `cargarTablaReportes()`
  - `renderizarTabla()`
  - Paginación
  - Filtros

### PASO 4: Extraer JavaScript - Modales ⏳ PENDIENTE
- `desvios-modales.js` contendrá:
  - Modal Ver Detalles (`verReporte`, `cerrarModalVer`)
  - Modal Crear (`abrirModalCrear`, `crearReporte`)
  - Modal Editar (`abrirModalEditar`, `actualizarReporte`)
  - Modal Eliminar (`confirmarEliminar`)
  - Galería de imágenes y lightbox

### PASO 5: Extraer JavaScript - Validación ⏳ PENDIENTE
- `desvios-validacion.js` contendrá:
  - Modal Subir Levantamiento (Supervisor)
  - Modal Validar Levantamiento (Admin)
  - Funciones de aprobación/rechazo

### PASO 6: Limpiar HTML ⏳ PENDIENTE
- Eliminar todo CSS y JS inline
- Agregar referencias a archivos externos
- Mantener solo estructura HTML

## Beneficios Esperados
- ✅ Código más organizado y mantenible
- ✅ Mejor rendimiento (caché de archivos estáticos)
- ✅ Más fácil de debuggear
- ✅ Reutilizable en otras páginas
- ✅ Separación de responsabilidades

## Notas
- Mantener compatibilidad con funcionalidad actual
- No romper ninguna característica existente
- Probar cada paso antes de continuar
