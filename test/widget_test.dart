import 'package:campus_market/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Muestra CampusMarket y navega a las secciones iniciales', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CampusMarketApp()));
    await tester.pumpAndSettle();
    expect(find.text('CampusMarket'), findsOneWidget);

    for (final section in ['Catálogo', 'Favoritos', 'Perfil']) {
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();

      expect(find.text(section), findsOneWidget);
      expect(find.text('Sección en preparación'), findsOneWidget);

      await tester.tap(find.text('Volver al inicio'));
      await tester.pumpAndSettle();
      expect(find.text('CampusMarket'), findsOneWidget);
    }
  });
}
