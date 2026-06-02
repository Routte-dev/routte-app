import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../route_detail/route_detail_screen.dart';
import '../routes/application/route_controller.dart';

class GeneratingScreen extends StatefulWidget {
  const GeneratingScreen({super.key});

  static const routeName = '/generating';

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen>
    with SingleTickerProviderStateMixin {
  static const _phases = [
    'Reading your taste profile...',
    'Discovering nearby places...',
    'Sequencing a cinematic day...',
    'Optimizing distance and timing...',
  ];

  late final AnimationController _controller;
  Timer? _phaseTimer;
  Timer? _doneTimer;
  var _phase = 0;
  var _progress = .08;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _phaseTimer = Timer.periodic(const Duration(milliseconds: 850), (_) {
      if (!mounted) return;
      setState(() {
        _phase = (_phase + 1).clamp(0, _phases.length - 1);
        _progress = math.min(.92, _progress + .22);
      });
    });
    _doneTimer = Timer(const Duration(milliseconds: 3600), () {
      if (!mounted) return;
      final controller = context.read<RouteController>();
      controller.createRoute();
      setState(() => _progress = 1);
      Navigator.of(context).pushReplacementNamed(RouteDetailScreen.routeName);
    });
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _doneTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final city = context.watch<RouteController>().city;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(.4, -.45),
            radius: 1.1,
            colors: [Color(0x4423CFA4), AppTheme.canvas],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _controller.value * math.pi * 2,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x6646F0C8),
                            blurRadius: 56,
                            spreadRadius: -16,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(AssetResolver.topoPattern, fit: BoxFit.cover),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0x4407090F), Color(0xCC07090F)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 38),
                  Text(
                    'Creating your ROUTTE',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    city,
                    style: const TextStyle(
                      color: AppTheme.coral,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 26),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 6,
                      backgroundColor: AppTheme.surface2,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.coral),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: Text(
                      _phases[_phase],
                      key: ValueKey(_phase),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
