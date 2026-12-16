import 'package:material_ui/material_ui.dart';

/// Reveals content once, when it enters the viewport. Never changes scroll input.
class WelcomeReveal extends StatefulWidget {
  const WelcomeReveal({required this.child, this.order = 0, super.key});

  final Widget child;
  final int order;

  @override
  State<WelcomeReveal> createState() => _WelcomeRevealState();
}

class _WelcomeRevealState extends State<WelcomeReveal>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 650 + widget.order * 100),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  ScrollPosition? _position;
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_checkVisibility);
      _position = position;
      _position?.addListener(_checkVisibility);
    }
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _revealed = true;
      _controller.value = 1;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
    }
  }

  void _checkVisibility() {
    if (!mounted || _revealed) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height - 24 &&
        top + box.size.height > 0) {
      _revealed = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisibility);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    // Keep content reachable by assistive technology before its visual reveal.
    alwaysIncludeSemantics: true,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, .045),
        end: Offset.zero,
      ).animate(_curve),
      child: widget.child,
    ),
  );
}

/// A restrained pointer response; touch users receive the same content.
class WelcomeTilt extends StatefulWidget {
  const WelcomeTilt({required this.child, super.key});
  final Widget child;

  @override
  State<WelcomeTilt> createState() => _WelcomeTiltState();
}

class _WelcomeTiltState extends State<WelcomeTilt> {
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => MouseRegion(
        onHover: reduced
            ? null
            : (event) {
                setState(() {
                  _offset = Offset(
                    (event.localPosition.dx / constraints.maxWidth - .5).clamp(
                      -.5,
                      .5,
                    ),
                    (event.localPosition.dy / constraints.maxHeight - .5).clamp(
                      -.5,
                      .5,
                    ),
                  );
                });
              },
        onExit: (_) => setState(() => _offset = Offset.zero),
        child: TweenAnimationBuilder<Offset>(
          tween: Tween(end: reduced ? Offset.zero : _offset),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: widget.child,
          builder: (context, offset, child) => Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .001)
              ..rotateX(-offset.dy * .06)
              ..rotateY(offset.dx * .06),
            child: child,
          ),
        ),
      ),
    );
  }
}
