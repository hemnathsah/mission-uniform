import 'dart:async';

import 'package:material_ui/material_ui.dart';

class AnimatedReveal extends StatefulWidget {
  const AnimatedReveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  State<AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<AnimatedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.055),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  void _scheduleReveal() {
    _delayTimer?.cancel();

    if (widget.delay <= 0) {
      _controller.forward();
      return;
    }

    _delayTimer = Timer(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedReveal oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.delay != widget.delay) {
      _delayTimer?.cancel();
      _controller.reset();
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
