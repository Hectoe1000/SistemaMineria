# Tasks: Control de Acceso por Roles y Flujo de Validación

**Feature:** control-acceso-roles  
**Fecha:** 2026-03-05  
**Estado:** Ready for Implementation  
**Workflow:** Requirements-First

---

## Overview

Este documento desglosa la implementación del sistema de control de acceso por roles en tareas específicas y ejecutables. Cada tarea incluye criterios de aceptación claros y está ordenada por dependencias.

---

## Task Dependencies

```
FASE 1: Base de Datos
├── Task 1.1: Crear tabla tbl_imagenes_pendientes
└── Task 1.2: Crear Stored Procedures (6 SPs)

FASE 2: Backend - Modelos
├── Task 2.1: Crear modelo ImagenPendienteModel
└── Task 2.2: Crear decorador @role_required

FASE 3: Backend - Rutas
├── Task 3.1: Ruta POST /reporte/<id>/subir-levantamiento
├── Task 3.2: Ruta POST /reporte/<id>/aprobar-levantamiento
├── Task 3.3: Ruta POST /reporte/<id>/rechazar-levantamiento
├── Task 3.4: Ruta GET /reportes/pendientes-validacion
└── Task 3.5: Actualizar ruta GET /desvios-ambientales con permisos

FASE 4: Frontend - UI
├── Task 4.1: Crear modal de subir levantamiento (Supervisor)
├── Task 4.2: Crear modal de validación (Admin)
├── Task 4.3: Renderizado condicional de botones por rol
└── Task 4.4: Indicador de reportes pendientes en dashboard

FASE 5: Testing
├── Task 5.1: Tests unitarios de Stored Procedures
├── Task 5.2: Tests de rutas Flask
└── Task 5.3: Tests de integración del flujo completo
```

---

## FASE 1: Base de Datos

### Task 1.1: Crear tabla tbl_imagenes_pendientes

**Prioridad:** Alta  
**Estimación:** 30 minutos  
**Dependencias:** Ninguna

**Descripción:**
Crear la tabla `tbl_imagenes_pendientes` para almacenar imágenes de levantamiento que están pendientes de validación por el administrador.

**Archivos a modificar:**
- `database.sql` (agregar CREATE TABLE)

**Implementación:**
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
    INDEX idx_registro (idRegistro),
    INDEX idx_fecha_subida (FechaSubida)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Criterios de Aceptación:**
- [ ] Tabla creada exitosamente en la base de datos
- [ ] Foreign Keys funcionan correctamente
- [ ] Índices creados para optimizar consultas
- [ ] Estado por defecto es 'PENDIENTE'
- [ ] FechaSubida se auto-genera con CURRENT_TIMESTAMP

**Verificación:**
```sql
DESCRIBE tbl_imagenes_pendientes;
SHOW INDEX FROM tbl_imagenes_pendientes;
```

---

### Task 1.2: Crear Stored Procedures para validación de imágenes

**Prioridad:** Alta  
**Estimación:** 2 horas  
**Dependencias:** Task 1.1

**Descripción:**
Crear 6 Stored Procedures optimizados para baja conectividad que manejen el flujo completo de validación de imágenes.

**Archivos a modificar:**
- `database/stored_procedures.sql`

**Stored Procedures a crear:**

1. **sp_subir_imagen_levantamiento**
   - Valida que reporte esté en PENDIENTE
   - Inserta en tbl_imagenes_pendientes
   - Cambia estado a PROCESO
   - Retorna datos completos

2. **sp_aprobar_imagen_levantamiento**
   - Valida que imagen esté en PENDIENTE
   - Actualiza EvidenciaLevantamiento
   - Cambia estado a CULMINADO
   - Marca imagen como APROBADA

3. **sp_rechazar_imagen_levantamiento**
   - Valida que imagen esté en PENDIENTE
   - Cambia estado a PENDIENTE
   - Marca imagen como RECHAZADA
   - Retorna ruta para eliminación física

4. **sp_obtener_reportes_con_permisos**
   - Obtiene reportes con permisos calculados según rol
   - Incluye indicadores de imágenes pendientes
   - Soporta filtros y paginación

5. **sp_obtener_imagenes_pendientes_validacion**
   - Lista imágenes pendientes para admin
   - JOIN con datos del reporte y usuario

6. **sp_obtener_detalle_reporte_con_permisos**
   - Detalle completo del reporte
   - Permisos según rol
   - Imágenes pendientes si existen

**Criterios de Aceptación:**
- [ ] Los 6 SPs se crean sin errores
- [ ] Cada SP maneja transacciones (BEGIN/COMMIT/ROLLBACK)
- [ ] Validaciones de estado funcionan correctamente
- [ ] Retornan datos completos en un solo resultado
- [ ] Manejo de errores con EXIT HANDLER
- [ ] Parámetros OUT funcionan correctamente

**Verificación:**
```sql
-- Listar SPs creados
SHOW PROCEDURE STATUS WHERE Db = 'sistema_reportes';

-- Probar cada SP
CALL sp_subir_imagen_levantamiento(1, 'test.jpg', 1, @success, @mensaje);
SELECT @success, @mensaje;
```

---

## FASE 2: Backend - Modelos

### Task 2.1: Crear modelo ImagenPendienteModel

**Prioridad:** Alta  
**Estimación:** 1 hora  
**Dependencias:** Task 1.1, Task 1.2

**Descripción:**
Crear el modelo Python para interactuar con la tabla `tbl_imagenes_pendientes` y los Stored Procedures de validación.

**Archivos a crear:**
- `models/imagen_pendiente.py`

**Métodos a implementar:**

```python
class ImagenPendienteModel:
    @staticmethod
    def subir_imagen(id_registro, ruta_archivo, id_usuario_subio):
        """Llama a sp_subir_imagen_levantamiento"""
        
    @staticmethod
    def aprobar_imagen(id_imagen_pendiente, id_usuario_valido):
        """Llama a sp_aprobar_imagen_levantamiento"""
        
    @staticmethod
    def rechazar_imagen(id_imagen_pendiente, id_usuario_valido, motivo=None):
        """Llama a sp_rechazar_imagen_levantamiento"""
        
    @staticmethod
    def obtener_pendientes_validacion():
        """Llama a sp_obtener_imagenes_pendientes_validacion"""
        
    @staticmethod
    def obtener_por_registro(id_registro):
        """Obtiene imagen pendiente de un reporte específico"""
```

**Criterios de Aceptación:**
- [ ] Archivo creado en `models/imagen_pendiente.py`
- [ ] Todos los métodos implementados
- [ ] Cada método llama al SP correspondiente
- [ ] Manejo de errores con try/except
- [ ] Retorna datos en formato dict/list
- [ ] Documentación en docstrings

**Verificación:**
```python
# Test básico
from models.imagen_pendiente import ImagenPendienteModel

# Probar subir imagen
resultado = ImagenPendienteModel.subir_imagen(1, 'test.jpg', 1)
print(resultado)
```

---

### Task 2.2: Crear decorador @role_required

**Prioridad:** Alta  
**Estimación:** 45 minutos  
**Dependencias:** Ninguna

**Descripción:**
Crear un decorador para proteger rutas según el rol del usuario. Debe verificar que el usuario tenga uno de los roles permitidos.

**Archivos a modificar:**
- `app.py` (agregar decorador después de `login_required`)

**Implementación:**

```python
def role_required(*roles):
    """
    Decorator to restrict access based on user role
    Usage: @role_required('ADMINISTRADOR', 'SUPERVISOR')
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if 'user_id' not in session:
                return redirect(url_for('login'))
            
            user_role = session.get('rol', 'VISUALIZADOR')
            
            if user_role not in roles:
                flash('No tienes permisos para acceder a esta función', 'error')
                return redirect(url_for('dashboard'))
            
            return f(*args, **kwargs)
        return decorated_function
    return decorator
```

**Criterios de Aceptación:**
- [ ] Decorador implementado en `app.py`
- [ ] Verifica que usuario esté autenticado
- [ ] Verifica que rol esté en la lista permitida
- [ ] Redirige a dashboard si no tiene permisos
- [ ] Muestra mensaje flash de error
- [ ] Funciona con múltiples roles

**Verificación:**
```python
# Aplicar a una ruta de prueba
@app.route('/test-admin')
@login_required
@role_required('ADMINISTRADOR')
def test_admin():
    return "Solo admins"
```

---

## FASE 3: Backend - Rutas

### Task 3.1: Ruta POST /reporte/<id>/subir-levantamiento

**Prioridad:** Alta  
**Estimación:** 1 hora  
**Dependencias:** Task 2.1, Task 2.2

**Descripción:**
Crear ruta para que el SUPERVISOR suba imágenes de levantamiento. Solo accesible para reportes en estado PENDIENTE.

**Archivos a modificar:**
- `app.py`

**Implementación:**

```python
@app.route('/reporte/<int:id>/subir-levantamiento', methods=['POST'])
@login_required
@role_required('SUPERVISOR')
def subir_levantamiento(id):
    """Supervisor sube imagen de levantamiento"""
    try:
        # Verificar que el reporte existe
        reporte = RegistroModel.get_by_id(id)
        if not reporte:
            return jsonify({'error': 'Reporte no encontrado'}), 404
        
        # Verificar que esté en PENDIENTE
        if reporte['Estado'] != 'PENDIENTE':
            return jsonify({'error': 'Solo se puede subir imagen en reportes PENDIENTES'}), 400
        
        # Manejar archivo
        if 'imagen' not in request.files:
            return jsonify({'error': 'No se envió imagen'}), 400
        
        archivo = request.files['imagen']
        if archivo.filename == '':
            return jsonify({'error': 'Archivo vacío'}), 400
        
        # Guardar en carpeta temporal
        ruta = handle_image_upload(archivo, 'levantamiento_temp')
        
        # Llamar al SP
        from models.imagen_pendiente import ImagenPendienteModel
        resultado = ImagenPendienteModel.subir_imagen(
            id_registro=id,
            ruta_archivo=ruta,
            id_usuario_subio=session['user_id']
        )
        
        return jsonify({
            'success': True,
            'mensaje': 'Imagen subida exitosamente. Estado cambiado a PROCESO',
            'reporte': resultado
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500
```

**Criterios de Aceptación:**
- [ ] Ruta creada y protegida con @role_required('SUPERVISOR')
- [ ] Valida que reporte existe
- [ ] Valida que estado sea PENDIENTE
- [ ] Valida que se envió archivo
- [ ] Guarda imagen en carpeta temporal
- [ ] Llama al SP correctamente
- [ ] Retorna JSON con datos completos
- [ ] Manejo de errores apropiado

**Verificación:**
```bash
# Test con curl
curl -X POST http://localhost:5000/reporte/1/subir-levantamiento \
  -F "imagen=@test.jpg" \
  -H "Cookie: session=..."
```

---

### Task 3.2: Ruta POST /reporte/<id>/aprobar-levantamiento

**Prioridad:** Alta  
**Estimación:** 1 hora  
**Dependencias:** Task 2.1, Task 2.2

**Descripción:**
Crear ruta para que el ADMINISTRADOR apruebe imágenes de levantamiento. Mueve la imagen a carpeta definitiva.

**Archivos a modificar:**
- `app.py`

**Implementación:**

```python
@app.route('/reporte/<int:id>/aprobar-levantamiento', methods=['POST'])
@login_required
@role_required('ADMINISTRADOR')
def aprobar_levantamiento(id):
    """Admin aprueba imagen de levantamiento"""
    try:
        data = request.get_json()
        id_imagen = data.get('id_imagen_pendiente')
        
        if not id_imagen:
            return jsonify({'error': 'ID de imagen requerido'}), 400
        
        # Llamar al SP
        from models.imagen_pendiente import ImagenPendienteModel
        resultado = ImagenPendienteModel.aprobar_imagen(
            id_imagen_pendiente=id_imagen,
            id_usuario_valido=session['user_id']
        )
        
        # Mover archivo de temp/ a uploads/
        if resultado.get('success'):
            ruta_temp = resultado.get('ruta_archivo')
            if ruta_temp and 'temp' in ruta_temp:
                ruta_definitiva = ruta_temp.replace('_temp', '')
                import shutil
                shutil.move(ruta_temp, ruta_definitiva)
        
        return jsonify({
            'success': True,
            'mensaje': 'Imagen aprobada. Estado cambiado a CULMINADO',
            'reporte': resultado
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500
```

**Criterios de Aceptación:**
- [ ] Ruta creada y protegida con @role_required('ADMINISTRADOR')
- [ ] Valida que se envió id_imagen_pendiente
- [ ] Llama al SP correctamente
- [ ] Mueve archivo de temp/ a uploads/
- [ ] Retorna JSON con datos completos
- [ ] Manejo de errores apropiado

---

### Task 3.3: Ruta POST /reporte/<id>/rechazar-levantamiento

**Prioridad:** Alta  
**Estimación:** 1 hora  
**Dependencias:** Task 2.1, Task 2.2

**Descripción:**
Crear ruta para que el ADMINISTRADOR rechace imágenes de levantamiento. Elimina la imagen del servidor.

**Archivos a modificar:**
- `app.py`

**Implementación:**

```python
@app.route('/reporte/<int:id>/rechazar-levantamiento', methods=['POST'])
@login_required
@role_required('ADMINISTRADOR')
def rechazar_levantamiento(id):
    """Admin rechaza imagen de levantamiento"""
    try:
        data = request.get_json()
        id_imagen = data.get('id_imagen_pendiente')
        motivo = data.get('motivo', None)
        
        if not id_imagen:
            return jsonify({'error': 'ID de imagen requerido'}), 400
        
        # Llamar al SP
        from models.imagen_pendiente import ImagenPendienteModel
        resultado = ImagenPendienteModel.rechazar_imagen(
            id_imagen_pendiente=id_imagen,
            id_usuario_valido=session['user_id'],
            motivo=motivo
        )
        
        # Eliminar archivo físico
        if resultado.get('success'):
            ruta_archivo = resultado.get('ruta_archivo')
            if ruta_archivo:
                delete_file(ruta_archivo)
        
        return jsonify({
            'success': True,
            'mensaje': 'Imagen rechazada. Estado cambiado a PENDIENTE',
            'reporte': resultado
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500
```

**Criterios de Aceptación:**
- [ ] Ruta creada y protegida con @role_required('ADMINISTRADOR')
- [ ] Valida que se envió id_imagen_pendiente
- [ ] Acepta motivo opcional
- [ ] Llama al SP correctamente
- [ ] Elimina archivo físico del servidor
- [ ] Retorna JSON con datos completos
- [ ] Manejo de errores apropiado

---

### Task 3.4: Ruta GET /reportes/pendientes-validacion

**Prioridad:** Media  
**Estimación:** 30 minutos  
**Dependencias:** Task 2.1, Task 2.2

**Descripción:**
Crear ruta para que el ADMINISTRADOR obtenga la lista de imágenes pendientes de validación.

**Archivos a modificar:**
- `app.py`

**Implementación:**

```python
@app.route('/reportes/pendientes-validacion')
@login_required
@role_required('ADMINISTRADOR')
def pendientes_validacion():
    """Admin obtiene lista de imágenes pendientes"""
    try:
        from models.imagen_pendiente import ImagenPendienteModel
        pendientes = ImagenPendienteModel.obtener_pendientes_validacion()
        
        return jsonify({
            'success': True,
            'total': len(pendientes),
            'pendientes': pendientes
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500
```

**Criterios de Aceptación:**
- [ ] Ruta creada y protegida con @role_required('ADMINISTRADOR')
- [ ] Llama al SP correctamente
- [ ] Retorna lista completa de pendientes
- [ ] Incluye datos del reporte y usuario
- [ ] Retorna JSON con total y lista

---

### Task 3.5: Actualizar ruta GET /desvios-ambientales con permisos

**Prioridad:** Alta  
**Estimación:** 1.5 horas  
**Dependencias:** Task 2.2

**Descripción:**
Modificar la ruta existente para calcular permisos según el rol del usuario y redirigir a SUPERVISOR directamente a la tabla.

**Archivos a modificar:**
- `app.py` (función `_list_reportes`)

**Cambios a realizar:**

1. Agregar redirección para SUPERVISOR:
```python
@app.route('/dashboard')
@login_required
def dashboard():
    """Main dashboard - Full page"""
    # Redirigir SUPERVISOR a tabla de reportes
    if session.get('rol') == 'SUPERVISOR':
        return redirect(url_for('desvios_ambientales'))
    
    seccion = request.args.get('seccion', 'dashboard')
    return render_template('base.html', usuario=session.get('usuario'), seccion_inicial=seccion)
```

2. Pasar rol a template:
```python
def _list_reportes():
    # ... código existente ...
    
    return render_template('desvios_content.html', 
                         usuario=session.get('usuario'),
                         rol=session.get('rol'),  # NUEVO
                         reportes=reportes,
                         estados=estados,
                         # ... resto de parámetros ...
                         )
```

**Criterios de Aceptación:**
- [ ] SUPERVISOR es redirigido automáticamente a tabla
- [ ] Rol se pasa al template
- [ ] ADMINISTRADOR accede normalmente al dashboard
- [ ] No hay errores en la redirección

---

## FASE 4: Frontend - UI

### Task 4.1: Crear modal de subir levantamiento (Supervisor)

**Prioridad:** Alta  
**Estimación:** 2 horas  
**Dependencias:** Task 3.1

**Descripción:**
Crear modal para que el SUPERVISOR suba imágenes de levantamiento. Incluye drag & drop y preview.

**Archivos a modificar:**
- `templates/desvios_content.html`

**Componentes a agregar:**

1. **Modal HTML:**
```html
<!-- Modal Subir Levantamiento -->
<div id="modalSubirLevantamiento" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm z-50 flex items-center justify-center p-4">
    <div class="bg-white dark:bg-gray-800 rounded-2xl shadow-2xl max-w-2xl w-full">
        <div class="bg-gradient-to-r from-blue-600 to-blue-700 px-6 py-5 flex justify-between items-center">
            <h3 class="text-2xl font-bold text-white">📤 Subir Imagen de Levantamiento</h3>
            <button onclick="cerrarModalSubirLevantamiento()" class="text-white/80 hover:text-white">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>
        
        <div class="p-6">
            <div id="dropZone" class="border-2 border-dashed border-gray-300 rounded-xl p-8 text-center cursor-pointer hover:border-blue-500 transition-colors">
                <svg class="w-16 h-16 mx-auto text-gray-400 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"/>
                </svg>
                <p class="text-gray-600 mb-2">Arrastra la imagen aquí o haz click para seleccionar</p>
                <p class="text-sm text-gray-400">JPG, JPEG, PNG (máx. 5MB)</p>
                <input type="file" id="inputImagenLevantamiento" accept="image/*" class="hidden">
            </div>
            
            <div id="previewContainer" class="hidden mt-4">
                <img id="previewImagen" class="w-full rounded-xl" />
            </div>
            
            <div class="mt-6 flex gap-3">
                <button onclick="subirImagenLevantamiento()" class="flex-1 bg-blue-600 text-white px-6 py-3 rounded-xl font-semibold hover:bg-blue-700 transition-colors">
                    📤 Subir Imagen
                </button>
                <button onclick="cerrarModalSubirLevantamiento()" class="px-6 py-3 border border-gray-300 rounded-xl hover:bg-gray-50 transition-colors">
                    Cancelar
                </button>
            </div>
        </div>
    </div>
</div>
```

2. **JavaScript:**
```javascript
let idReporteActual = null;
let archivoSeleccionado = null;

function abrirModalSubirLevantamiento(idReporte) {
    idReporteActual = idReporte;
    document.getElementById('modalSubirLevantamiento').classList.remove('hidden');
    
    // Setup drag & drop
    const dropZone = document.getElementById('dropZone');
    const input = document.getElementById('inputImagenLevantamiento');
    
    dropZone.onclick = () => input.click();
    
    input.onchange = (e) => {
        const file = e.target.files[0];
        if (file) mostrarPreview(file);
    };
    
    dropZone.ondragover = (e) => {
        e.preventDefault();
        dropZone.classList.add('border-blue-500');
    };
    
    dropZone.ondragleave = () => {
        dropZone.classList.remove('border-blue-500');
    };
    
    dropZone.ondrop = (e) => {
        e.preventDefault();
        dropZone.classList.remove('border-blue-500');
        const file = e.dataTransfer.files[0];
        if (file) mostrarPreview(file);
    };
}

function mostrarPreview(file) {
    archivoSeleccionado = file;
    const reader = new FileReader();
    reader.onload = (e) => {
        document.getElementById('previewImagen').src = e.target.result;
        document.getElementById('previewContainer').classList.remove('hidden');
    };
    reader.readAsDataURL(file);
}

async function subirImagenLevantamiento() {
    if (!archivoSeleccionado) {
        mostrarToast('Por favor selecciona una imagen', 'error');
        return;
    }
    
    const formData = new FormData();
    formData.append('imagen', archivoSeleccionado);
    
    try {
        const response = await fetch(`/reporte/${idReporteActual}/subir-levantamiento`, {
            method: 'POST',
            body: formData
        });
        
        const data = await response.json();
        
        if (data.success) {
            mostrarToast('Imagen subida exitosamente. Estado cambiado a PROCESO', 'success');
            cerrarModalSubirLevantamiento();
            location.reload();
        } else {
            mostrarToast(data.error || 'Error al subir imagen', 'error');
        }
    } catch (error) {
        mostrarToast('Error de conexión', 'error');
    }
}

function cerrarModalSubirLevantamiento() {
    document.getElementById('modalSubirLevantamiento').classList.add('hidden');
    document.getElementById('previewContainer').classList.add('hidden');
    document.getElementById('inputImagenLevantamiento').value = '';
    archivoSeleccionado = null;
}
```

**Criterios de Aceptación:**
- [ ] Modal se abre correctamente
- [ ] Drag & drop funciona
- [ ] Click para seleccionar funciona
- [ ] Preview de imagen se muestra
- [ ] Validación de formato (JPG, PNG)
- [ ] Validación de tamaño (5MB)
- [ ] Llamada AJAX funciona
- [ ] Muestra toast de éxito/error
- [ ] Recarga tabla después de subir

---

### Task 4.2: Crear modal de validación (Admin)

**Prioridad:** Alta  
**Estimación:** 2 horas  
**Dependencias:** Task 3.2, Task 3.3

**Descripción:**
Crear modal para que el ADMINISTRADOR valide (apruebe o rechace) imágenes de levantamiento.

**Archivos a modificar:**
- `templates/desvios_content.html`

**Componentes a agregar:**

1. **Modal HTML:**
```html
<!-- Modal Validar Levantamiento -->
<div id="modalValidarLevantamiento" class="hidden fixed inset-0 bg-black/60 backdrop-blur-sm z-50 flex items-center justify-center p-4">
    <div class="bg-white dark:bg-gray-800 rounded-2xl shadow-2xl max-w-3xl w-full">
        <div class="bg-gradient-to-r from-emerald-600 to-green-700 px-6 py-5 flex justify-between items-center">
            <h3 class="text-2xl font-bold text-white">✅ Validar Imagen de Levantamiento</h3>
            <button onclick="cerrarModalValidar()" class="text-white/80 hover:text-white">
                <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>
        
        <div class="p-6">
            <!-- Información del reporte -->
            <div class="bg-gray-50 dark:bg-gray-700 rounded-xl p-4 mb-4">
                <h4 class="font-semibold text-gray-900 dark:text-white mb-2">Información del Reporte</h4>
                <div class="grid grid-cols-2 gap-3 text-sm">
                    <div>
                        <span class="text-gray-500">Código:</span>
                        <span id="validarCodigo" class="font-medium ml-2"></span>
                    </div>
                    <div>
                        <span class="text-gray-500">Estado:</span>
                        <span id="validarEstado" class="font-medium ml-2"></span>
                    </div>
                    <div class="col-span-2">
                        <span class="text-gray-500">Descripción:</span>
                        <p id="validarDescripcion" class="font-medium mt-1"></p>
                    </div>
                </div>
            </div>
            
            <!-- Información de la imagen -->
            <div class="bg-blue-50 dark:bg-blue-900/20 rounded-xl p-4 mb-4">
                <h4 class="font-semibold text-gray-900 dark:text-white mb-2">Información de la Imagen</h4>
                <div class="grid grid-cols-2 gap-3 text-sm">
                    <div>
                        <span class="text-gray-500">Subida por:</span>
                        <span id="validarUsuario" class="font-medium ml-2"></span>
                    </div>
                    <div>
                        <span class="text-gray-500">Fecha:</span>
                        <span id="validarFecha" class="font-medium ml-2"></span>
                    </div>
                </div>
            </div>
            
            <!-- Imagen -->
            <div class="mb-4">
                <img id="validarImagen" class="w-full rounded-xl border-2 border-gray-200" />
            </div>
            
            <!-- Motivo de rechazo (opcional) -->
            <div id="motivoRechazoContainer" class="hidden mb-4">
                <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                    Motivo del rechazo (opcional)
                </label>
                <textarea id="motivoRechazo" rows="3" 
                          class="w-full px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-red-500"
                          placeholder="Explica por qué rechazas esta imagen..."></textarea>
            </div>
            
            <!-- Botones de acción -->
            <div class="flex gap-3">
                <button onclick="aprobarImagen()" 
                        class="flex-1 bg-green-600 text-white px-6 py-3 rounded-xl font-semibold hover:bg-green-700 transition-colors flex items-center justify-center gap-2">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/>
                    </svg>
                    Aprobar
                </button>
                <button onclick="mostrarMotivoRechazo()" 
                        class="flex-1 bg-red-600 text-white px-6 py-3 rounded-xl font-semibold hover:bg-red-700 transition-colors flex items-center justify-center gap-2">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                    </svg>
                    Rechazar
                </button>
                <button onclick="cerrarModalValidar()" 
                        class="px-6 py-3 border border-gray-300 rounded-xl hover:bg-gray-50 transition-colors">
                    Cancelar
                </button>
            </div>
            
            <!-- Botón confirmar rechazo (oculto inicialmente) -->
            <button id="btnConfirmarRechazo" onclick="rechazarImagen()" 
                    class="hidden w-full mt-3 bg-red-600 text-white px-6 py-3 rounded-xl font-semibold hover:bg-red-700 transition-colors">
                Confirmar Rechazo
            </button>
        </div>
    </div>
</div>
```

2. **JavaScript:**
```javascript
let idImagenPendiente = null;

async function abrirModalValidar(idReporte) {
    try {
        // Obtener datos del reporte con imagen pendiente
        const response = await fetch(`/reporte/${idReporte}`);
        const reporte = await response.json();
        
        // Obtener imagen pendiente
        const respImagen = await fetch(`/reporte/${idReporte}/imagen-pendiente`);
        const imagen = await respImagen.json();
        
        if (!imagen.idImagenPendiente) {
            mostrarToast('No hay imagen pendiente para este reporte', 'error');
            return;
        }
        
        idImagenPendiente = imagen.idImagenPendiente;
        
        // Llenar datos del modal
        document.getElementById('validarCodigo').textContent = reporte.Codigo;
        document.getElementById('validarEstado').textContent = reporte.Estado;
        document.getElementById('validarDescripcion').textContent = reporte.Descripcion;
        document.getElementById('validarUsuario').textContent = imagen.UsuarioSubioDni;
        document.getElementById('validarFecha').textContent = imagen.FechaSubida;
        document.getElementById('validarImagen').src = '/' + imagen.RutaArchivo;
        
        document.getElementById('modalValidarLevantamiento').classList.remove('hidden');
    } catch (error) {
        mostrarToast('Error al cargar datos', 'error');
    }
}

function mostrarMotivoRechazo() {
    document.getElementById('motivoRechazoContainer').classList.remove('hidden');
    document.getElementById('btnConfirmarRechazo').classList.remove('hidden');
}

async function aprobarImagen() {
    if (!confirm('¿Estás seguro de aprobar esta imagen? El estado cambiará a CULMINADO.')) {
        return;
    }
    
    try {
        const response = await fetch(`/reporte/${idReporteActual}/aprobar-levantamiento`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({id_imagen_pendiente: idImagenPendiente})
        });
        
        const data = await response.json();
        
        if (data.success) {
            mostrarToast('Imagen aprobada exitosamente', 'success');
            cerrarModalValidar();
            location.reload();
        } else {
            mostrarToast(data.error || 'Error al aprobar', 'error');
        }
    } catch (error) {
        mostrarToast('Error de conexión', 'error');
    }
}

async function rechazarImagen() {
    const motivo = document.getElementById('motivoRechazo').value;
    
    if (!confirm('¿Estás seguro de rechazar esta imagen? El estado volverá a PENDIENTE.')) {
        return;
    }
    
    try {
        const response = await fetch(`/reporte/${idReporteActual}/rechazar-levantamiento`, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({
                id_imagen_pendiente: idImagenPendiente,
                motivo: motivo
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            mostrarToast('Imagen rechazada. Estado cambiado a PENDIENTE', 'success');
            cerrarModalValidar();
            location.reload();
        } else {
            mostrarToast(data.error || 'Error al rechazar', 'error');
        }
    } catch (error) {
        mostrarToast('Error de conexión', 'error');
    }
}

function cerrarModalValidar() {
    document.getElementById('modalValidarLevantamiento').classList.add('hidden');
    document.getElementById('motivoRechazoContainer').classList.add('hidden');
    document.getElementById('btnConfirmarRechazo').classList.add('hidden');
    document.getElementById('motivoRechazo').value = '';
}
```

**Criterios de Aceptación:**
- [ ] Modal se abre correctamente
- [ ] Muestra datos del reporte
- [ ] Muestra datos de la imagen (usuario, fecha)
- [ ] Muestra la imagen pendiente
- [ ] Botón "Aprobar" funciona
- [ ] Botón "Rechazar" muestra campo de motivo
- [ ] Confirmación antes de aprobar/rechazar
- [ ] Llamadas AJAX funcionan
- [ ] Muestra toast de éxito/error
- [ ] Recarga tabla después de validar

---

### Task 4.3: Renderizado condicional de botones por rol

**Prioridad:** Alta  
**Estimación:** 1.5 horas  
**Dependencias:** Task 3.5

**Descripción:**
Modificar la tabla de reportes para mostrar botones diferentes según el rol del usuario.

**Archivos a modificar:**
- `templates/desvios_content.html`

**Cambios a realizar:**

1. **Botones para ADMINISTRADOR:**
```html
{% if rol == 'ADMINISTRADOR' %}
    <!-- Botón Validar (solo si estado = PROCESO) -->
    {% if reporte.Estado == 'PROCESO' %}
    <button onclick="abrirModalValidar({{ reporte.idRegistro }})" 
            class="btn-accion p-2 bg-gradient-to-br from-emerald-500 to-green-600 hover:from-emerald-600 hover:to-green-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Validar imagen">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
        </svg>
    </button>
    {% endif %}
    
    <!-- Botones normales (Ver, Editar, Eliminar) -->
    <button data-action="ver" data-id="{{ reporte.idRegistro }}" 
            class="btn-accion p-2 bg-gradient-to-br from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Ver detalles">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
        </svg>
    </button>
    <button data-action="editar" data-id="{{ reporte.idRegistro }}" 
            class="btn-accion p-2 bg-gradient-to-br from-yellow-500 to-yellow-600 hover:from-yellow-600 hover:to-yellow-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Editar reporte">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
        </svg>
    </button>
    <button data-action="eliminar" data-id="{{ reporte.idRegistro }}" data-correlativo="{{ reporte.Codigo }}" 
            class="btn-accion p-2 bg-gradient-to-br from-red-500 to-red-600 hover:from-red-600 hover:to-red-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Eliminar reporte">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
        </svg>
    </button>
{% endif %}
```

2. **Botones para SUPERVISOR:**
```html
{% if rol == 'SUPERVISOR' %}
    <!-- Botón Ver -->
    <button data-action="ver" data-id="{{ reporte.idRegistro }}" 
            class="btn-accion p-2 bg-gradient-to-br from-blue-500 to-blue-600 hover:from-blue-600 hover:to-blue-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Ver detalles">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
        </svg>
    </button>
    
    <!-- Botón Subir Levantamiento (solo si estado = PENDIENTE) -->
    {% if reporte.Estado == 'PENDIENTE' %}
    <button onclick="abrirModalSubirLevantamiento({{ reporte.idRegistro }})" 
            class="btn-accion p-2 bg-gradient-to-br from-purple-500 to-purple-600 hover:from-purple-600 hover:to-purple-700 text-white rounded-lg shadow-md hover:shadow-lg transform hover:scale-105 transition-all duration-200"
            title="Subir imagen de levantamiento">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"/>
        </svg>
    </button>
    {% endif %}
{% endif %}
```

3. **Ocultar botón "Nuevo Reporte" para SUPERVISOR:**
```html
{% if rol == 'ADMINISTRADOR' %}
<button onclick="abrirModalNuevo()"
        class="group bg-blue-100 dark:bg-gray-800 hover:bg-gradient-to-br hover:from-blue-600 hover:to-blue-700 border border-blue-200 dark:border-blue-900 hover:border-transparent text-gray-700 dark:text-gray-300 hover:text-white px-4 py-3 rounded-xl font-semibold transition-all duration-300 shadow-sm hover:shadow-xl flex items-center justify-between">
    <!-- ... contenido del botón ... -->
</button>
{% endif %}
```

4. **Ocultar botón "Exportar Excel" para SUPERVISOR:**
```html
{% if rol == 'ADMINISTRADOR' %}
<a href="{{ url_for('exportar_excel', estado=estado_filtro) }}"
   class="group bg-green-100 dark:bg-gray-800 hover:bg-gradient-to-br hover:from-green-600 hover:to-emerald-700 border border-green-200 dark:border-green-900 hover:border-transparent text-gray-700 dark:text-gray-300 hover:text-white px-4 py-3 rounded-xl font-semibold transition-all duration-300 shadow-sm hover:shadow-xl flex items-center justify-between">
    <!-- ... contenido del botón ... -->
</a>
{% endif %}
```

**Criterios de Aceptación:**
- [ ] ADMINISTRADOR ve todos los botones (Ver, Editar, Eliminar, Validar)
- [ ] ADMINISTRADOR ve botón "Validar" solo en reportes PROCESO
- [ ] SUPERVISOR solo ve botón "Ver" y "Subir Levantamiento"
- [ ] SUPERVISOR ve botón "Subir Levantamiento" solo en reportes PENDIENTE
- [ ] Botón "Nuevo Reporte" oculto para SUPERVISOR
- [ ] Botón "Exportar Excel" oculto para SUPERVISOR
- [ ] No hay errores en consola
- [ ] Botones tienen estilos correctos

---

### Task 4.4: Indicador de reportes pendientes en dashboard

**Prioridad:** Media  
**Estimación:** 1 hora  
**Dependencias:** Task 3.4

**Descripción:**
Agregar un indicador visual en el dashboard del ADMINISTRADOR que muestre cuántos reportes están en estado PROCESO (pendientes de validación).

**Archivos a modificar:**
- `templates/dashboard_content.html`
- `app.py` (ruta `/dashboard/content`)

**Cambios a realizar:**

1. **Backend - Obtener contador:**
```python
@app.route('/dashboard/content')
@login_required
def dashboard_content():
    """Dashboard content - HTML only"""
    pendientes_validacion = 0
    
    # Solo para ADMINISTRADOR
    if session.get('rol') == 'ADMINISTRADOR':
        try:
            from models.imagen_pendiente import ImagenPendienteModel
            pendientes = ImagenPendienteModel.obtener_pendientes_validacion()
            pendientes_validacion = len(pendientes)
        except:
            pass
    
    return render_template('dashboard_content.html', 
                         usuario=session.get('usuario'),
                         pendientes_validacion=pendientes_validacion)
```

2. **Frontend - Tarjeta de pendientes:**
```html
<!-- Agregar en dashboard_content.html -->
{% if pendientes_validacion > 0 %}
<div class="bg-gradient-to-br from-orange-500 to-red-600 rounded-2xl shadow-xl p-6 text-white hover:shadow-2xl transition-all duration-300 transform hover:scale-105 cursor-pointer"
     onclick="window.location.href='{{ url_for('desvios_ambientales', estado='PROCESO') }}'">
    <div class="flex items-center justify-between">
        <div>
            <p class="text-orange-100 text-sm font-medium mb-1">⚠️ Pendientes de Validación</p>
            <p class="text-4xl font-black">{{ pendientes_validacion }}</p>
            <p class="text-orange-100 text-sm mt-2">Imágenes esperando aprobación</p>
        </div>
        <div class="bg-white/20 p-4 rounded-xl backdrop-blur-sm">
            <svg class="w-12 h-12" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
            </svg>
        </div>
    </div>
    <div class="mt-4 flex items-center text-sm text-orange-100">
        <span>Click para revisar</span>
        <svg class="w-4 h-4 ml-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7"/>
        </svg>
    </div>
</div>
{% endif %}
```

3. **Badge en sidebar (opcional):**
```html
<!-- En templates/base.html, agregar badge al link de Desvíos Ambientales -->
<a href="{{ url_for('dashboard', seccion='desvios') }}" 
   class="flex items-center justify-between px-4 py-3 rounded-xl hover:bg-gray-100 dark:hover:bg-gray-700 transition-all duration-200 group">
    <div class="flex items-center gap-3">
        <svg class="w-5 h-5 text-gray-600 dark:text-gray-400 group-hover:text-emerald-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
        </svg>
        <span class="text-gray-700 dark:text-gray-300 group-hover:text-emerald-600 font-medium">Desvíos Ambientales</span>
    </div>
    {% if pendientes_validacion > 0 %}
    <span class="bg-red-500 text-white text-xs font-bold px-2 py-1 rounded-full animate-pulse">
        {{ pendientes_validacion }}
    </span>
    {% endif %}
</a>
```

**Criterios de Aceptación:**
- [ ] Contador se calcula correctamente
- [ ] Solo visible para ADMINISTRADOR
- [ ] Tarjeta se muestra solo si hay pendientes
- [ ] Click redirige a tabla filtrada por PROCESO
- [ ] Badge en sidebar funciona (opcional)
- [ ] Animación de pulse en badge
- [ ] Diseño responsive

---

## FASE 5: Testing

### Task 5.1: Tests unitarios de Stored Procedures

**Prioridad:** Media  
**Estimación:** 2 horas  
**Dependencias:** Task 1.2

**Descripción:**
Crear tests para verificar que los Stored Procedures funcionan correctamente en diferentes escenarios.

**Archivos a crear:**
- `test_stored_procedures_roles.py`

**Tests a implementar:**

```python
import unittest
from models.database import execute_query

class TestStoredProceduresRoles(unittest.TestCase):
    
    def setUp(self):
        """Setup test data"""
        # Crear reporte de prueba en estado PENDIENTE
        pass
    
    def tearDown(self):
        """Cleanup test data"""
        pass
    
    def test_sp_subir_imagen_levantamiento_success(self):
        """Test subir imagen en reporte PENDIENTE"""
        # Llamar SP
        # Verificar que estado cambió a PROCESO
        # Verificar que se creó registro en tbl_imagenes_pendientes
        pass
    
    def test_sp_subir_imagen_levantamiento_estado_invalido(self):
        """Test subir imagen en reporte que NO está en PENDIENTE"""
        # Llamar SP con reporte en PROCESO
        # Verificar que retorna error
        pass
    
    def test_sp_aprobar_imagen_levantamiento_success(self):
        """Test aprobar imagen pendiente"""
        # Crear imagen pendiente
        # Llamar SP
        # Verificar que estado cambió a CULMINADO
        # Verificar que EvidenciaLevantamiento se actualizó
        pass
    
    def test_sp_rechazar_imagen_levantamiento_success(self):
        """Test rechazar imagen pendiente"""
        # Crear imagen pendiente
        # Llamar SP
        # Verificar que estado volvió a PENDIENTE
        # Verificar que imagen marcada como RECHAZADA
        pass
    
    def test_sp_obtener_reportes_con_permisos_admin(self):
        """Test obtener reportes con permisos de ADMINISTRADOR"""
        # Llamar SP con rol ADMINISTRADOR
        # Verificar que puede_editar = TRUE
        # Verificar que puede_eliminar = TRUE
        pass
    
    def test_sp_obtener_reportes_con_permisos_supervisor(self):
        """Test obtener reportes con permisos de SUPERVISOR"""
        # Llamar SP con rol SUPERVISOR
        # Verificar que puede_editar = FALSE
        # Verificar que puede_subir_levantamiento = TRUE (si PENDIENTE)
        pass

if __name__ == '__main__':
    unittest.main()
```

**Criterios de Aceptación:**
- [ ] Todos los tests pasan
- [ ] Tests cubren casos exitosos
- [ ] Tests cubren casos de error
- [ ] Tests verifican transacciones (ROLLBACK en error)
- [ ] Tests verifican permisos por rol
- [ ] Coverage > 80%

---

### Task 5.2: Tests de rutas Flask

**Prioridad:** Media  
**Estimación:** 2 horas  
**Dependencias:** Task 3.1, Task 3.2, Task 3.3

**Descripción:**
Crear tests para verificar que las rutas Flask funcionan correctamente y respetan los permisos por rol.

**Archivos a crear:**
- `test_rutas_roles.py`

**Tests a implementar:**

```python
import unittest
from app import app
from flask import session

class TestRutasRoles(unittest.TestCase):
    
    def setUp(self):
        """Setup test client"""
        self.app = app.test_client()
        self.app.testing = True
    
    def login_as(self, rol):
        """Helper para login con rol específico"""
        with self.app.session_transaction() as sess:
            sess['user_id'] = 1
            sess['usuario'] = '12345678'
            sess['rol'] = rol
    
    def test_subir_levantamiento_como_supervisor(self):
        """Test SUPERVISOR puede subir imagen"""
        self.login_as('SUPERVISOR')
        # POST con imagen
        # Verificar status 200
        # Verificar que estado cambió
        pass
    
    def test_subir_levantamiento_como_admin_denegado(self):
        """Test ADMINISTRADOR NO puede subir imagen (solo SUPERVISOR)"""
        self.login_as('ADMINISTRADOR')
        # POST con imagen
        # Verificar status 403 o redirección
        pass
    
    def test_aprobar_levantamiento_como_admin(self):
        """Test ADMINISTRADOR puede aprobar imagen"""
        self.login_as('ADMINISTRADOR')
        # POST para aprobar
        # Verificar status 200
        # Verificar que estado cambió a CULMINADO
        pass
    
    def test_aprobar_levantamiento_como_supervisor_denegado(self):
        """Test SUPERVISOR NO puede aprobar imagen"""
        self.login_as('SUPERVISOR')
        # POST para aprobar
        # Verificar status 403 o redirección
        pass
    
    def test_rechazar_levantamiento_como_admin(self):
        """Test ADMINISTRADOR puede rechazar imagen"""
        self.login_as('ADMINISTRADOR')
        # POST para rechazar
        # Verificar status 200
        # Verificar que estado volvió a PENDIENTE
        pass
    
    def test_dashboard_redirect_supervisor(self):
        """Test SUPERVISOR es redirigido a tabla"""
        self.login_as('SUPERVISOR')
        response = self.app.get('/dashboard')
        # Verificar redirección a /desvios-ambientales
        pass
    
    def test_dashboard_admin_sin_redirect(self):
        """Test ADMINISTRADOR accede normalmente al dashboard"""
        self.login_as('ADMINISTRADOR')
        response = self.app.get('/dashboard')
        # Verificar status 200
        # Verificar que NO hay redirección
        pass

if __name__ == '__main__':
    unittest.main()
```

**Criterios de Aceptación:**
- [ ] Todos los tests pasan
- [ ] Tests verifican permisos por rol
- [ ] Tests verifican redirecciones
- [ ] Tests verifican respuestas JSON
- [ ] Tests verifican status codes
- [ ] Coverage > 80%

---

### Task 5.3: Tests de integración del flujo completo

**Prioridad:** Baja  
**Estimación:** 2 horas  
**Dependencias:** Task 5.1, Task 5.2

**Descripción:**
Crear tests end-to-end que verifiquen el flujo completo de validación de imágenes.

**Archivos a crear:**
- `test_flujo_validacion_completo.py`

**Tests a implementar:**

```python
import unittest
from app import app
from models.registro import RegistroModel
from models.imagen_pendiente import ImagenPendienteModel

class TestFlujoValidacionCompleto(unittest.TestCase):
    
    def setUp(self):
        """Setup test environment"""
        self.app = app.test_client()
        self.app.testing = True
        # Crear reporte de prueba
        pass
    
    def tearDown(self):
        """Cleanup test data"""
        pass
    
    def test_flujo_completo_aprobacion(self):
        """
        Test flujo completo: PENDIENTE → PROCESO → CULMINADO
        1. Admin crea reporte (PENDIENTE)
        2. Supervisor sube imagen (PENDIENTE → PROCESO)
        3. Admin aprueba imagen (PROCESO → CULMINADO)
        """
        # 1. Crear reporte como ADMIN
        # Verificar estado = PENDIENTE
        
        # 2. Subir imagen como SUPERVISOR
        # Verificar estado = PROCESO
        # Verificar que imagen existe en tbl_imagenes_pendientes
        
        # 3. Aprobar imagen como ADMIN
        # Verificar estado = CULMINADO
        # Verificar que EvidenciaLevantamiento tiene ruta
        # Verificar que imagen marcada como APROBADA
        pass
    
    def test_flujo_completo_rechazo(self):
        """
        Test flujo completo: PENDIENTE → PROCESO → PENDIENTE
        1. Admin crea reporte (PENDIENTE)
        2. Supervisor sube imagen (PENDIENTE → PROCESO)
        3. Admin rechaza imagen (PROCESO → PENDIENTE)
        4. Supervisor sube nueva imagen (PENDIENTE → PROCESO)
        5. Admin aprueba (PROCESO → CULMINADO)
        """
        # 1. Crear reporte
        # 2. Subir imagen
        # 3. Rechazar imagen
        # Verificar estado = PENDIENTE
        # Verificar que imagen marcada como RECHAZADA
        # 4. Subir nueva imagen
        # 5. Aprobar
        # Verificar estado = CULMINADO
        pass
    
    def test_supervisor_no_puede_subir_en_proceso(self):
        """Test SUPERVISOR no puede subir imagen si ya está en PROCESO"""
        # Crear reporte en PROCESO
        # Intentar subir imagen como SUPERVISOR
        # Verificar que retorna error
        pass
    
    def test_admin_no_puede_validar_pendiente(self):
        """Test ADMIN no puede validar si no hay imagen pendiente"""
        # Crear reporte en PENDIENTE (sin imagen)
        # Intentar aprobar como ADMIN
        # Verificar que retorna error
        pass

if __name__ == '__main__':
    unittest.main()
```

**Criterios de Aceptación:**
- [ ] Todos los tests pasan
- [ ] Tests verifican flujo completo de aprobación
- [ ] Tests verifican flujo completo de rechazo
- [ ] Tests verifican restricciones de estado
- [ ] Tests verifican que archivos se mueven/eliminan correctamente
- [ ] Coverage > 70%

---

## Resumen de Tareas

### Por Fase

| Fase | Tareas | Estimación Total | Prioridad |
|------|--------|------------------|-----------|
| FASE 1: Base de Datos | 2 | 2.5 horas | Alta |
| FASE 2: Backend - Modelos | 2 | 1.75 horas | Alta |
| FASE 3: Backend - Rutas | 5 | 5.5 horas | Alta |
| FASE 4: Frontend - UI | 4 | 6.5 horas | Alta |
| FASE 5: Testing | 3 | 6 horas | Media-Baja |
| **TOTAL** | **16 tareas** | **22.25 horas** | - |

### Orden de Implementación Recomendado

1. **Día 1 (4-5 horas):**
   - Task 1.1: Crear tabla tbl_imagenes_pendientes
   - Task 1.2: Crear Stored Procedures
   - Task 2.1: Crear modelo ImagenPendienteModel
   - Task 2.2: Crear decorador @role_required

2. **Día 2 (5-6 horas):**
   - Task 3.1: Ruta POST /reporte/<id>/subir-levantamiento
   - Task 3.2: Ruta POST /reporte/<id>/aprobar-levantamiento
   - Task 3.3: Ruta POST /reporte/<id>/rechazar-levantamiento
   - Task 3.4: Ruta GET /reportes/pendientes-validacion
   - Task 3.5: Actualizar ruta GET /desvios-ambientales

3. **Día 3 (6-7 horas):**
   - Task 4.1: Crear modal de subir levantamiento
   - Task 4.2: Crear modal de validación
   - Task 4.3: Renderizado condicional de botones
   - Task 4.4: Indicador de reportes pendientes

4. **Día 4 (6 horas - Opcional):**
   - Task 5.1: Tests unitarios de SPs
   - Task 5.2: Tests de rutas Flask
   - Task 5.3: Tests de integración

### Tareas Críticas (Bloqueantes)

Estas tareas deben completarse antes que otras:

1. **Task 1.1** → Bloquea: 1.2, 2.1
2. **Task 1.2** → Bloquea: 2.1, 5.1
3. **Task 2.1** → Bloquea: 3.1, 3.2, 3.3, 3.4
4. **Task 2.2** → Bloquea: 3.1, 3.2, 3.3, 3.4, 3.5
5. **Task 3.1** → Bloquea: 4.1
6. **Task 3.2, 3.3** → Bloquea: 4.2

### Checklist de Verificación Final

Antes de considerar la feature completa, verificar:

#### Base de Datos
- [ ] Tabla `tbl_imagenes_pendientes` creada
- [ ] 6 Stored Procedures creados y funcionando
- [ ] Foreign Keys funcionan correctamente
- [ ] Índices creados para optimización

#### Backend
- [ ] Modelo `ImagenPendienteModel` implementado
- [ ] Decorador `@role_required` funciona
- [ ] 5 rutas nuevas implementadas y protegidas
- [ ] Redirección de SUPERVISOR funciona
- [ ] Manejo de errores apropiado en todas las rutas

#### Frontend
- [ ] Modal de subir levantamiento funciona (SUPERVISOR)
- [ ] Modal de validación funciona (ADMIN)
- [ ] Drag & drop de imágenes funciona
- [ ] Preview de imágenes funciona
- [ ] Botones condicionales por rol funcionan
- [ ] Indicador de pendientes en dashboard funciona
- [ ] No hay errores en consola del navegador

#### Flujo de Estados
- [ ] PENDIENTE → PROCESO (al subir imagen)
- [ ] PROCESO → CULMINADO (al aprobar)
- [ ] PROCESO → PENDIENTE (al rechazar)
- [ ] Estados se actualizan automáticamente
- [ ] No se puede subir imagen si no está en PENDIENTE
- [ ] No se puede validar si no está en PROCESO

#### Permisos
- [ ] ADMINISTRADOR puede crear/editar/eliminar reportes
- [ ] ADMINISTRADOR puede validar imágenes
- [ ] SUPERVISOR solo puede ver y subir imágenes
- [ ] SUPERVISOR no puede acceder al dashboard
- [ ] SUPERVISOR es redirigido a tabla automáticamente
- [ ] Botones se muestran según rol

#### Archivos
- [ ] Imágenes se guardan en carpeta temporal
- [ ] Imágenes aprobadas se mueven a carpeta definitiva
- [ ] Imágenes rechazadas se eliminan del servidor
- [ ] No quedan archivos huérfanos

#### Testing (Opcional)
- [ ] Tests de SPs pasan
- [ ] Tests de rutas pasan
- [ ] Tests de integración pasan
- [ ] Coverage > 70%

---

## Notas Importantes

### Optimización para Baja Conectividad

Recordar que el sistema está optimizado para zonas con poca red:

1. **Cada operación = 1 Stored Procedure = 1 request**
2. **Retornar datos completos** en cada response
3. **Validaciones en backend** (no confiar en frontend)
4. **Transacciones atómicas** (COMMIT/ROLLBACK)

### Tabla de Roles

Recordar que la estructura de roles es:

- `tbl_usuario`: Datos del usuario (DNI, Contraseña)
- `tbl_roles`: Roles disponibles (ADMINISTRADOR, SUPERVISOR, VISUALIZADOR)
- `tbl_usuariorol`: Relación usuario-rol (idUsuario, idRoles)

### Carpetas de Imágenes

- **Temporal:** `static/uploads/temp/` (imágenes pendientes)
- **Definitiva:** `static/uploads/` (imágenes aprobadas)

### Estados del Sistema

- **PENDIENTE**: Sin imagen o imagen rechazada
- **PROCESO**: Imagen subida, esperando validación
- **CULMINADO**: Imagen aprobada

---

**Documento creado por:** Kiro AI  
**Fecha:** 2026-03-05  
**Versión:** 1.0  
**Total de tareas:** 16  
**Estimación total:** 22.25 horas (3-4 días)

