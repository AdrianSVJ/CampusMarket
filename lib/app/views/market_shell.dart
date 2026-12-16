import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/market_layout.dart';
import '../router/app_routes.dart';

const _destinations = [
  (AppRoute.home, 'Inicio', Icons.home_outlined, Icons.home),
  (AppRoute.catalog, 'Catálogo', Icons.storefront_outlined, Icons.storefront),
  (AppRoute.favorites, 'Favoritos', Icons.favorite_border, Icons.favorite),
  (AppRoute.profile, 'Perfil', Icons.person_outline, Icons.person),
];

class MarketShell extends StatelessWidget {
  const MarketShell({required this.path, required this.child, super.key});

  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final section = switch (path) {
      '/' => 0,
      '/catalog' => 1,
      '/favorites' => 2,
      '/profile' ||
      '/my-products' ||
      '/login' ||
      '/register' ||
      '/reset-password' => 3,
      _ => 1,
    };
    final isTopLevel = _destinations.any(
      (destination) => destination.$1.path == path,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop =
            constraints.maxWidth >= AppLayout.desktop &&
            MediaQuery.textScalerOf(context).scale(14) <= 20;
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(desktop ? 72 : 64),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                bottom: false,
                child: MarketContainer(
                  alignment: Alignment.center,
                  child: Row(
                    children: [
                      if (!isTopLevel)
                        BackButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.goNamed(_destinations[section].$1.name);
                            }
                          },
                        ),
                      if (desktop) ...[
                        const _Wordmark(),
                        Expanded(
                          child: _DesktopNavigation(selectedIndex: section),
                        ),
                      ] else
                        const Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _Wordmark(),
                          ),
                        ),
                      if (desktop)
                        MarketButton(
                          label: 'Publicar',
                          icon: Icons.add,
                          onPressed: () =>
                              context.goNamed(AppRoute.publish.name),
                        )
                      else
                        IconButton.filledTonal(
                          tooltip: 'Publicar',
                          onPressed: () =>
                              context.goNamed(AppRoute.publish.name),
                          icon: const Icon(Icons.add),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: child,
          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  selectedIndex: section,
                  onDestinationSelected: (index) =>
                      context.goNamed(_destinations[index].$1.name),
                  destinations: [
                    for (final (_, label, icon, selectedIcon) in _destinations)
                      NavigationDestination(
                        icon: Icon(icon),
                        selectedIcon: Icon(selectedIcon),
                        label: label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (index, (route, label, _, _)) in _destinations.indexed)
          Flexible(
            child: TextButton(
              onPressed: () => context.goNamed(route.name),
              style: selectedIndex == index
                  ? TextButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                    )
                  : TextButton.styleFrom(
                      foregroundColor: colors.onSurfaceVariant,
                    ),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () => context.goNamed(AppRoute.home.name),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xSmall),
        foregroundColor: theme.colorScheme.onSurface,
      ),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Campus'),
            TextSpan(
              text: 'Market',
              style: TextStyle(color: theme.colorScheme.primary),
            ),
          ],
        ),
        style: theme.textTheme.titleLarge?.copyWith(letterSpacing: -0.8),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
