# Bugfix Requirements Document

## Introduction

El sistema de notificaciones (campana/bell icon) en el header de la aplicación Flask no está funcionando correctamente. Los usuarios no pueden ver notificaciones cuando se suben o rechazan imágenes debido a errores de base de datos. La tabla `tbl_notificaciones` no existe en la base de datos MySQL, y las consultas SQL fallan por columnas faltantes en `tbl_usuario`. Esto impide que los usuarios ADMINISTRADOR y SUPERVISOR reciban notificaciones sobre eventos importantes del flujo de trabajo de validación de imágenes.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN el endpoint `/api/notificaciones` es llamado THEN el sistema retorna error 500 con mensaje "Table 'sistema_reportes.tbl_notificaciones' doesn't exist (Error 1146)"

1.2 WHEN se intenta consultar usuarios por rol THEN el sistema falla con error "Unknown column 'Rol' in 'field list' (Error 1054)" porque la tabla `tbl_usuario` no tiene columna directa `Rol`

1.3 WHEN un SUPERVISOR sube imágenes THEN no se crean notificaciones para usuarios ADMINISTRADOR debido a errores de base de datos

1.4 WHEN un ADMINISTRADOR rechaza imágenes THEN no se crean notificaciones para usuarios SUPERVISOR debido a errores de base de datos

1.5 WHEN el usuario hace clic en el icono de campana THEN no se muestran notificaciones y aparece mensaje de error en consola del navegador

1.6 WHEN se ejecutan scripts de prueba de notificaciones THEN fallan con error de modo seguro (Error 1175) al intentar eliminar registros de prueba

1.7 WHEN el JavaScript del frontend hace polling cada 30 segundos THEN recibe respuestas de error 500 continuamente

1.8 WHEN existe el archivo de migración `004_sistema_notificaciones_general.sql` THEN no ha sido aplicado a la base de datos

### Expected Behavior (Correct)

2.1 WHEN el endpoint `/api/notificaciones` es llamado THEN el sistema SHALL retornar exitosamente las notificaciones del usuario con status 200

2.2 WHEN se consultan usuarios por rol THEN el sistema SHALL usar correctamente las tablas relacionales `tbl_usuariorol` y `tbl_roles` para obtener usuarios por rol

2.3 WHEN un SUPERVISOR sube imágenes THEN el sistema SHALL crear notificaciones tipo 'IMAGEN_SUBIDA' para todos los usuarios con rol ADMINISTRADOR

2.4 WHEN un ADMINISTRADOR rechaza imágenes THEN el sistema SHALL crear notificaciones tipo 'IMAGEN_RECHAZADA' para todos los usuarios con rol SUPERVISOR

2.5 WHEN el usuario hace clic en el icono de campana THEN el sistema SHALL mostrar la lista de notificaciones no vistas con sus detalles (tipo, mensaje, fecha)

2.6 WHEN hay notificaciones no vistas THEN el sistema SHALL mostrar el badge contador con el número correcto de notificaciones pendientes

2.7 WHEN el JavaScript del frontend hace polling cada 30 segundos THEN el sistema SHALL retornar datos válidos de notificaciones

2.8 WHEN la migración `004_sistema_notificaciones_general.sql` es aplicada THEN la tabla `tbl_notificaciones` SHALL existir con la estructura correcta (idNotificacion, idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto, FechaVisto)

### Unchanged Behavior (Regression Prevention)

3.1 WHEN un usuario hace login THEN el sistema SHALL CONTINUE TO autenticar correctamente usando `tbl_usuario`

3.2 WHEN se cargan otras secciones de la aplicación (dashboard, desvíos) THEN el sistema SHALL CONTINUE TO funcionar normalmente

3.3 WHEN se suben imágenes de levantamiento THEN el sistema SHALL CONTINUE TO guardar las imágenes correctamente en el sistema de archivos

3.4 WHEN se aprueban imágenes THEN el sistema SHALL CONTINUE TO actualizar el estado del registro correctamente

3.5 WHEN se consultan reportes existentes THEN el sistema SHALL CONTINUE TO retornar los datos correctamente desde `Tbl_Registro`

3.6 WHEN el usuario cierra sesión THEN el sistema SHALL CONTINUE TO limpiar la sesión correctamente

3.7 WHEN se ejecutan otras migraciones de base de datos THEN el sistema SHALL CONTINUE TO aplicarlas sin conflictos

3.8 WHEN el frontend renderiza la UI del header THEN el sistema SHALL CONTINUE TO mostrar correctamente el icono de campana y otros elementos del header
