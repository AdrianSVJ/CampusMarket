import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/catalog/views/catalog_view.dart';
import '../../features/catalog/views/product_detail_view.dart';
import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/section_scaffold.dart';
import '../views/home_view.dart';
import '../views/market_shell.dart';
import 'app_routes.dart';

final appRouter = createAppRouter();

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
          _preview(
            AppRoute.favorites,
            title: 'Favoritos',
            icon: Icons.favorite_border,
            message: 'Aquí aparecerán las publicaciones que guardes.',
            actions: (context) => [
              _link(context, 'Explorar catálogo', AppRoute.catalog),
            ],
          ),
          _preview(
            AppRoute.profile,
            title: 'Perfil',
            icon: Icons.person_outline,
            message: 'Aquí podrás consultar tu cuenta y tus publicaciones.',
            actions: (context) => [
              _link(context, 'Iniciar sesión', AppRoute.login),
              _link(
                context,
                'Mis publicaciones',
                AppRoute.myProducts,
                outlined: true,
              ),
            ],
          ),
          _preview(
            AppRoute.publish,
            title: 'Publicar producto',
            icon: Icons.add_box_outlined,
            message: 'El formulario de publicación estará disponible al integrar las cuentas.',
            actions: (context) => [
              _link(context, 'Ir al catálogo', AppRoute.catalog),
            ],
          ),
          GoRoute(
            path: AppRoute.product.path,
            name: AppRoute.product.name,
            builder: (context, state) => ProductDetailView(
              productId: state.pathParameters['productId']!,
            ),
            routes: [
              _preview(
                AppRoute.editProduct,
                relativePath: 'edit',
                title: 'Editar producto',
                icon: Icons.edit_outlined,
                message: 'El formulario de edición estará disponible para la persona que publicó el producto.',
              ),
              GoRoute(
                path: 'map',
                name: AppRoute.productMap.name,
                builder: (context, state) => ProductMapPreview(
                  productId: state.pathParameters['productId']!,
                ),
              ),
            ],
          ),
          _preview(
            AppRoute.myProducts,
            title: 'Mis publicaciones',
            icon: Icons.inventory_2_outlined,
            message: 'Aquí aparecerán los productos que publiques.',
            actions: (context) => [
              _link(context, 'Publicar producto', AppRoute.publish),
            ],
          ),
          _preview(
            AppRoute.login,
            title: 'Inicio de sesión',
            icon: Icons.login,
            message: 'El acceso estará disponible al integrar las cuentas.',
            actions: (context) => [
              _link(context, 'Crear cuenta', AppRoute.register),
              _link(
                context,
                'Recuperar contraseña',
                AppRoute.resetPassword,
                outlined: true,
              ),
            ],
          ),
          _preview(
            AppRoute.register,
            title: 'Registro',
            icon: Icons.person_add_outlined,
            message: 'El registro estará disponible al integrar las cuentas.',
            actions: (context) => [
              _link(context, 'Ir al inicio de sesión', AppRoute.login),
            ],
          ),
          _preview(
            AppRoute.resetPassword,
            title: 'Recuperación de contraseña',
            icon: Icons.lock_reset,
            message:
                'La recuperación estará disponible al integrar las cuentas.',
            actions: (context) => [
              _link(context, 'Ir al inicio de sesión', AppRoute.login),
            ],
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
  String? relativePath,
  List<Widget> Function(BuildContext)? actions,
}) {
  return GoRoute(
    path: relativePath ?? route.path,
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
