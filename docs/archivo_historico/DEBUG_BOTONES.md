# Guía de Depuración - Botones No Funcionan

## ✅ Cambios Aplicados

1. **Console.log agregados** a todos los módulos para verificar carga
2. **Versión actualizada** con timestamp único: `1772784354`
3. **Funciones verificadas** - Todas están exportadas correctamente

## 🔍 Pasos de Depuración

### 1. Reiniciar Servidor
```bash
# Detener el servidor (Ctrl+C)
python app.py
```

### 2. Limpiar Caché COMPLETAMENTE

**Opción A - Borrar caché manualmente:**
1. Presiona `Ctrl + Shift + Delete`
2. Selecciona "Todo el tiempo"
3. Marca "Imágenes y archivos en caché"
4. Haz clic en "Borrar datos"

**Opción B - Ventana incógnito:**
1. Presiona `Ctrl + Shift + N`
2. Navega a `http://localhost:5000` (o tu URL)

**Opción C - Deshabilitar caché en DevTools:**
1. Abre DevTools (F12)
2. Ve a la pestaña "Network"
3. Marca la casilla "Disable cache"
4. Mantén DevTools abierto mientras navegas

### 3. Verificar Carga de Archivos

1. **Abre DevTools** (F12)
2. **Ve a la pestaña "Network"**
3. **Recarga la página** (Ctrl + Shift + R)
4. **Busca los archivos JavaScript:**
   - `desvios-utils.js?v=1772784354`
   - `desvios-main.js?v=1772784354`
   - `desvios-modales.js?v=1772784354`
   - `desvios-validacion.js?v=1772784354`

5. **Verifica el estado:**
   - ✅ Estado debe ser: `200 OK`
   - ❌ Si es `304 Not Modified` → Caché no se limpió
   - ❌ Si es `404 Not Found` → Archivo no existe
   - ❌ Si es `500 Server Error` → Error en el servidor

### 4. Verificar Consola

**En la pestaña "Console" deberías ver:**

```
✅ desvios-utils.js cargado
✅ desvios-main.js cargado
✅ desvios-modales.js cargado - Funciones disponibles: {verReporte: "function", abrirModalNuevo: "function", abrirModalEditar: "function"}
✅ desvios-validacion.js cargado
✅ Sistema modular cargado
📦 Módulos: utils, main, modales, validacion
👤 Rol actual: ADMINISTRADOR
```

**Si NO ves estos mensajes:**
- Los archivos NO se están cargando
- Hay un error de sintaxis que impide la ejecución
- El caché sigue activo

### 5. Verificar Funciones Disponibles

**En la consola, escribe:**

```javascript
// Verificar que las funciones existan
typeof window.verReporte
// Debe devolver: "function"

typeof window.abrirModalNuevo
// Debe devolver: "function"

typeof window.abrirModalEditar
// Debe devolver: "function"

typeof window.confirmarEliminar
// Debe devolver: "function"

// Listar todas las funciones disponibles
Object.keys(window).filter(k => k.startsWith('abrir') || k.startsWith('cerrar') || k.startsWith('ver'))
```

**Si devuelve "undefined":**
- Los archivos no se cargaron
- Hay un error de sintaxis
- El caché está interfiriendo

### 6. Verificar Errores

**En la consola, busca errores en rojo:**

- `ReferenceError: X is not defined` → La función no se cargó
- `SyntaxError` → Error de sintaxis en el archivo
- `Failed to load resource` → Archivo no encontrado

## 🐛 Problemas Comunes

### Problema 1: "ReferenceError: abrirModalNuevo is not defined"

**Causa:** El archivo `desvios-modales.js` no se cargó

**Solución:**
1. Verifica en Network que el archivo se cargue con 200 OK
2. Limpia caché completamente
3. Verifica que el archivo exista en `static/js/desvios-modales.js`

### Problema 2: Los archivos muestran 304 Not Modified

**Causa:** El navegador está usando caché

**Solución:**
1. Cierra TODAS las pestañas del navegador
2. Abre ventana incógnito
3. O usa "Disable cache" en DevTools

### Problema 3: Los console.log no aparecen

**Causa:** Los archivos no se están ejecutando

**Solución:**
1. Verifica que no haya errores de sintaxis
2. Abre cada archivo .js en el navegador directamente:
   - `http://localhost:5000/static/js/desvios-modales.js`
3. Si muestra error 404, el archivo no existe
4. Si muestra el código, el archivo existe pero no se está cargando en la página

### Problema 4: Funciones undefined solo en algunos botones

**Causa:** Algunos módulos no se cargaron

**Solución:**
1. Verifica en Network qué archivos se cargaron
2. Verifica en Console qué mensajes de "cargado" aparecen
3. Recarga la página varias veces

## 📋 Checklist de Verificación

- [ ] Servidor reiniciado
- [ ] Caché del navegador limpiado
- [ ] DevTools abierto en pestaña Network
- [ ] Página recargada con Ctrl + Shift + R
- [ ] Todos los archivos .js muestran 200 OK
- [ ] Todos los console.log aparecen en Console
- [ ] `typeof window.abrirModalNuevo` devuelve "function"
- [ ] `typeof window.verReporte` devuelve "function"
- [ ] No hay errores en rojo en Console

## 🔧 Solución Alternativa

Si después de todo esto los botones siguen sin funcionar, hay un problema más profundo. Prueba esto:

### Opción 1: Cargar funciones inline temporalmente

Agrega esto DESPUÉS de los scripts en el HTML:

```html
<script>
// Verificación de emergencia
setTimeout(function() {
    console.log('=== VERIFICACIÓN DE FUNCIONES ===');
    console.log('verReporte:', typeof window.verReporte);
    console.log('abrirModalNuevo:', typeof window.abrirModalNuevo);
    console.log('abrirModalEditar:', typeof window.abrirModalEditar);
    
    if (typeof window.abrirModalNuevo === 'undefined') {
        console.error('❌ FUNCIONES NO CARGADAS - Usando fallback');
        // Aquí podrías definir las funciones inline como fallback
    }
}, 1000);
</script>
```

### Opción 2: Restaurar backup

Si nada funciona, restaura el backup original:

```bash
cp templates/desvios_content.html.backup templates/desvios_content.html
python app.py
```

## 📞 Información para Soporte

Si necesitas ayuda, proporciona:

1. **Captura de pantalla de la pestaña Network** mostrando los archivos .js
2. **Captura de pantalla de la pestaña Console** mostrando los mensajes
3. **Resultado de** `typeof window.abrirModalNuevo` en la consola
4. **Navegador y versión** que estás usando

---

**Fecha**: 2026-03-06
**Versión**: 1772784354
**Estado**: En depuración
