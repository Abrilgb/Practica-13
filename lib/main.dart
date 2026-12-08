import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

// ---------------------------------------------------------------
// Paleta otoñal
// ---------------------------------------------------------------
class Otono {
  static const crema = Color(0xFFFFF4E0);
  static const naranja = Color(0xFFC2571A);
  static const mostaza = Color(0xFFE0A030);
  static const cafe = Color(0xFF5D3A1A);
  static const rojo = Color(0xFF8C2F1B);
  static const hoja = Color(0xFF7A8B3A);
}

void main() => runApp(const PermisosApp());

class PermisosApp extends StatelessWidget {
  const PermisosApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Otono.naranja,
      primary: Otono.naranja,
      secondary: Otono.mostaza,
      surface: Otono.crema,
    );
    return MaterialApp(
      title: 'Permisos Otoño',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: Otono.crema,
        appBarTheme: const AppBarTheme( 
          backgroundColor: Otono.cafe,
          foregroundColor: Otono.crema,
        ),
      ),
      home: const PermisosPage(),
    );
  }
}

// ---------------------------------------------------------------
// Modelo de recurso sensible (Cámara, GPS, Micrófono, Multimedia, Contactos)
// ---------------------------------------------------------------
class RecursoSensible {
  final String nombre;
  final String descripcion;
  final IconData icono;
  final Permission permiso;
  final String tituloDialogo;
  final String textoDialogo;
  final String accionConcedida;
  final String planAlterno;

  const RecursoSensible({
    required this.nombre,
    required this.descripcion,
    required this.icono,
    required this.permiso,
    required this.tituloDialogo,
    required this.textoDialogo,
    required this.accionConcedida,
    required this.planAlterno,
  });
}

final List<RecursoSensible> recursos = [
  RecursoSensible(
    nombre: 'Cámara',
    descripcion: 'Captura de evidencia visual.',
    icono: Icons.photo_camera,
    permiso: Permission.camera,
    tituloDialogo: 'Acceso a Cámara Requerido',
    textoDialogo: 'Necesitamos la cámara para escanear tu código QR.',
    accionConcedida: 'Abriendo escáner QR...',
    planAlterno: 'Ingreso manual de folio',
  ),
  RecursoSensible(
    nombre: 'GPS',
    descripcion: 'Coordenadas en tiempo real.',
    icono: Icons.place,
    permiso: Permission.location,
    tituloDialogo: 'Acceso a Ubicación Requerido',
    textoDialogo: 'Necesitamos tu ubicación para geolocalizar tu reporte.',
    accionConcedida: 'Obteniendo coordenadas...',
    planAlterno: 'Selección manual en mapa',
  ),
  RecursoSensible(
    nombre: 'Micrófono',
    descripcion: 'Grabación de notas de voz.',
    icono: Icons.mic,
    permiso: Permission.microphone,
    tituloDialogo: 'Acceso a Micrófono Requerido',
    textoDialogo: 'Necesitamos el micrófono para dictar tus observaciones.',
    accionConcedida: 'Iniciando grabación de nota de voz...',
    planAlterno: 'Entrada por teclado',
  ),
  RecursoSensible(
    nombre: 'Multimedia',
    descripcion: 'Acceso granular a galería.',
    icono: Icons.folder_open,
    permiso: Permission.photos,
    tituloDialogo: 'Acceso a Galería Requerido',
    textoDialogo: 'Necesitamos tus imágenes para adjuntarlas como evidencia.',
    accionConcedida: 'Abriendo galería...',
    planAlterno: 'Tomar la foto directamente con la cámara',
  ),
  RecursoSensible(
    nombre: 'Contactos',
    descripcion: 'Lectura selectiva de agenda.',
    icono: Icons.contacts,
    permiso: Permission.contacts,
    tituloDialogo: 'Acceso a Contactos Requerido',
    textoDialogo: 'Necesitamos tu agenda para elegir a quién notificar.',
    accionConcedida: 'Abriendo agenda...',
    planAlterno: 'Escribir el contacto manualmente',
  ),
];

// ---------------------------------------------------------------
// Pantalla principal
// ---------------------------------------------------------------
class PermisosPage extends StatefulWidget {
  const PermisosPage({super.key});

  @override
  State<PermisosPage> createState() => _PermisosPageState();
}

class _PermisosPageState extends State<PermisosPage>
    with WidgetsBindingObserver {
  final Map<Permission, PermissionStatus> _estados = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refrescarEstados();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Revocación externa: al volver de Ajustes se vuelve a consultar el estado.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refrescarEstados();
  }

  Future<void> _refrescarEstados() async {
    for (final r in recursos) {
      _estados[r.permiso] = await r.permiso.status;
    }
    if (mounted) setState(() {});
  }

  void _mensaje(String texto, {SnackBarAction? accion}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto), action: accion));
  }

  // Paso 2 · Verificación de estado
  Future<void> verificarPermiso(RecursoSensible r) async {
    final status = await r.permiso.status;
    _estados[r.permiso] = status;

    if (status.isGranted || status.isLimited) {
      ejecutarAccion(r);
    } else if (status.isPermanentlyDenied) {
      // Paso 2 de la práctica: bloqueado → Ajustes del sistema
      await openAppSettings();
    } else if (status.isDenied) {
      // Paso 2: denegado/no solicitado → diálogo informativo antes de pedir
      if (!mounted) return;
      mostrarDialogoInformativo(r);
    } else {
      gestionarRechazoPermiso();
    }
    if (mounted) setState(() {});
  }

  // Paso 3 · Diálogo informativo (sin coerción, con botón de cancelar)
  void mostrarDialogoInformativo(RecursoSensible r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(r.tituloDialogo),
        content: Text(r.textoDialogo),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _mensaje('Sin permiso. Alternativa: ${r.planAlterno}.');
            },
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              solicitarPermiso(r);
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  // Paso 4 · Solicitud con .request()
  Future<void> solicitarPermiso(RecursoSensible r) async {
    final resultado = await r.permiso.request();
    _estados[r.permiso] = resultado;

    if (resultado.isGranted || resultado.isLimited) {
      ejecutarAccion(r);
    } else if (resultado.isPermanentlyDenied) {
      gestionarRechazoPermiso();
    } else {
      // Rechazo temporal: se reintenta en la próxima acción del usuario.
      _mensaje('Permiso denegado. Alternativa: ${r.planAlterno}.');
    }
    if (mounted) setState(() {});
  }

  // Paso 5 · Rechazo permanente → Ajustes
  void gestionarRechazoPermiso() {
    _mensaje(
      'Permiso bloqueado. Habilítalo en Ajustes.',
      accion: SnackBarAction(
        label: 'Ajustes',
        onPressed: () => openAppSettings(),
      ),
    );
  }

  void ejecutarAccion(RecursoSensible r) => _mensaje(r.accionConcedida);

  // ------------------------- UI -------------------------
  (String, Color, IconData) _etiqueta(PermissionStatus? s) {
    if (s == null) return ('Consultando', Otono.cafe, Icons.hourglass_empty);
    if (s.isGranted || s.isLimited) {
      return ('Concedido', Otono.hoja, Icons.check_circle);
    }
    if (s.isPermanentlyDenied) {
      return ('Bloqueado', Otono.rojo, Icons.block);
    }
    if (s.isDenied) return ('Pendiente / denegado', Otono.mostaza, Icons.help);
    return ('Restringido', Otono.rojo, Icons.lock);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permisos · Otoño'),
        actions: [
          IconButton(
            tooltip: 'Actualizar estados',
            onPressed: _refrescarEstados,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Recursos sensibles',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Otono.cafe,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Cada recurso se solicita solo al ejecutar la acción, '
            'con explicación previa y plan alterno si lo rechazas.',
            style: TextStyle(color: Otono.cafe),
          ),
          const SizedBox(height: 12),
          for (final r in recursos) _tarjeta(r),
        ],
      ),
    );
  }

  Widget _tarjeta(RecursoSensible r) {
    final (texto, color, iconoEstado) = _etiqueta(_estados[r.permiso]);
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0x26C2571A),
              child: Icon(r.icono, color: Otono.naranja),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.nombre,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(r.descripcion),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(iconoEstado, size: 16, color: color),
                    const SizedBox(width: 4),
                    Text(texto,
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.w600)),
                  ]),
                ],
              ),
            ),
            FilledButton(
              onPressed: () => verificarPermiso(r),
              child: const Text('Usar'),
            ),
          ],
        ),
      ),
    );
  }
}
