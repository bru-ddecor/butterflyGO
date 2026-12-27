import 'package:butterfly_go/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Exibe o nome do aplicativo com o tema claro', (tester) async {
    await tester.pumpWidget(const ButterflyGoApp());

    expect(find.text('Butterfly GO!'), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.colorScheme.primary, const Color(0xFF2E7D33));
    expect(theme.colorScheme.secondary, const Color(0xFF0D1A59));
    expect(theme.scaffoldBackgroundColor, Colors.white);
  });
}
