# Plan de Refactorización Gradual - Opción 2

## 🎯 Estrategia

Extraer el JavaScript en **8 fases incrementales**, probando después de cada fase para asegurar que todo funciona correctamente.

---

## 📅 Fase 1: Utilidades (30 min) ⭐ EMPEZAR AQUÍ

### Funciones a Extraer
```javascript
// static/js/desvios/utils.js

/**
 * Formatea una fecha GMT a formato legible DD/MM/YYYY
 */
export function formatearFechaLegible(fechaGMT) {
    if (!fechaGMT) return 'N/A';
    const fecha = new Date(fechaGMT);
    const day = String(fecha.getDate()).padStart(2, '0');
    const month = String(fecha.getMonth() + 1).padStart(2, '0');
    const year = fecha.getFullYear();
    return `${day}/${month}/${year}`;
}

/**
 * Formatea una fecha GMT a formato YYYY-MM-DD para inputs
 */
export function formatearFecha(fechaGMT) {
    if (!fechaGMT) return '';
    const fecha = new Date(fechaGMT);
    const year = fecha.getFullYear();
    const month = String(fecha.getMonth() + 1).padStart(2, '0');
    const day = String(fecha.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}

/**
 * Valida que un archivo sea una imagen válida
 */
export function validarArchivo(file, maxSizeMB = 16) {
    if (!file.type.startsWith('image/')) {
        return { valido: false, error: 'El archivo no es una imagen válida' };
    }
    
    const maxSize = maxSizeMB * 1024 * 1024;
    if (file.size > maxSize) {
        return { valido: false, error: `La imagen no debe superar ${maxSizeMB}MB` };
    }
    
    return { valido: true };
}
```

### Cambios en HTML
```html
<!-- Al final del archivo, antes de </script> -->
<script type="module">
    import { formatearFechaLegible, formatearFecha, validarArchivo } from '/static/js/desvios/utils.js';
    
    // Hacer funciones globales para compatibilidad
    window.formatearFechaLegible = formatearFechaLegible;
    window.formatearFecha = formatearFecha;
    window.validarArchivo = validarArchivo;
</script>
```

### ✅ Prueba
1. Abrir modal "Ver detalles" → Verificar que las fechas se muestran correctamente
2. Editar un reporte → Verificar que las fechas se cargan bien

---

## 📅 Fase 2: Notificaciones (30 min)

### Funciones a Extraer
```javascript
// static/js/desvios/notifications.js

/**
 * Muestra una notificación toast
 */
export function mostrarNotificacion(mensaje, tipo = 'success') {
    const container = document.getElementById('toast-container');
    if (!container) return;
    
    const toast = document.createElement('div');
    toast.className = `pointer-events-auto transform transition-all duration-300 ease-in-out translate-x-full opacity-0 
                       max-w-md w-full bg-white dark:bg-gray-800 shadow-2xl rounded-xl overflow-hidden border-l-4 
                       ${tipo === 'success' ? 'border-green-500' : 'border-red-500'}`;
    
    const iconColor = tipo === 'success' ? 'text-green-500' : 'text-red-500';
    const bgColor = tipo === 'success' ? 'bg-green-50 dark:bg-green-900/20' : 'bg-red-50 dark:bg-red-900/20';
    
    toast.innerHTML = `
        <div class="p-4 flex items-start gap-3">
            <div class="flex-shrink-0 ${bgColor} rounded-lg p-2">
                <svg class="w-5 h-5 ${iconColor}" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    ${tipo === 'success' 
                        ? '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>'
                        : '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>'
                    }
                </svg>
            </div>
            <div class="flex-1">
                <p class="text-sm font-medium text-gray-900 dark:text-white">${mensaje}</p>
            </div>
            <button onclick="this.parentElement.parentElement.remove()" 
                    class="flex-shrink-0 text-gray-400 hover:text-gray-600 dark:hover:text-gray-300">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
            </button>
        </div>
    `;
    
    container.appendChild(toast);
    
    // Animar entrada
    setTimeout(() => {
        toast.classList.remove('translate-x-full', 'opacity-0');
    }, 100);
    
    // Auto-cerrar después de 5 segundos
    setTimeout(() => {
        toast.classList.add('translate-x-full', 'opacity-0');
        setTimeout(() => toast.remove(), 300);
    }, 5000);
}

/**
 * Cierra la alerta de rechazo
 */
export function cerrarAlertaRechazo() {
    const alerta = document.getElementById('alertaRechazo');
    if (alerta) {
        alerta.classList.add('hidden');
    }
}
```

### Cambios en HTML
```html
<script type="module">
    import { mostrarNotificacion, cerrarAlertaRechazo } from '/static/js/desvios/notifications.js';
    
    window.mostrarNotificacion = mostrarNotificacion;
    window.cerrarAlertaRechazo = cerrarAlertaRechazo;
</script>
```

### ✅ Prueba
1. Crear un reporte → Verificar notificación de éxito
2. Subir imagen → Verificar notificación
3. Rechazar imagen → Verificar que se cierra la alerta

---

## 📅 Fase 3: Gestión de Modales (1 hora)

### Funciones a Extraer
```javascript
// static/js/desvios/modals.js

export function abrirModalNuevo() { /* ... */ }
export function cerrarModalNuevo() { /* ... */ }
export function abrirModalEditar() { /* ... */ }
export function cerrarModalEditar() { /* ... */ }
export function abrirModalSubirLevantamiento(idReporte) { /* ... */ }
export function cerrarModalSubirLevantamiento() { /* ... */ }
export function abrirModalValidarLevantamiento(idReporte) { /* ... */ }
export function cerrarModalValidarLevantamiento() { /* ... */ }
export function cerrarModalVer() { /* ... */ }
```

### ✅ Prueba
1. Abrir/cerrar cada modal
2. Verificar que los datos se cargan correctamente
3. Verificar que se limpian al cerrar

---

## 📅 Fase 4: Manejo de Imágenes (1 hora)

### Funciones a Extraer
```javascript
// static/js/desvios/images.js

export function previewImages(input, previewId) { /* ... */ }
export function cargarGaleriaImagenes(id) { /* ... */ }
export function mostrarGaleriaImagenes(imagenes) { /* ... */ }
export function mostrarGaleriaValidacion() { /* ... */ }
export function abrirImagenGrande(ruta) { /* ... */ }
```

### ✅ Prueba
1. Subir imagen → Verificar preview
2. Ver detalles → Verificar galería
3. Validar → Verificar galería de validación

---

## 📅 Fase 5: Formularios (1 hora)

### Funciones a Extraer
```javascript
// static/js/desvios/forms.js

export function enviarFormularioNuevo(event) { /* ... */ }
export function enviarFormularioEditar(event) { /* ... */ }
export function subirImagenLevantamiento() { /* ... */ }
export function validarFormulario() { /* ... */ }
export function handleFormSubmit(event, tipo) { /* ... */ }
```

### ✅ Prueba
1. Crear reporte → Verificar que se guarda
2. Editar reporte → Verificar que se actualiza
3. Subir imagen → Verificar que se sube

---

## 📅 Fase 6: Validación (1 hora)

### Funciones a Extraer
```javascript
// static/js/desvios/validation.js

export function aprobarImagen() { /* ... */ }
export function rechazarImagen() { /* ... */ }
export function mostrarMotivoRechazo() { /* ... */ }
```

### ✅ Prueba
1. Aprobar imagen → Verificar cambio de estado
2. Rechazar imagen → Verificar motivo obligatorio
3. Verificar notificación al supervisor

---

## 📅 Fase 7: Gestión de Tabla (1 hora)

### Funciones a Extraer
```javascript
// static/js/desvios/table.js

export function cargarPagina(pagina) { /* ... */ }
export function cambiarPorPagina() { /* ... */ }
export function filtrarPorEstado() { /* ... */ }
export function verReporte(id) { /* ... */ }
export function editarReporte(id) { /* ... */ }
export function eliminarReporte(id, correlativo) { /* ... */ }
```

### ✅ Prueba
1. Cambiar página → Verificar paginación
2. Filtrar por estado → Verificar filtro
3. Ver/editar/eliminar → Verificar acciones

---

## 📅 Fase 8: Configuración e Inicialización (30 min)

### Funciones a Extraer
```javascript
// static/js/desvios/config.js
export const CONFIG = {
    MAX_FILE_SIZE_MB: 16,
    ALLOWED_IMAGE_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
    TOAST_DURATION: 5000
};

export let reporteIdActual = null;
export let imagenesPendientesActuales = [];

// static/js/desvios/main.js
import * as utils from './utils.js';
import * as notifications from './notifications.js';
import * as modals from './modals.js';
// ... etc

// Exponer funciones globalmente
Object.assign(window, {
    ...utils,
    ...notifications,
    ...modals,
    // ... etc
});

// Event listeners
document.addEventListener('DOMContentLoaded', function() {
    // Inicialización
});
```

### ✅ Prueba Final
1. Probar TODAS las funcionalidades
2. Verificar en diferentes navegadores
3. Verificar consola sin errores

---

## 📊 Resumen de Distribución

| Fase | Módulo | Funciones | Tiempo | Complejidad |
|------|--------|-----------|--------|-------------|
| 1 | utils.js | 3 | 30 min | Baja |
| 2 | notifications.js | 2 | 30 min | Baja |
| 3 | modals.js | 9 | 1 hora | Media |
| 4 | images.js | 5 | 1 hora | Media |
| 5 | forms.js | 5 | 1 hora | Media |
| 6 | validation.js | 3 | 1 hora | Media |
| 7 | table.js | 6 | 1 hora | Media |
| 8 | config.js + main.js | - | 30 min | Baja |
| **TOTAL** | **8 módulos** | **33 funciones** | **6.5 horas** | - |

---

## 🎯 Ventajas de Este Enfoque

1. **Bajo Riesgo**: Cada fase es independiente y se puede probar
2. **Reversible**: Si algo falla, solo afecta una fase
3. **Incremental**: Puedes pausar y continuar cuando quieras
4. **Aprendizaje**: Entiendes mejor el código al refactorizarlo
5. **Flexible**: Puedes ajustar el orden según prioridades

---

## 📝 Checklist por Fase

Después de cada fase:
- [ ] Código extraído a módulo
- [ ] Importado en HTML
- [ ] Funciones expuestas globalmente
- [ ] Probado en navegador
- [ ] Sin errores en consola
- [ ] Funcionalidad verificada
- [ ] Commit en Git (recomendado)

---

## 🚀 Cómo Empezar

1. **Crear archivo**: `static/js/desvios/utils.js`
2. **Copiar funciones** de utilidades del HTML
3. **Agregar exports**
4. **Importar en HTML**
5. **Probar**
6. **Eliminar código duplicado del HTML**
7. **Continuar con siguiente fase**

---

**¿Quieres que empiece con la Fase 1 (Utilidades)?**

Es la más sencilla y te dará una idea clara de cómo funciona el proceso.
