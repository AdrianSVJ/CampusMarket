import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class MarketLoading extends StatelessWidget {
  const MarketLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpace.section),
        child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
      ),
    );
  }
}

class MarketFeedback extends StatelessWidget {
  const MarketFeedback({
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SizedBox(
          width: double.infinity,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 32, color: theme.colorScheme.primary),
                  const SizedBox(height: AppSpace.regular),
                  Text(
                    title,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpace.small),
                  Text(message, textAlign: TextAlign.center),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.large),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpace.small,
                      runSpacing: AppSpace.small,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
