import 'package:flutter_test/flutter_test.dart';
import 'package:permisos_otono/main.dart';

void main() {
  testWidgets('Muestra los 5 recursos sensibles', (tester) async {
    await tester.pumpWidget(const PermisosApp());
    for (final n in ['Cámara', 'GPS', 'Micrófono', 'Multimedia', 'Contactos']) {
      expect(find.text(n), findsOneWidget);
    }
  });
}
