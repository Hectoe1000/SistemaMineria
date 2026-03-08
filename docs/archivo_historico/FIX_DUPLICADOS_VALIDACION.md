# Fix: Duplicados en Botón de Validación

## Problema Identificado

Cuando un supervisor subía **múltiples imágenes** (por ejemplo, 2 imágenes) para un mismo reporte, en la tabla de reportes aparecían **2 botones de "Validar" duplicados** para ese reporte.

### Causa Raíz

El stored procedure `sp_obtener_registros` usaba un `LEFT JOIN` con la tabla `tbl_imagenes_pendientes`:

```sql
LEFT JOIN tbl_imagenes_pendientes ip 
    ON r.idRegistro = ip.idRegistro 
    AND ip.Estado = 'PENDIENTE'
```

Este JOIN generaba **una fila por cada imagen pendiente**, causando que:
- Un reporte con 2 imágenes apareciera 2 veces en la tabla
- Se mostraran 2 botones de "Validar" para el mismo reporte

## Solución Implementada

Se modificó el stored procedure para usar una **subconsulta con EXISTS()** en lugar del LEFT JOIN:

```sql
IF(EXISTS(
    SELECT 1 
    FROM tbl_imagenes_pendientes ip 
    WHERE ip.idRegistro = r.idRegistro 
    AND ip.Estado = 'PENDIENTE'
), 1, 0) as TieneImagenPendiente
```

### Ventajas de esta solución:

1. **No genera duplicados**: EXISTS() solo retorna TRUE/FALSE, no crea filas adicionales
2. **Mismo resultado**: El campo `TieneImagenPendiente` sigue funcionando igual (1 o 0)
3. **Mejor rendimiento**: EXISTS() se detiene en la primera coincidencia
4. **Más claro**: La intención es verificar existencia, no hacer JOIN

## Archivos Modificados

- `FIX_SP_DUPLICADOS.sql` - Script de corrección del stored procedure

## Verificación

```sql
-- Ver reportes con múltiples imágenes
SELECT 
    r.idRegistro,
    r.Codigo,
    COUNT(ip.idImagenPendiente) as CantidadImagenes
FROM Tbl_Registro r
LEFT JOIN tbl_imagenes_pendientes ip 
    ON r.idRegistro = ip.idRegistro 
    AND ip.Estado = 'PENDIENTE'
GROUP BY r.idRegistro, r.Codigo
HAVING CantidadImagenes > 1;

-- Verificar que el SP no genere duplicados
CALL sp_obtener_registros(NULL, 100, 0);
-- Debe retornar 1 fila por reporte, sin importar cuántas imágenes tenga
```

## Resultado

✅ Ahora cada reporte aparece **una sola vez** en la tabla, sin importar cuántas imágenes pendientes tenga

✅ El botón "Validar" aparece **una sola vez** por reporte

✅ Al hacer clic en "Validar", el modal muestra **todas las imágenes** del reporte para validación

---

**Fecha de corrección**: 2026-03-06  
**Reportado por**: Usuario  
**Corregido por**: Kiro
