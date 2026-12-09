import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../auth/models/auth_user.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../auth/views/account_form.dart';
import '../models/profile.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(accountSessionProvider).asData?.value;
    if (user == null) return const Center(child: CircularProgressIndicator());
    final profile = ref.watch(currentProfileProvider(user.id));
    final provider = accountViewModelProvider(AccountPage.profile);
    final action = ref.watch(provider);
    final vm = ref.read(provider.notifier);
    return profile.when(
      data: (value) => _ProfileForm(
        key: ValueKey(user.id),
        user: user,
        profile: value,
        action: action,
        vm: vm,
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(accountError(error)),
            TextButton(
              onPressed: () => ref.invalidate(currentProfileProvider(user.id)),
              child: const Text('Reintentar'),
            ),
            TextButton(
              onPressed: action.isLoading ? null : vm.logout,
              child: const Text('Cerrar sesión'),
            ),
            AccountFeedback(action),
          ],
        ),
      ),
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({
    super.key,
    required this.user,
    required this.profile,
    required this.action,
    required this.vm,
  });
  final AuthUser user;
  final Profile? profile;
  final AsyncValue<String?> action;
  final AccountViewModel vm;
  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.profile?.fullName ?? '';
  late String _university = widget.profile?.university ?? '';
  @override
  Widget build(BuildContext context) => AccountForm(
    title: 'Perfil',
    formKey: _form,
    children: [
      Text(widget.user.email),
      TextFormField(
        initialValue: _name,
        decoration: const InputDecoration(labelText: 'Nombre completo'),
        onChanged: (v) => _name = v,
        validator: (v) => validateProfileField(v, 100),
      ),
      TextFormField(
        initialValue: _university,
        decoration: const InputDecoration(labelText: 'Universidad'),
        onChanged: (v) => _university = v,
        validator: (v) => validateProfileField(v, 120),
      ),
      AccountFeedback(widget.action),
      FilledButton(
        onPressed: widget.action.isLoading
            ? null
            : () {
                if (_form.currentState!.validate()) {
                  widget.vm.saveProfile(
                    widget.user.id,
                    _name,
                    _university,
                    widget.profile?.avatarUrl,
                  );
                }
              },
        child: const Text('Guardar perfil'),
      ),
      TextButton(
        onPressed: () => context.goNamed(AppRoute.myProducts.name),
        child: const Text('Mis publicaciones'),
      ),
      OutlinedButton(
        onPressed: widget.action.isLoading ? null : widget.vm.logout,
        child: const Text('Cerrar sesión'),
      ),
    ],
  );
}
