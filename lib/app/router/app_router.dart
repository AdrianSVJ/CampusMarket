import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/repository_providers.dart';
import '../../features/auth/viewmodels/account_view_model.dart';
import '../../features/auth/views/auth_view.dart';
import '../../features/profile/views/profile_view.dart';
import '../../features/map/views/product_map_view.dart';
import '../../features/map/views/pickup_location_picker.dart';
import '../../features/products/views/publication_editor.dart';
import '../../features/products/views/my_listings_view.dart';

import '../../features/catalog/views/catalog_view.dart';
import '../../features/catalog/views/product_detail_view.dart';
import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/section_scaffold.dart';
import '../views/home_view.dart';
import '../views/market_shell.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final online = ref.watch(configuredSupabaseProvider) != null;
  final router = createAppRouter(
    redirect: (context, state) async {
      final route = AppRoute.values
          .where((r) => r.name == state.topRoute?.name)
          .firstOrNull;
      final personal =
          route == AppRoute.profile ||
          route == AppRoute.myProducts ||
          route == AppRoute.publish ||
          route == AppRoute.editProduct;
      final protected =
          personal ||
          (online &&
              (route?.requiresSession == true || route == AppRoute.catalog));
      final session = ref.read(accountSessionProvider);
      final user = session.isLoading
          ? await ref
                .read(accountSessionProvider.future)
                .onError((_, _) => null)
          : session.asData?.value;
      if (user?.isPasswordRecovery == true) {
        return route == AppRoute.resetPassword
            ? null
            : AppRoute.resetPassword.path;
      }
      if (user == null && protected) return AppRoute.login.path;
      if (session.hasError && route == AppRoute.home) {
        return AppRoute.login.path;
      }
      if (user != null &&
          (route == AppRoute.login ||
              route == AppRoute.register ||
              route == AppRoute.resetPassword)) {
        return AppRoute.profile.path;
      }
      return null;
    },
  );
  ref.listen(accountSessionProvider, (_, _) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});

/// La integración de Auth puede suministrar la redirección y los cambios de sesión.
GoRouter createAppRouter({
  GoRouterRedirect? redirect,
  Listenable? refreshListenable,
}) {
  return GoRouter(
    redirect: redirect,
    refreshListenable: refreshListenable,
    errorBuilder: (context, state) => Scaffold(
      body: SectionScaffold(
        title: 'Página no disponible',
        icon: Icons.wrong_location_outlined,
        message: 'Revisa la dirección o vuelve al inicio.',
        actions: [_link(context, 'Volver al inicio', AppRoute.home)],
      ),
    ),
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            MarketShell(path: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoute.home.path,
            name: AppRoute.home.name,
            builder: (context, state) => const HomeView(),
          ),
          GoRoute(
            path: AppRoute.catalog.path,
            name: AppRoute.catalog.name,
            builder: (context, state) => const CatalogView(),
          ),
          GoRoute(
            path: AppRoute.map.path,
            name: AppRoute.map.name,
            builder: (_, _) => const ProductMapView(),
          ),
          _preview(
            AppRoute.favorites,
            title: 'Favoritos',
            icon: Icons.favorite_border,
            message: 'Aquí aparecerán las publicaciones que guardes.',
            actions: (context) => [
              _link(context, 'Explorar catálogo', AppRoute.catalog),
            ],
          ),
          GoRoute(
            path: AppRoute.profile.path,
            name: AppRoute.profile.name,
            builder: (_, _) => const ProfileView(),
          ),
          GoRoute(
            path: AppRoute.publish.path,
            name: AppRoute.publish.name,
            builder: (_, _) => _publicationEditor(),
          ),
          GoRoute(
            path: AppRoute.product.path,
            name: AppRoute.product.name,
            builder: (context, state) => ProductDetailView(
              productId: state.pathParameters['productId']!,
            ),
            routes: [
              GoRoute(
                path: 'edit',
                name: AppRoute.editProduct.name,
                builder: (_, state) =>
                    _publicationEditor(id: state.pathParameters['productId']!),
              ),
              GoRoute(
                path: 'map',
                name: AppRoute.productMap.name,
                builder: (context, state) => ProductMapView(
                  productId: state.pathParameters['productId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoute.myProducts.path,
            name: AppRoute.myProducts.name,
            builder: (_, _) => const MyListingsView(),
          ),
          for (final (route, page) in const [
            (AppRoute.login, AccountPage.login),
            (AppRoute.register, AccountPage.register),
            (AppRoute.resetPassword, AccountPage.recovery),
          ])
            GoRoute(
              path: route.path,
              name: route.name,
              builder: (_, _) => AuthView(page, key: ValueKey(page)),
            ),
        ],
      ),
    ],
  );
}

GoRoute _preview(
  AppRoute route, {
  required String title,
  required IconData icon,
  required String message,
  List<Widget> Function(BuildContext)? actions,
}) {
  return GoRoute(
    path: route.path,
    name: route.name,
    builder: (context, state) => SectionScaffold(
      title: title,
      icon: icon,
      message: message,
      actions: actions?.call(context) ?? const [],
    ),
  );
}

Widget _link(
  BuildContext context,
  String label,
  AppRoute route, {
  bool outlined = false,
}) {
  return MarketButton(
    label: label,
    outlined: outlined,
    onPressed: () => context.goNamed(route.name),
  );
}

Widget _publicationEditor({String? id}) => ProviderScope(
  overrides: [
    pickupSelectorProvider.overrideWithValue(
      (context, initial) => showPickupLocationPicker(context, initial: initial),
    ),
  ],
  child: PublicationEditor(id: id),
);
