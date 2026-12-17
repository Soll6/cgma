import 'package:flutter_test/flutter_test.dart';

import 'package:cgma/main.dart';
import 'package:cgma/screens/producer_home.dart';

void main() {
  testWidgets("Le portail d'accès démo CGMA s'ouvre en premier", (WidgetTester tester) async {
    await tester.pumpWidget(const CgmaApp());
    await tester.pump();

    expect(find.text("Portail d'accès global — CGMA"), findsOneWidget);
    expect(find.text('Producteur / Coopérative'), findsWidgets);
    expect(find.text('Connexion Admin SI'), findsOneWidget);
  });

  testWidgets('Une carte de rôle mène à son portail', (WidgetTester tester) async {
    await tester.pumpWidget(const CgmaApp());
    await tester.pump();

    final access = find.text('Connexion Producteur');
    await tester.ensureVisible(access);
    await tester.pump();
    await tester.tap(access);
    await tester.pumpAndSettle();

    expect(find.byType(ProducerHomeScreen), findsOneWidget);
  });
}
