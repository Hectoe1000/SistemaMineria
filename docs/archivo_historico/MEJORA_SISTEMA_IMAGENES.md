# Mejora del Sistema de Imágenes Múltiples
## Fecha: 06/03/2026

---

## 🎯 PROBLEMA IDENTIFICADO

### Situación Anterior:
1. ✅ Los formularios PERMITÍAN seleccionar múltiples imágenes (atributo `multiple`)
2. ❌ PERO solo se guardaba UNA imagen en los campos `Evidencia` y `EvidenciaLevantamiento`
3. ❌ Existía la tabla `tbl_imagen_registro` pero NO se usaba correctamente
4. ❌ El supervisor solo podía subir UNA imagen de levantamiento
5. ❌ El modal "Ver detalles" solo mostraba 1 imagen de cada tipo

---

## ✅ SOLUCIÓN IMPLEMENTADA

### 1. Backend - Endpoint de Obtener Imágenes (`app.py`)

**Archivo**: `app.py` - Línea ~409

**Cambios**:
- ✅ Ahora lee de la tabla `tbl_imagen_registro` usando `ImagenRegistroModel.obtener_imagenes()`
- ✅ Mantiene compatibilidad con datos antiguos (fallback a campos legacy)
- ✅ Retorna TODAS las imágenes, no solo una

```python
@app.route('/reporte/<int:id>/imagenes', methods=['GET'])
def obtener_imagenes_reporte(id):
    # Obtiene de tbl_imagen_registro
    imagenes_db = ImagenRegistroModel.obtener_imagenes(id)
    
    # Fallback a campos antiguos si no hay en la nueva tabla
    if not imagenes_db:
        # Lee Evidencia y EvidenciaLevantamiento
```

### 2. Backend - Endpoint Subir Levantamiento (`app.py`)

**Archivo**: `app.py` - Línea ~530

**Cambios**:
- ✅ Ahora acepta MÚLTIPLES archivos (`request.files.getlist('imagenes')`)
- ✅ Guarda todas las imágenes en `tbl_imagen_registro`
- ✅ Cambia el estado del reporte a PROCESO
- ✅ Retorna cantidad de imágenes subidas

```python
@app.route('/reporte/<int:id>/subir-levantamiento', methods=['POST'])
def subir_levantamiento(id):
    archivos = request.files.getlist('imagenes')
    
    # Guardar todas las imágenes
    rutas_guardadas = []
    for archivo in archivos:
        ruta = save_file_to_temp(archivo, 'levantamiento')
        rutas_guardadas.append(ruta)
    
    # Guardar en tbl_imagen_registro
    ImagenRegistroModel.agregar_multiples_imagenes(
        id_registro=id,
        tipo_imagen='LEVANTAMIENTO',
        rutas_archivos=rutas_guardadas
    )
```

### 3. Frontend - Modal Supervisor (`templates/desvios_content.html`)

**Archivo**: `templates/desvios_content.html` - Línea ~1346

**Cambios**:
- ✅ Input ahora tiene atributo `multiple`
- ✅ Muestra preview de TODAS las imágenes seleccionadas
- ✅ Permite eliminar imágenes del preview antes de subir
- ✅ Texto actualizado: "Subir Imágenes" (plural)

```html
<input type="file" id="imagenLevantamiento" accept="image/*" multiple
       onchange="previewImages(this, 'previewLevantamiento')"
       class="..." />

<div id="previewLevantamiento" class="image-preview-grid mb-4"></div>
```

### 4. Frontend - Función JavaScript (`templates/desvios_content.html`)

**Archivo**: `templates/desvios_content.html` - Línea ~1586

**Cambios**:
- ✅ Procesa TODOS los archivos seleccionados
- ✅ Valida cada archivo individualmente
- ✅ Envía todas las imágenes en un solo FormData
- ✅ Muestra progreso: "Subiendo X imagen(es)..."

```javascript
function subirImagenLevantamiento() {
    const files = fileInput.files;
    
    // Validar cada archivo
    for (let i = 0; i < files.length; i++) {
        // Validaciones...
    }
    
    // Agregar todas al FormData
    for (let i = 0; i < files.length; i++) {
        formData.append('imagenes', files[i]);
    }
}
```

### 5. Modelo - Nuevo Método (`models/registro.py`)

**Archivo**: `models/registro.py` - Línea ~162

**Cambios**:
- ✅ Agregado método `update_estado()` para cambiar solo el estado
- ✅ Usado cuando el supervisor sube imágenes (PENDIENTE → PROCESO)

```python
@staticmethod
def update_estado(registro_id, nuevo_estado):
    query = "UPDATE tbl_registro SET Estado = %s WHERE idRegistro = %s"
    cursor.execute(query, (nuevo_estado, registro_id))
```

---

## 📊 FUNCIONALIDADES MEJORADAS

### Para ADMINISTRADOR:
1. ✅ Crear reporte con MÚLTIPLES imágenes de evidencia
2. ✅ Crear reporte con MÚLTIPLES imágenes de levantamiento
3. ✅ Editar reporte y agregar MÁS imágenes
4. ✅ Ver TODAS las imágenes en galería en modal "Ver detalles"
5. ✅ Validar imágenes de levantamiento subidas por supervisores

### Para SUPERVISOR:
1. ✅ Subir MÚLTIPLES imágenes de levantamiento (antes solo 1)
2. ✅ Ver preview de todas las imágenes antes de subir
3. ✅ Eliminar imágenes del preview si se equivocó
4. ✅ El estado cambia automáticamente a PROCESO

### Para VISUALIZADOR:
1. ✅ Ver TODAS las imágenes en galería
2. ✅ Navegar entre imágenes con lightbox

---

## 🔄 COMPATIBILIDAD CON DATOS EXISTENTES

### Datos Antiguos (campos legacy):
- ✅ Los reportes con imágenes en `Evidencia` y `EvidenciaLevantamiento` siguen funcionando
- ✅ El sistema hace fallback automático si no encuentra imágenes en `tbl_imagen_registro`
- ✅ No se requiere migración de datos

### Datos Nuevos:
- ✅ Todas las imágenes nuevas se guardan en `tbl_imagen_registro`
- ✅ Soporte para múltiples imágenes por reporte
- ✅ Cada imagen tiene su propio registro con metadata

---

## 🗄️ ESTRUCTURA DE BASE DE DATOS

### Tabla: `tbl_imagen_registro`

```sql
CREATE TABLE tbl_imagen_registro (
    idImagen INT PRIMARY KEY AUTO_INCREMENT,
    idRegistro INT NOT NULL,
    TipoImagen ENUM('EVIDENCIA', 'LEVANTAMIENTO'),
    RutaArchivo VARCHAR(500),
    Descripcion VARCHAR(500),
    Orden INT DEFAULT 0,
    FechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idRegistro) REFERENCES tbl_registro(idRegistro)
);
```

### Stored Procedures Usados:
1. `sp_obtener_imagenes_registro` - Obtiene todas las imágenes de un reporte
2. `sp_agregar_imagen_registro` - Agrega una imagen
3. `sp_eliminar_imagen_registro` - Elimina una imagen
4. `sp_reordenar_imagenes` - Cambia el orden de visualización

---

## 📝 FLUJO DE TRABAJO ACTUALIZADO

### Flujo ADMINISTRADOR - Crear Reporte:
1. Selecciona múltiples imágenes de evidencia
2. Selecciona múltiples imágenes de levantamiento (opcional)
3. Ve preview de todas las imágenes
4. Puede eliminar imágenes del preview
5. Guarda el reporte
6. ✅ Todas las imágenes se guardan en `tbl_imagen_registro`

### Flujo SUPERVISOR - Subir Levantamiento:
1. Abre reporte en estado PENDIENTE
2. Click en botón "Subir imagen de levantamiento"
3. Selecciona MÚLTIPLES imágenes
4. Ve preview de todas
5. Puede eliminar del preview
6. Click "Subir Imágenes"
7. ✅ Todas se guardan en `tbl_imagen_registro`
8. ✅ Estado cambia a PROCESO automáticamente

### Flujo Ver Detalles:
1. Click en botón "Ver" de cualquier reporte
2. ✅ Se cargan TODAS las imágenes de `tbl_imagen_registro`
3. ✅ Se muestran en galería (grid 2 columnas)
4. Click en cualquier imagen abre lightbox
5. Navega entre imágenes con flechas

---

## 🧪 PRUEBAS RECOMENDADAS

### Prueba 1: Crear Reporte con Múltiples Imágenes
- [ ] Crear reporte con 3 imágenes de evidencia
- [ ] Crear reporte con 2 imágenes de levantamiento
- [ ] Verificar que todas se guardan
- [ ] Ver detalles y confirmar que se muestran todas

### Prueba 2: Supervisor Sube Múltiples Imágenes
- [ ] Login como SUPERVISOR
- [ ] Abrir reporte PENDIENTE
- [ ] Subir 4 imágenes de levantamiento
- [ ] Verificar que estado cambia a PROCESO
- [ ] Ver detalles y confirmar que se muestran todas

### Prueba 3: Compatibilidad con Datos Antiguos
- [ ] Ver reporte antiguo con imagen en campo legacy
- [ ] Verificar que se muestra correctamente
- [ ] Agregar más imágenes al mismo reporte
- [ ] Verificar que se muestran ambas (legacy + nuevas)

### Prueba 4: Editar Reporte
- [ ] Editar reporte existente
- [ ] Agregar 2 imágenes más de evidencia
- [ ] Guardar
- [ ] Verificar que se agregaron (no reemplazaron)

---

## ⚠️ NOTAS IMPORTANTES

1. **Límite de Tamaño**: Cada imagen puede ser máximo 16MB
2. **Formatos Soportados**: JPG, JPEG, PNG, WEBP
3. **Sin Límite de Cantidad**: Puedes subir tantas imágenes como necesites
4. **Orden de Imágenes**: Se mantiene el orden en que fueron seleccionadas
5. **Eliminación**: Al eliminar un reporte, se eliminan todas sus imágenes

---

## 🚀 PRÓXIMAS MEJORAS SUGERIDAS

1. **Drag & Drop**: Arrastrar y soltar imágenes
2. **Reordenar**: Cambiar orden de imágenes después de subirlas
3. **Eliminar Individual**: Eliminar imágenes específicas de un reporte
4. **Zoom**: Zoom en lightbox para ver detalles
5. **Descargar**: Descargar todas las imágenes en ZIP
6. **Comparar**: Vista lado a lado de evidencia vs levantamiento

---

## 📋 ARCHIVOS MODIFICADOS

1. ✅ `app.py` - Endpoints actualizados
2. ✅ `templates/desvios_content.html` - Modal y funciones JS
3. ✅ `models/registro.py` - Nuevo método update_estado
4. ✅ `models/imagen_registro.py` - Ya existía, sin cambios

---

## ✅ CHECKLIST DE IMPLEMENTACIÓN

- [x] Modificar endpoint GET `/reporte/<id>/imagenes`
- [x] Modificar endpoint POST `/reporte/<id>/subir-levantamiento`
- [x] Actualizar modal de supervisor para múltiples archivos
- [x] Actualizar función JavaScript `subirImagenLevantamiento()`
- [x] Agregar método `update_estado()` a RegistroModel
- [x] Mantener compatibilidad con datos legacy
- [x] Documentar cambios

---

**Estado**: ✅ IMPLEMENTADO  
**Fecha**: 06/03/2026  
**Versión**: 1.1.0  
**Requiere Pruebas**: SÍ
