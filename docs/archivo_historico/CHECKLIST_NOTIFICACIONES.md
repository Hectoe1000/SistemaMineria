# ✅ Checklist: Corrección del Sistema de Notificaciones

## 📋 Antes de Empezar

- [ ] MySQL Workbench instalado y funcionando
- [ ] Conexión a base de datos `sistema_reportes` activa
- [ ] Servidor Flask detenido (opcional, pero recomendado)

## 🔧 Aplicar Corrección

### Paso 1: Ejecutar Script Principal
- [ ] Abrir MySQL Workbench
- [ ] Conectar a base de datos `sistema_reportes`
- [ ] Abrir archivo: `database/scripts/FIX_NOTIFICACIONES_COMPLETO.sql`
- [ ] Ejecutar todo el script (Ctrl+Shift+Enter o botón ⚡)
- [ ] Verificar mensaje final: "✅ CORRECCIÓN COMPLETADA EXITOSAMENTE"

**Tiempo estimado:** 2-3 minutos

### Paso 2: Verificar Resultados en MySQL
- [ ] Ver mensaje: "✅ Tabla tbl_notificaciones creada"
- [ ] Ver mensaje: "✅ Notificaciones de prueba creadas"
- [ ] Ver tabla con estructura (8 campos)
- [ ] Ver notificaciones creadas para ADMINISTRADOR (3)
- [ ] Ver notificaciones creadas para SUPERVISOR (3)

**Tiempo estimado:** 1 minuto

### Paso 3: Reiniciar Servidor Flask
- [ ] Detener servidor Flask (Ctrl+C en terminal)
- [ ] Iniciar servidor nuevamente: `python app.py`
- [ ] Verificar que inicia sin errores
- [ ] Ver mensaje: "Running on http://..."

**Tiempo estimado:** 30 segundos

## 🧪 Probar en la Aplicación

### Test 1: Login como ADMINISTRADOR
- [ ] Abrir navegador en `http://localhost:5000`
- [ ] Login con DNI: `12345678` y contraseña: `123456`
- [ ] Verificar que aparece el header con campana 🔔
- [ ] Verificar badge rojo con número (debería mostrar "3")
- [ ] Hacer clic en la campana
- [ ] Ver dropdown con lista de notificaciones
- [ ] Ver 3 notificaciones tipo "Nueva imagen subida..."
- [ ] Hacer clic en "Marcar todas como vistas"
- [ ] Verificar que badge desaparece

**Tiempo estimado:** 2 minutos

### Test 2: Login como SUPERVISOR
- [ ] Logout del ADMINISTRADOR
- [ ] Login con DNI: `87654321` y contraseña: `123456`
- [ ] Verificar campana con badge rojo (número "3")
- [ ] Hacer clic en la campana
- [ ] Ver dropdown con notificaciones
- [ ] Ver 3 notificaciones tipo "Imagen rechazada..."
- [ ] Hacer clic en "Marcar todas como vistas"
- [ ] Verificar que badge desaparece

**Tiempo estimado:** 2 minutos

### Test 3: Verificar Consola del Navegador
- [ ] Abrir DevTools (F12)
- [ ] Ir a pestaña "Console"
- [ ] Verificar que NO hay errores rojos
- [ ] Ir a pestaña "Network"
- [ ] Buscar request a `/api/notificaciones`
- [ ] Verificar status: `200 OK` (no 500)
- [ ] Ver respuesta JSON con notificaciones

**Tiempo estimado:** 1 minuto

## 🎯 Probar Flujo Completo

### Flujo 1: SUPERVISOR sube imagen → ADMINISTRADOR recibe notificación
- [ ] Login como SUPERVISOR (DNI: 87654321)
- [ ] Ir a "Desvíos Ambientales"
- [ ] Seleccionar un reporte en estado PENDIENTE
- [ ] Hacer clic en "Subir Levantamiento"
- [ ] Seleccionar una imagen y subirla
- [ ] Ver mensaje: "Imagen(es) subida(s) exitosamente"
- [ ] Logout
- [ ] Login como ADMINISTRADOR (DNI: 12345678)
- [ ] Verificar campana con badge (número aumentó)
- [ ] Hacer clic en campana
- [ ] Ver nueva notificación: "Nueva imagen subida para el reporte..."
- [ ] Hacer clic en la notificación
- [ ] Verificar que abre modal de "Validar Levantamiento"

**Tiempo estimado:** 5 minutos

### Flujo 2: ADMINISTRADOR rechaza imagen → SUPERVISOR recibe notificación
- [ ] Login como ADMINISTRADOR (DNI: 12345678)
- [ ] Ir a "Validar Levantamientos"
- [ ] Seleccionar un reporte con imágenes pendientes
- [ ] Hacer clic en "Ver Imagen Pendiente"
- [ ] Hacer clic en "Rechazar"
- [ ] Escribir motivo: "Calidad insuficiente"
- [ ] Confirmar rechazo
- [ ] Ver mensaje: "Imagen(es) rechazada(s)"
- [ ] Logout
- [ ] Login como SUPERVISOR (DNI: 87654321)
- [ ] Verificar campana con badge (número aumentó)
- [ ] Hacer clic en campana
- [ ] Ver nueva notificación: "Imagen rechazada para el reporte..."
- [ ] Hacer clic en la notificación
- [ ] Verificar que abre modal de "Subir Levantamiento"
- [ ] Verificar que muestra alerta roja con motivo del rechazo

**Tiempo estimado:** 5 minutos

### Flujo 3: Polling automático (actualización cada 30 segundos)
- [ ] Login como ADMINISTRADOR en navegador 1
- [ ] Login como SUPERVISOR en navegador 2 (o ventana incógnito)
- [ ] En navegador 2 (SUPERVISOR): Subir una imagen
- [ ] En navegador 1 (ADMINISTRADOR): Esperar máximo 30 segundos
- [ ] Verificar que badge se actualiza automáticamente
- [ ] Verificar que aparece nueva notificación sin recargar página

**Tiempo estimado:** 2 minutos

## ✅ Verificación Final

### Verificar en Base de Datos
- [ ] Abrir MySQL Workbench
- [ ] Ejecutar: `SELECT COUNT(*) FROM tbl_notificaciones;`
- [ ] Verificar que hay notificaciones creadas
- [ ] Ejecutar: `SELECT * FROM tbl_notificaciones ORDER BY FechaCreacion DESC LIMIT 10;`
- [ ] Ver notificaciones con campos correctos
- [ ] Verificar campo `Visto` (0 = no vista, 1 = vista)

**Tiempo estimado:** 1 minuto

### Verificar Logs del Servidor
- [ ] Ver terminal donde corre Flask
- [ ] Buscar líneas: "✓ Notificaciones creadas para X administrador(es)"
- [ ] Buscar líneas: "✓ Notificaciones creadas para X supervisor(es)"
- [ ] Verificar que NO hay errores de "Table doesn't exist"

**Tiempo estimado:** 1 minuto

## 🎉 Resultado Esperado

Al completar todos los pasos, deberías tener:

✅ Tabla `tbl_notificaciones` creada en la base de datos
✅ Endpoint `/api/notificaciones` funcionando (status 200)
✅ Campana visible en header con badge contador
✅ Dropdown con lista de notificaciones funcionando
✅ Notificaciones se crean automáticamente al subir imágenes
✅ Notificaciones se crean automáticamente al rechazar imágenes
✅ Sistema de polling funcionando (actualización cada 30 segundos)
✅ Marcar como vistas funcionando correctamente
✅ Click en notificación abre modal correspondiente
✅ Flujo completo end-to-end funcionando

## 🐛 Solución de Problemas

### ❌ Error: "Table doesn't exist"
**Causa:** No se ejecutó el script de migración
**Solución:** Ejecutar `FIX_NOTIFICACIONES_COMPLETO.sql` nuevamente

### ❌ Badge no aparece
**Causa:** No hay notificaciones no vistas
**Solución:** Ejecutar `CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql`

### ❌ Error 500 en `/api/notificaciones`
**Causa:** Tabla no existe o estructura incorrecta
**Solución:** 
1. Verificar tabla: `SHOW TABLES LIKE 'tbl_notificaciones'`
2. Verificar estructura: `DESCRIBE tbl_notificaciones`
3. Re-ejecutar `FIX_NOTIFICACIONES_COMPLETO.sql`

### ❌ Notificaciones no se actualizan
**Causa:** Polling no funciona o hay error JavaScript
**Solución:**
1. Abrir DevTools → Console
2. Buscar errores JavaScript
3. Verificar que request a `/api/notificaciones` se hace cada 30 segundos
4. Recargar página (F5)

### ❌ Click en notificación no hace nada
**Causa:** JavaScript no está cargado o hay error
**Solución:**
1. Abrir DevTools → Console
2. Buscar errores JavaScript
3. Verificar que archivo `base.html` tiene el código de notificaciones
4. Recargar página con caché limpio (Ctrl+Shift+R)

## 📞 Ayuda Adicional

Si algo no funciona después de seguir todos los pasos:

1. **Revisar documentación:**
   - `docs/INSTRUCCIONES_CORRECCION_NOTIFICACIONES.md`
   - `docs/RESUMEN_CORRECCION_NOTIFICACIONES.md`

2. **Ejecutar script de verificación:**
   - `database/scripts/VERIFICAR_SISTEMA_NOTIFICACIONES.sql`

3. **Revisar logs:**
   - Terminal del servidor Flask
   - Consola del navegador (DevTools)
   - MySQL Workbench (errores SQL)

## ⏱️ Tiempo Total Estimado

- Aplicar corrección: 5 minutos
- Probar en aplicación: 5 minutos
- Probar flujos completos: 12 minutos
- Verificación final: 2 minutos

**Total: ~25 minutos**

---

**Fecha de creación:** 6 de marzo de 2026
**Versión:** 1.0
**Estado:** ✅ Listo para usar
