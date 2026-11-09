import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/main.dart';

void main() {
  testWidgets('a tela de abertura mostra o nome do app e depois abre o login',
      (tester) async {
    await tester.pumpWidget(const TaskFlowApp());

    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Seu tempo, no seu ritmo.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('TaskFlow'), findsNothing);
  });
}
