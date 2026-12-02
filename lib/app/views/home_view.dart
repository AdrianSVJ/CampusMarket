import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CampusMarket')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Compraventa universitaria'),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => context.push('/catalog'),
                    child: const Text('Catálogo'),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push('/favorites'),
                    child: const Text('Favoritos'),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push('/profile'),
                    child: const Text('Perfil'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
