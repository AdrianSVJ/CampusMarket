import 'package:material_ui/material_ui.dart';

class MarketButton extends StatelessWidget {
  const MarketButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final leading = icon == null ? null : Icon(icon, size: 20);
    final text = Text(label);
    return outlined
        ? OutlinedButton.icon(onPressed: onPressed, icon: leading, label: text)
        : FilledButton.icon(onPressed: onPressed, icon: leading, label: text);
  }
}

class MarketTextField extends StatelessWidget {
  const MarketTextField({
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.trailing,
    this.onChanged,
    this.textInputAction,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon),
        suffixIcon: trailing,
      ),
    );
  }
}

class MarketSearchField extends StatelessWidget {
  const MarketSearchField({
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, child) => MarketTextField(
        label: 'Buscar productos',
        hint: 'Por ejemplo, mochila',
        icon: Icons.search,
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        trailing: value.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Borrar búsqueda',
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}

Future<bool> showMarketConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmar',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        MarketButton(
          label: confirmLabel,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
