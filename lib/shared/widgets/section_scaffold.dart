import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'market_feedback.dart';
import 'market_layout.dart';

/// Presentación común para las rutas que aún esperan su integración.
class SectionScaffold extends StatelessWidget {
  const SectionScaffold({
    required this.title,
    required this.icon,
    required this.message,
    this.actions = const [],
    super.key,
  });

  final String title;
  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.large),
          MarketFeedback(
            icon: icon,
            title: 'Vista preliminar',
            message: message,
            actions: actions,
          ),
        ],
      ),
    );
  }
}
