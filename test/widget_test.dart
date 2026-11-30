import 'package:flutter_test/flutter_test.dart';

import 'package:taskflow/main.dart';

void main() {
  testWidgets('abre na splash e vai para o login', (tester) async {
    await tester.pumpWidget(const TaskFlowApp());

    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Seu tempo, no seu ritmo.'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
