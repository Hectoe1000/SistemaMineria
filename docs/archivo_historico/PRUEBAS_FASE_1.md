# ✅ Pruebas - Fase 1: Utilidades

## 📋 Checklist de Pruebas

### 1. Verificar Carga del Módulo
- [ ] Abrir navegador en `http://localhost:5000`
- [ ] Abrir consola del navegador (F12)
- [ ] Verificar mensaje: `✓ Módulo utils.js cargado correctamente`
- [ ] NO debe haber errores en consola

### 2. Probar formatearFechaLegible()
**Acción**: Ver detalles de un reporte
- [ ] Click en botón "Ver detalles" (ojo) de cualquier reporte
- [ ] Verificar que las fechas se muestran en formato DD/MM/YYYY
- [ ] Ejemplo: "06/03/2026" (no "Thu, 06 Mar 2026...")

**Campos a verificar**:
- Fecha de inicio
- Fecha de ejecución  
- Fecha meta

### 3. Probar formatearFecha()
**Acción**: Editar un reporte
- [ ] Click en botón "Editar" (lápiz) de cualquier reporte
- [ ] Verificar que el campo "Fecha" muestra formato YYYY-MM-DD
- [ ] Ejemplo: "2026-03-06"
- [ ] El input debe ser editable

### 4. Probar validarArchivo()
**Acción**: Subir imagen de levantamiento (como SUPERVISOR)
- [ ] Login como SUPERVISOR
- [ ] Click en "Subir levantamiento" en un reporte PENDIENTE
- [ ] Intentar subir un archivo NO imagen (ej: .txt, .pdf)
- [ ] Debe mostrar error: "El archivo no es una imagen válida"
- [ ] Intentar subir imagen muy grande (>16MB)
- [ ] Debe mostrar error: "La imagen no debe superar 16MB"
- [ ] Subir imagen válida (<16MB, .jpg/.png/.webp)
- [ ] Debe funcionar correctamente

### 5. Verificar Funcionalidad General
- [ ] Crear nuevo reporte → Debe funcionar
- [ ] Editar reporte → Debe funcionar
- [ ] Eliminar reporte → Debe funcionar
- [ ] Ver detalles → Debe funcionar
- [ ] Subir evidencia → Debe funcionar
- [ ] Validar imágenes (ADMIN) → Debe funcionar
- [ ] Aprobar/Rechazar → Debe funcionar

## 🐛 Problemas Encontrados

### Problema 1:
**Descripción**: 
**Solución**: 

### Problema 2:
**Descripción**: 
**Solución**: 

## ✅ Resultado

- [ ] TODAS las pruebas pasaron
- [ ] NO hay errores en consola
- [ ] Funcionalidad 100% operativa

## 📝 Notas

- Las funciones originales AÚN están en el HTML (no se eliminaron)
- El módulo utils.js las expone globalmente
- Ambas versiones coexisten sin conflicto
- En la siguiente fase se eliminarán las funciones duplicadas

---

**Fecha**: 2026-03-06
**Fase**: 1 de 8
**Estado**: ⏳ Pendiente de pruebas
