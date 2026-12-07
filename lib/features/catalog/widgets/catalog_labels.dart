import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../products/models/product.dart';

extension ProductConditionLabel on ProductCondition {
  String get label => switch (this) {
    ProductCondition.newItem => 'Nuevo',
    ProductCondition.used => 'Usado',
  };
}

String formatPrice(int centavos) {
  final parts = (centavos / 100).toStringAsFixed(2).split('.');
  return 'Bs ${parts.first},${parts.last}';
}

class CategoryTag extends StatelessWidget {
  const CategoryTag({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class ConditionTag extends StatelessWidget {
  const ConditionTag(this.condition, {super.key});

  final ProductCondition condition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = condition == ProductCondition.newItem;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isNew
            ? theme.colorScheme.secondaryContainer
            : theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppSpace.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.small,
          vertical: AppSpace.xSmall,
        ),
        child: Text(
          condition.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isNew
                ? theme.colorScheme.onSecondaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Datos de demostración',
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
