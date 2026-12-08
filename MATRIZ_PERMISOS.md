# Matriz de Permisos · Semana 13
**Desarrollo Móvil Integral · IDGS 10° Cuatrimestre, Grupo B**
App: `permisos_otono` (Flutter + permission_handler)

| Permiso | Tipo | Justificación funcional | Plan ante rechazo |
|---|---|---|---|
| CAMERA | Peligroso | Escaneo de códigos QR | Ingreso manual de folio |
| FINE_LOCATION (+ COARSE) | Peligroso | Geolocalización de reporte | Selección manual en mapa |
| RECORD_AUDIO | Peligroso | Dictado de observaciones | Entrada por teclado |
| READ_MEDIA_IMAGES (Android 13+) / Fotos (iOS) | Peligroso | Adjuntar imágenes como evidencia | Tomar la foto directamente con la cámara |
| READ_CONTACTS | Peligroso | Elegir a quién notificar desde la agenda | Escribir el contacto manualmente |
| INTERNET | Normal | Sincronización con API Cloud | Modo Offline-First local |

Notas:
- Los permisos peligrosos se solicitan en runtime, al ejecutar la acción (momento justo), con diálogo informativo previo y botón "Ahora no".
- Android 12+: FINE_LOCATION se declara junto con COARSE; el usuario puede elegir solo aproximada.
- Las filas de Multimedia y Contactos y sus planes alternos son propuesta mía; la matriz del PDF solo trae CAMERA, FINE_LOCATION, RECORD_AUDIO e INTERNET. Ajústalas si tu profesor pide otra redacción.
