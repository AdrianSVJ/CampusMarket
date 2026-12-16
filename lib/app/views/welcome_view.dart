import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/market_layout.dart';
import '../router/app_routes.dart';
import '../widgets/welcome_motion.dart';
import '../widgets/welcome_backdrop.dart';

const _ink = Color(0xFF24204E);
const _soft = Color(0xFFEEEDFF);

/// Public, editorial content. Product data stays behind the existing session.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) => WelcomeBackdrop(
    child: MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WelcomeReveal(child: _WelcomeHero()),
          const SizedBox(height: 24),
          const WelcomeReveal(order: 1, child: _CommunityStrip()),
          const SizedBox(height: 64),
          const WelcomeReveal(child: _CategoryStories()),
          const SizedBox(height: 64),
          const WelcomeReveal(child: _HowItWorks()),
          const SizedBox(height: 64),
          const WelcomeReveal(child: _JoinCommunity()),
          const SizedBox(height: 32),
          Text(
            'Hecho para la vida universitaria. Pensado para volver a usar.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 850 &&
            MediaQuery.textScalerOf(context).scale(16) < 24;
        final copy = Padding(
          padding: EdgeInsets.all(wide ? 40 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Eyebrow('COMPRAVENTA ENTRE ESTUDIANTES'),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Tu próxima\ngran idea,\n'),
                      TextSpan(
                        text: 'a tu alcance.',
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontSize: wide ? 58 : 40,
                    color: _ink,
                    letterSpacing: -2,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Lo que necesitas para este semestre. Lo que alguien más puede aprovechar del anterior.',
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  MarketButton(
                    label: 'Crear mi cuenta',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.goNamed(AppRoute.register.name),
                  ),
                  MarketButton(
                    label: 'Ya tengo cuenta',
                    outlined: true,
                    onPressed: () => context.goNamed(AppRoute.login.name),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Compra, vende y conecta con tu comunidad.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        );
        return Container(
          decoration: BoxDecoration(
            color: _soft,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFE0DDF8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: wide
              ? Row(
                  children: [
                    Expanded(flex: 11, child: copy),
                    const Expanded(flex: 10, child: _CampusShowcase()),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [copy, const _CampusShowcase()],
                ),
        );
      },
    );
  }
}

class _CampusShowcase extends StatelessWidget {
  const _CampusShowcase();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: AspectRatio(
      aspectRatio: .98,
      child: WelcomeTilt(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(100).copyWith(
                topLeft: const Radius.circular(180),
                bottomRight: const Radius.circular(28),
              ),
              child: Image.asset(
                'assets/images/campus-still-life.jpg',
                fit: BoxFit.cover,
                semanticLabel:
                    'Mochila, cuadernos y audífonos para la vida universitaria',
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: 24,
              child: Align(
                alignment: Alignment.centerLeft,
                child: _FloatingBadge(
                  icon: Icons.auto_awesome_outlined,
                  label: 'Nuevas oportunidades',
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Align(
                alignment: Alignment.centerRight,
                child: _FloatingBadge(
                  icon: Icons.eco_outlined,
                  label: 'Más vida a tus cosas',
                  green: true,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({
    required this.icon,
    required this.label,
    this.green = false,
  });
  final IconData icon;
  final String label;
  final bool green;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: green ? const Color(0xFFD1FAE5) : Colors.white,
      borderRadius: BorderRadius.circular(50),
      boxShadow: const [
        BoxShadow(
          color: Color(0x180F172A),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: green ? const Color(0xFF065F46) : _ink),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: green ? const Color(0xFF065F46) : _ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text, {this.color = _ink});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
      color: color,
    ),
  );
}

class _CommunityStrip extends StatelessWidget {
  const _CommunityStrip();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 32,
    runSpacing: 16,
    children: [
      for (final (icon, label) in const [
        (Icons.school_outlined, 'De estudiante a estudiante'),
        (Icons.favorite_border_rounded, 'Guarda lo que te gusta'),
        (Icons.location_on_outlined, 'Acuerda un punto de encuentro'),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
    ],
  );
}

const _stories = [
  (
    label: 'Libros',
    icon: Icons.menu_book_rounded,
    color: Color(0xFFEEEAFE),
    title: 'Las buenas ideas\npasan de mano en mano.',
    copy: 'Dale otra oportunidad a ese libro que te acompañó todo el semestre. Puede ser justo lo que otro estudiante necesita.',
    detail: 'Lecturas que siguen su historia',
    action: 'Quiero encontrar mi próximo libro',
  ),
  (
    label: 'Tecnología',
    icon: Icons.headphones_rounded,
    color: Color(0xFFE0F2FE),
    title: 'Equípate para\nlo que viene.',
    copy: 'Calculadoras, audífonos y herramientas para tus proyectos. Encuentra opciones nuevas y usadas dentro de tu comunidad.',
    detail: 'Herramientas para tus próximas ideas',
    action: 'Quiero explorar tecnología',
  ),
  (
    label: 'Para el campus',
    icon: Icons.backpack_rounded,
    color: Color(0xFFD1FAE5),
    title: 'Todo listo para\nun nuevo comienzo.',
    copy: 'Desde la mochila de todos los días hasta los materiales de tu próxima entrega. Haz espacio y conecta con quien los necesita.',
    detail: 'Esenciales que van contigo',
    action: 'Quiero descubrir más',
  ),
];

class _CategoryStories extends StatefulWidget {
  const _CategoryStories();
  @override
  State<_CategoryStories> createState() => _CategoryStoriesState();
}

class _CategoryStoriesState extends State<_CategoryStories> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final story = _stories[_selected];
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('UN CAMPUS. MUCHAS POSIBILIDADES.'),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            'Encuentra tu siguiente esencial.',
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, item) in _stories.indexed)
              ChoiceChip(
                avatar: Icon(item.icon, size: 18),
                label: Text(item.label),
                selected: index == _selected,
                showCheckmark: false,
                onSelected: (_) => setState(() => _selected = index),
              ),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 280),
          child: Container(
            key: ValueKey(_selected),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: story.color,
              borderRadius: BorderRadius.circular(28),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 660;
                final illustration = ExcludeSemantics(
                  child: SizedBox(
                    width: wide ? 220 : double.infinity,
                    height: wide ? 240 : 140,
                    child: Center(
                      child: Transform.rotate(
                        angle: -.12,
                        child: Container(
                          width: wide ? 160 : 115,
                          height: wide ? 190 : 120,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .75),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x100F172A),
                                blurRadius: 24,
                                offset: Offset(8, 16),
                              ),
                            ],
                          ),
                          child: Icon(
                            story.icon,
                            size: wide ? 88 : 64,
                            color: _ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                final content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.detail.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        story.title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: _ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      story.copy,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton.icon(
                      onPressed: () => context.goNamed(AppRoute.register.name),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                      label: Text(story.action),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crea tu cuenta para consultar las publicaciones disponibles.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                );
                return wide
                    ? Row(
                        children: [
                          illustration,
                          const SizedBox(width: 32),
                          Expanded(child: content),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          illustration,
                          const SizedBox(height: 24),
                          content,
                        ],
                      );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Eyebrow('MENOS VUELTAS. MÁS CONEXIONES.'),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            'Del “lo necesito” al “lo encontré”.',
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 850 ? 3 : 1;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final (index, (icon, title, copy)) in const [
                  (
                    Icons.person_add_alt_1_outlined,
                    'Hazte parte',
                    'Crea tu cuenta y completa tu perfil para empezar a conectar con otros estudiantes.',
                  ),
                  (
                    Icons.manage_search_rounded,
                    'Encuentra o publica',
                    'Busca por categoría y precio, guarda favoritos o publica lo que ya no usas.',
                  ),
                  (
                    Icons.chat_bubble_outline_rounded,
                    'Pónganse de acuerdo',
                    'Contacta al vendedor por WhatsApp y acuerden la entrega en un punto público.',
                  ),
                ].indexed)
                  SizedBox(
                    width:
                        (constraints.maxWidth - (columns - 1) * 16) / columns,
                    child: WelcomeReveal(
                      order: index,
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  icon,
                                  color: theme.colorScheme.primary,
                                  size: 30,
                                ),
                                Text(
                                  '0${index + 1}',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),
                            Text(title, style: theme.textTheme.titleLarge),
                            const SizedBox(height: 12),
                            Text(
                              copy,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _JoinCommunity extends StatelessWidget {
  const _JoinCommunity();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF29244C), Color(0xFF373084)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(32),
    ),
    child: Column(
      children: [
        const Icon(Icons.eco_outlined, color: Color(0xFFA7F3D0), size: 36),
        const SizedBox(height: 20),
        const _Eyebrow(
          'DALE OTRA VIDA. HAZ ESPACIO PARA MÁS.',
          color: Color(0xFFA7F3D0),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            'Tu comunidad.\nTu próximo hallazgo.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontSize: 36),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Ese libro, esa mochila, esa nueva oportunidad.\nTodo empieza conectando.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFE0DDF8), height: 1.6),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD1FAE5),
            foregroundColor: const Color(0xFF064E3B),
          ),
          onPressed: () => context.goNamed(AppRoute.register.name),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('Quiero ser parte'),
        ),
      ],
    ),
  );
}
