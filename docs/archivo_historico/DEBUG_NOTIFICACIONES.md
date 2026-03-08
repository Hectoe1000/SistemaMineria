# Guía de Depuración - Sistema de Notificaciones

## Fecha: 6 de marzo de 2026

## Problema Reportado
"No veo mis notificaciones, parece pero no hay notificaciones"

---

## Pasos de Depuración

### 1. Verificar Consola del Navegador (F12)

Abre la consola del navegador y busca estos mensajes:

```
🔔 Cargando notificaciones...
Response status: 200
Datos recibidos: {success: true, notificaciones: [...], total: X}
Total notificaciones: X
📊 Actualizando badge con total: X
```

**Si ves errores:**
- `404 Not Found` → El endpoint no existe o la ruta es incorrecta
- `500 Internal Server Error` → Error en el backend (revisar consola de Flask)
- `CORS error` → Problema de permisos (no debería pasar en localhost)

### 2. Verificar Consola de Flask

En la terminal donde corre Flask, busca:

```
=== API NOTIFICACIONES ===
Usuario: [nombre]
Rol: SUPERVISOR o ADMINISTRADOR
User ID: [número]
Query SUPERVISOR: [SQL]
Notificaciones encontradas: X
```

**Si no ves estos logs:**
- El endpoint no se está llamando
- Verifica que el JavaScript se esté ejecutando

### 3. Verificar Base de Datos

Ejecuta el script: `database/scripts/VERIFICAR_NOTIFICACIONES.sql`

**Para Supervisores (Rechazos):**
```sql
SELECT COUNT(*) 
FROM tbl_historial_rechazos hr
INNER JOIN Tbl_Registro r ON hr.idRegistro = r.idRegistro
WHERE r.idUsuarioRegistro = [TU_USER_ID] AND hr.Visto = 0;
```

**Para Administradores (Imágenes Pendientes):**
```sql
SELECT COUNT(*) 
FROM tbl_imagenes_pendientes 
WHERE Estado = 'PENDIENTE';
```

**Si el COUNT es 0:**
- No hay notificaciones reales en la base de datos
- Usa el script `INSERTAR_DATOS_PRUEBA_NOTIFICACIONES.sql` para crear datos de prueba

### 4. Verificar Elementos del DOM

En la consola del navegador, ejecuta:

```javascript
// Verificar que existen los elementos
console.log('Badge:', document.getElementById('badgeNotificaciones'));
console.log('Lista:', document.getElementById('listaNotificaciones'));
console.log('Dropdown:', document.getElementById('dropdownNotificaciones'));

// Verificar clases del badge
console.log('Badge classes:', document.getElementById('badgeNotificaciones').className);

// Forzar carga de notificaciones
cargarNotificaciones();
```

### 5. Verificar Sesión del Usuario

En la consola de Flask, verifica:

```python
print(f"Session: {session}")
print(f"User ID: {session.get('user_id')}")
print(f"Rol: {session.get('rol')}")
```

**Si user_id es None:**
- La sesión no está iniciada correctamente
- Vuelve a hacer login

---

## Soluciones Comunes

### Problema 1: Badge no aparece aunque hay notificaciones

**Causa:** El badge tiene clase `hidden`

**Solución:**
```javascript
// En consola del navegador
const badge = document.getElementById('badgeNotificaciones');
badge.classList.remove('hidden');
badge.textContent = '5';
```

### Problema 2: Endpoint retorna error 500

**Causa:** Error en la consulta SQL o conexión a BD

**Solución:**
1. Revisar logs de Flask
2. Verificar que las tablas existen
3. Verificar nombres de columnas

### Problema 3: No hay datos en la base de datos

**Causa:** No se han creado rechazos o imágenes pendientes

**Solución:**
1. Ejecutar `INSERTAR_DATOS_PRUEBA_NOTIFICACIONES.sql`
2. O crear datos reales:
   - Como ADMINISTRADOR, rechazar una imagen
   - Como SUPERVISOR, subir una imagen de levantamiento

### Problema 4: JavaScript no se ejecuta

**Causa:** Error de sintaxis o script no cargado

**Solución:**
1. Revisar consola del navegador por errores
2. Verificar que `base.html` tiene el script de notificaciones
3. Hacer Ctrl+F5 para limpiar caché

---

## Checklist de Verificación

- [ ] Servidor Flask corriendo en http://localhost:5000
- [ ] Usuario logueado correctamente
- [ ] Rol del usuario es SUPERVISOR o ADMINISTRADOR
- [ ] Existen datos en `tbl_historial_rechazos` (supervisores) o `tbl_imagenes_pendientes` (administradores)
- [ ] Endpoint `/api/notificaciones` responde con status 200
- [ ] Consola del navegador no muestra errores
- [ ] Badge existe en el DOM (`badgeNotificaciones`)
- [ ] Dropdown existe en el DOM (`dropdownNotificaciones`)
- [ ] Función `cargarNotificaciones()` se ejecuta
- [ ] Polling está activo (cada 30 segundos)

---

## Comandos Útiles

### Forzar carga de notificaciones (Consola del navegador)
```javascript
cargarNotificaciones();
```

### Ver estado actual (Consola del navegador)
```javascript
console.log('Notificaciones actuales:', notificacionesActuales);
console.log('Contador anterior:', contadorAnterior);
```

### Abrir dropdown manualmente (Consola del navegador)
```javascript
toggleNotificaciones();
```

### Verificar endpoint directamente (Navegador)
```
http://localhost:5000/api/notificaciones
```

Deberías ver:
```json
{
  "success": true,
  "notificaciones": [...],
  "total": X
}
```

---

## Crear Datos de Prueba Rápido

### Para Supervisores (Rechazo):
```sql
-- Ajusta los IDs según tu BD
INSERT INTO tbl_historial_rechazos 
(idRegistro, idUsuarioRechazo, MotivoRechazo, FechaRechazo, Visto)
VALUES (1, 1, 'Prueba de rechazo', NOW(), 0);
```

### Para Administradores (Imagen Pendiente):
```sql
-- Ajusta los IDs según tu BD
INSERT INTO tbl_imagenes_pendientes 
(idRegistro, RutaArchivo, idUsuarioSubio, FechaSubida, Estado)
VALUES (1, '/test.jpg', 2, NOW(), 'PENDIENTE');
```

---

## Logs Esperados

### Backend (Flask)
```
=== API NOTIFICACIONES ===
Usuario: supervisor1
Rol: SUPERVISOR
User ID: 2
Query SUPERVISOR: SELECT hr.idRechazo...
Notificaciones encontradas: 1
Primera notificación: {'idRechazo': 1, 'mensaje': 'Foto borrosa', ...}
✅ Retornando 1 notificaciones
127.0.0.1 - - [06/Mar/2026 10:30:15] "GET /api/notificaciones HTTP/1.1" 200 -
```

### Frontend (Consola del navegador)
```
🔔 Cargando notificaciones...
Response status: 200
Datos recibidos: {success: true, notificaciones: Array(1), total: 1}
Total notificaciones: 1
Notificaciones: [{idRechazo: 1, mensaje: "Foto borrosa", ...}]
📊 Actualizando badge con total: 1
✅ Badge visible con: 1
📝 Renderizando notificaciones: [{...}]
```

---

## Contacto de Soporte

Si después de seguir todos estos pasos aún no funciona:

1. Copia los logs de Flask
2. Copia los logs de la consola del navegador
3. Ejecuta `VERIFICAR_NOTIFICACIONES.sql` y copia los resultados
4. Toma screenshot del header con la campana

---

**Última actualización:** 6 de marzo de 2026
