import 'package:campus_market/app/app.dart';
import 'package:campus_market/app/router/app_router.dart';
import 'package:campus_market/app/widgets/welcome_motion.dart';
import 'package:campus_market/features/auth/viewmodels/account_view_model.dart';
import 'package:campus_market/features/catalog/viewmodels/catalog_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> launchWelcome(
  WidgetTester tester,
  double width, {
  double scale = 1,
  bool reducedMotion = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountSessionProvider.overrideWith((ref) => Stream.value(null)),
        recentProductsProvider.overrideWith(
          (ref) => throw StateError('Guest must not request products'),
        ),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 900),
          textScaler: TextScaler.linear(scale),
          disableAnimations: reducedMotion,
        ),
        child: const CampusMarketApp(),
      ),
    ),
  );
  if (reducedMotion) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }
}

void main() {
  testWidgets('El fondo se puede pausar, reanudar y abandonar', (tester) async {
    await launchWelcome(tester, 390, reducedMotion: false);
    expect(find.text('Pausar fondo'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.tap(find.text('Pausar fondo'));
    await tester.pumpAndSettle();
    expect(find.text('Animar fondo'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    await tester.tap(find.text('Animar fondo'));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.ensureVisible(find.text('Crear mi cuenta'));
    await tester.tap(find.text('Crear mi cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Registro'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  for (final (width, scale) in [
    (320.0, 1.0),
    (390.0, 1.0),
    (768.0, 1.0),
    (1024.0, 1.0),
    (1440.0, 1.0),
    (320.0, 2.0),
  ]) {
    testWidgets('Bienvenida completa a $width px y escala $scale', (
      tester,
    ) async {
      await launchWelcome(tester, width, scale: scale);
      expect(find.text('Crear mi cuenta'), findsOneWidget);
      expect(find.text('Productos recientes'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Quiero ser parte'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Quiero ser parte'));
      await tester.pumpAndSettle();
      expect(find.text('Registro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Categorías editoriales y accesos a registro e ingreso', (
    tester,
  ) async {
    await launchWelcome(tester, 1280);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Tecnología'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tecnología'));
    await tester.pumpAndSettle();
    expect(find.text('Equípate para\nlo que viene.'), findsOneWidget);
    await tester.ensureVisible(find.text('Quiero explorar tecnología'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quiero explorar tecnología'));
    await tester.pumpAndSettle();
    expect(find.text('Registro'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CampusMarketApp)),
    );
    container.read(appRouterProvider).go('/');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya tengo cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio de sesión'), findsOneWidget);
    container.read(appRouterProvider).go('/catalog');
    await tester.pumpAndSettle();
    expect(find.text('Inicio de sesión'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Movimiento reducido muestra todas las secciones sin animación', (
    tester,
  ) async {
    await launchWelcome(tester, 390, reducedMotion: true);
    expect(find.text('Pausar fondo'), findsNothing);
    final reveals = find.descendant(
      of: find.byType(WelcomeReveal),
      matching: find.byType(FadeTransition),
    );
    for (final fade in tester.widgetList<FadeTransition>(reveals)) {
      expect(fade.opacity.value, 1);
      expect(fade.opacity.isAnimating, isFalse);
    }
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}
