import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/market_layout.dart';
import '../viewmodels/account_view_model.dart';

class AccountForm extends StatelessWidget {
  const AccountForm({
    required this.title,
    required this.formKey,
    required this.children,
    super.key,
  });
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => MarketPage(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

class AccountFeedback extends StatelessWidget {
  const AccountFeedback(this.action, {super.key});
  final AsyncValue<String?> action;
  @override
  Widget build(BuildContext context) {
    final message = action.hasError ? accountError(action.error) : action.value;
    if (action.isLoading) return const LinearProgressIndicator();
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: TextStyle(
          color: action.hasError ? Theme.of(context).colorScheme.error : null,
        ),
      ),
    );
  }
}

String? validateProfileField(String? value, int max) {
  final length = (value ?? '').trim().length;
  return length < 2 || length > max
      ? 'Escribe entre 2 y $max caracteres.'
      : null;
}
