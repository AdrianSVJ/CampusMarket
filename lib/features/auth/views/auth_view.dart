import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/config/repository_providers.dart';
import '../viewmodels/account_view_model.dart';
import 'account_form.dart';

class AuthView extends ConsumerStatefulWidget {
  const AuthView(this.page, {super.key});
  final AccountPage page;
  @override
  ConsumerState<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends ConsumerState<AuthView> {
  final _form = GlobalKey<FormState>();
  String _email = '', _password = '', _name = '', _university = '';
  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final register = page == AccountPage.register;
    final login = page == AccountPage.login;
    final session = ref.watch(accountSessionProvider);
    final online = ref.watch(configuredSupabaseProvider) != null;
    final recovery =
        page == AccountPage.recovery &&
        session.asData?.value?.isPasswordRecovery == true;
    final provider = accountViewModelProvider(page);
    final action = ref.watch(provider);
    final vm = ref.read(provider.notifier);
    final title = login
        ? 'Inicio de sesión'
        : register
        ? 'Registro'
        : recovery
        ? 'Nueva contraseña'
        : 'Recuperación de contraseña';
    return AccountForm(
      title: title,
      formKey: _form,
      children: [
        if (!online)
          const Text(
            'El acceso a cuentas requiere una conexión configurada con Supabase.',
          ),
        if (session.hasError) Text(accountError(session.error)),
        if (!recovery)
          TextFormField(
            key: const ValueKey('email'),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Correo electrónico'),
            onChanged: (v) => _email = v,
            validator: (v) =>
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
                ? null
                : 'Escribe un correo válido.',
          ),
        if (login || register || recovery)
          TextFormField(
            key: const ValueKey('password'),
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            autofillHints: [
              login ? AutofillHints.password : AutofillHints.newPassword,
            ],
            decoration: InputDecoration(
              labelText: recovery ? 'Nueva contraseña' : 'Contraseña',
            ),
            onChanged: (v) => _password = v,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Escribe tu contraseña.';
              return !login && v.length < 8
                  ? 'Usa al menos 8 caracteres.'
                  : null;
            },
          ),
        if (register) ...[
          TextFormField(
            decoration: const InputDecoration(labelText: 'Nombre completo'),
            onChanged: (v) => _name = v,
            validator: (v) => validateProfileField(v, 100),
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Universidad'),
            onChanged: (v) => _university = v,
            validator: (v) => validateProfileField(v, 120),
          ),
        ],
        AccountFeedback(action),
        FilledButton(
          onPressed: action.isLoading || !online
              ? null
              : () async {
                  if (!_form.currentState!.validate()) return;
                  if (login) {
                    await vm.login(_email, _password);
                  } else if (register) {
                    await vm.register(_email, _password, _name, _university);
                  } else if (recovery) {
                    await vm.changePassword(_password);
                  } else {
                    await vm.requestReset(_email);
                  }
                },
          child: Text(
            login
                ? 'Iniciar sesión'
                : register
                ? 'Registrar cuenta'
                : recovery
                ? 'Guardar contraseña'
                : 'Enviar enlace',
          ),
        ),
        if (login) ...[
          TextButton(
            onPressed: () => context.goNamed(AppRoute.register.name),
            child: const Text('Crear cuenta'),
          ),
          TextButton(
            onPressed: () => context.goNamed(AppRoute.resetPassword.name),
            child: const Text('Recuperar contraseña'),
          ),
        ] else if (!recovery)
          TextButton(
            onPressed: () => context.goNamed(AppRoute.login.name),
            child: const Text('Ir al inicio de sesión'),
          ),
      ],
    );
  }
}
