import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class MarketContainer extends StatelessWidget {
  const MarketContainer({
    required this.child,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth >= AppLayout.desktop
            ? AppSpace.xLarge
            : AppSpace.regular;
        return Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class MarketPage extends StatelessWidget {
  const MarketPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xLarge),
        child: MarketContainer(child: child),
      ),
    );
  }
}
