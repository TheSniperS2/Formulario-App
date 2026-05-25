import 'package:flutter_test/flutter_test.dart';
import 'package:formulario_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows the student grade form', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const StudentGradeApp());
    await tester.pumpAndSettle();

    expect(find.text('Calculadora de nota final'), findsOneWidget);
    expect(find.text('Datos principales'), findsOneWidget);
    expect(find.text('Notas y porcentajes'), findsOneWidget);
    expect(find.text('Calcular y ver resumen'), findsOneWidget);
  });
}
