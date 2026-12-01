import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('Renderiza a tela inicial da Agência de Turismo', (WidgetTester tester) async {
    await tester.pumpWidget(const AgenciaTurismoApp());
    await tester.pump();
    expect(find.text('Agência de Turismo'), findsOneWidget);
    expect(find.text('Novo Pacote'), findsOneWidget);
  });
}
