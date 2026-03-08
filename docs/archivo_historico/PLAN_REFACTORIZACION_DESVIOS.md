# Plan de Refactorización: desvios_content.html

## 📊 Análisis Actual

- **Líneas totales**: 2,453
- **Problema**: Todo el JavaScript está inline en el HTML
- **Impacto**: Difícil de mantener, leer y debuggear

## 🎯 Objetivo

Separar el JavaScript en módulos organizados manteniendo la funcionalidad actual.

## 📁 Estructura Propuesta

```
static/js/
├── desvios/
│   ├── main.js                 # Inicialización y configuración
│   ├── modals.js               # Gestión de modales
│   ├── forms.js                # Manejo de formularios
│   ├── validation.js           # Validación de imágenes
│   ├── notifications.js        # Sistema de notificaciones
│   ├── table.js                # Gestión de tabla de reportes
│   ├── images.js               # Manejo de imágenes
│   └── utils.js                # Funciones utilitarias
```

## 🔧 Módulos a Crear

### 1. **main.js** - Inicialización
```javascript
// Variables globales
// Configuración inicial
// Event listeners principales
```

### 2. **modals.js** - Gestión de Modales
```javascript
// abrirModalNuevo()
// cerrarModalNuevo()
// abrirModalEditar()
// cerrarModalEditar()
// abrirModalSubirLevantamiento()
// cerrarModalSubirLevantamiento()
// abrirModalValidarLevantamiento()
// cerrarModalValidarLevantamiento()
// abrirModalVerDetalles()
// cerrarModalVerDetalles()
```

### 3. **forms.js** - Formularios
```javascript
// guardarReporte()
// actualizarReporte()
// subirImagenLevantamiento()
// cargarCatalogos()
```

### 4. **validation.js** - Validación
```javascript
// aprobarImagen()
// rechazarImagen()
// mostrarMotivoRechazo()
// abrirModalValidarLevantamiento()
// mostrarGaleriaValidacion()
```

### 5. **notifications.js** - Notificaciones
```javascript
// mostrarNotificacion()
// cerrarAlertaRechazo()
// verificarRechazo()
```

### 6. **table.js** - Tabla de Reportes
```javascript
// cargarPagina()
// aplicarFiltros()
// cambiarPorPagina()
// renderizarTabla()
```

### 7. **images.js** - Manejo de Imágenes
```javascript
// previewImages()
// cargarGaleriaImagenes()
// mostrarGaleriaImagenes()
// abrirLightbox()
// cerrarLightbox()
```

### 8. **utils.js** - Utilidades
```javascript
// formatearFechaLegible()
// validarArchivo()
// generarTimestamp()
```

## 📝 Pasos de Implementación

### Fase 1: Preparación
1. ✅ Crear estructura de carpetas
2. ✅ Crear archivos JS vacíos
3. ✅ Definir estructura de módulos

### Fase 2: Extracción
1. Extraer funciones de utilidades
2. Extraer funciones de modales
3. Extraer funciones de formularios
4. Extraer funciones de validación
5. Extraer funciones de notificaciones
6. Extraer funciones de tabla
7. Extraer funciones de imágenes

### Fase 3: Integración
1. Incluir scripts en el HTML
2. Verificar que todo funcione
3. Eliminar código duplicado
4. Optimizar imports

### Fase 4: Limpieza
1. Eliminar JavaScript inline del HTML
2. Mantener solo event handlers mínimos
3. Documentar funciones
4. Agregar comentarios

## 🎨 Ejemplo de Refactorización

### Antes (inline en HTML):
```html
<script>
function abrirModalNuevo() {
    document.getElementById('modalNuevo').classList.remove('hidden');
}
</script>
```

### Después (en modals.js):
```javascript
/**
 * Abre el modal para crear un nuevo reporte
 */
export function abrirModalNuevo() {
    const modal = document.getElementById('modalNuevo');
    if (modal) {
        modal.classList.remove('hidden');
    }
}
```

### En HTML:
```html
<script type="module" src="/static/js/desvios/main.js"></script>
```

## ⚠️ Consideraciones

1. **Compatibilidad**: Mantener compatibilidad con navegadores modernos
2. **Módulos ES6**: Usar import/export
3. **Scope**: Evitar contaminar el scope global
4. **Testing**: Facilitar pruebas unitarias
5. **Performance**: No afectar el rendimiento

## 📈 Beneficios Esperados

- ✅ Código más legible y mantenible
- ✅ Separación de responsabilidades
- ✅ Facilita debugging
- ✅ Permite reutilización de código
- ✅ Facilita testing
- ✅ Reduce tamaño del HTML
- ✅ Mejor organización

## 🚀 Resultado Final

**desvios_content.html**: ~800 líneas (solo HTML y estructura)
**JavaScript**: ~1,600 líneas distribuidas en 8 módulos organizados

---

**Estado**: Planificado
**Prioridad**: Media
**Tiempo estimado**: 2-3 horas
