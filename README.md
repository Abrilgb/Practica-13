# permisos_otono · Práctica Guiada Semana 13

## Cómo ponerlo a correr
1. Descomprime y entra a la carpeta.
2. `flutter create . --project-name permisos_otono --org com.ejemplo` (genera android/ e ios/ sin tocar lib/ ni pubspec.yaml).
3. `flutter pub get`
4. Android: pega `config_nativa/android/AndroidManifest_permisos.xml` en `android/app/src/main/AndroidManifest.xml` (dentro de `<manifest>`, antes de `<application>`) y revisa compileSdk 34 (`build_gradle_nota.txt`).
5. iOS: agrega las claves de `config_nativa/ios/Info_plist_permisos.xml` a `ios/Runner/Info.plist` y las macros de `Podfile_macros.txt` al `ios/Podfile`.
6. `flutter run`

## Pasos de la práctica implementados (lib/main.dart)
1. Dependencia + Manifest → pubspec.yaml y config_nativa/
2. Verificación de estado → `verificarPermiso()`
3. Diálogo informativo con "Ahora no" / "Continuar" → `mostrarDialogoInformativo()`
4. `.request()` → `solicitarPermiso()`
5. Rechazos y `openAppSettings()` → `gestionarRechazoPermiso()`

## Evidencia de pruebas (entregable 3, tómalas tú en el dispositivo)
- Flujo aprobado: Usar → Continuar → Permitir.
- Flujo rechazado: Usar → Continuar → No permitir (SnackBar con plan alterno).
- Ajustes: rechazar dos veces / bloquear → botón Ajustes; revocar desde Ajustes y volver a la app (el estado se actualiza solo).

## Entregables de la actividad
1. MATRIZ_PERMISOS.md  2. Código (lib/main.dart, subir a Git)  3. Capturas.
