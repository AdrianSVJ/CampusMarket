import 'package:go_router/go_router.dart';

import '../../shared/widgets/section_scaffold.dart';
import '../views/home_view.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeView()),
    GoRoute(
      path: '/catalog',
      builder: (context, state) => const SectionScaffold(title: 'Catálogo'),
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const SectionScaffold(title: 'Favoritos'),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const SectionScaffold(title: 'Perfil'),
    ),
  ],
);
