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
    'Reading taste profile',
    'Finding nearby gems',
    'Sequencing the stops',
    'Checking time and distance',
  ];

  late final AnimationController _motion;
  Timer? _phaseTimer;
  Timer? _doneTimer;
  var _phase = 0;
  var _progress = .12;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _phaseTimer = Timer.periodic(const Duration(milliseconds: 760), (_) {
      if (!mounted) return;
      setState(() {
        _phase = math.min(_phase + 1, _phases.length - 1);
        _progress = math.min(.94, _progress + .23);
      });
    });
    _doneTimer = Timer(const Duration(milliseconds: 3400), () {
      if (!mounted) return;
      context.read<RouteController>().createRoute();
      setState(() => _progress = 1);
      Navigator.of(context).pushReplacementNamed(RouteDetailScreen.routeName);
    });
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _doneTimer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final city = controller.city;
    final route = controller.currentRoute;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF12161B), AppTheme.canvas],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    const Spacer(),
                    const _StatusPill(),
                  ],
                ),
                const Spacer(),
                Text(
                  'Creating your ROUTTE',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 31,
                        height: 1.05,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  city,
                  style: const TextStyle(
                    color: AppTheme.sand,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 22),
                _MapPreview(
                  motion: _motion,
                  imagePath: AssetResolver.forStop(route.stops.first),
                  progress: _progress,
                ),
                const SizedBox(height: 22),
                _ProgressPanel(
                  progress: _progress,
                  activePhase: _phase,
                  phases: _phases,
                ),
                const Spacer(),
                Text(
                  route.concept,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({
    required this.motion,
    required this.imagePath,
    required this.progress,
  });

  final Animation<double> motion;
  final String imagePath;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 266,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 34,
            offset: Offset(0, 16),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(imagePath, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x44080A0D), Color(0xF2080A0D)],
              ),
            ),
          ),
          CustomPaint(painter: _RouteLinePainter(progress)),
          AnimatedBuilder(
            animation: motion,
            builder: (context, _) {
              final y = 166 - (motion.value * 18);
              return Positioned(
                left: 188,
                top: y,
                child: const _MovingPin(),
              );
            },
          ),
          const Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Row(
              children: [
                _TinyMetric(icon: Icons.place_outlined, label: 'stops'),
                SizedBox(width: 8),
                _TinyMetric(icon: Icons.schedule_outlined, label: 'timing'),
                SizedBox(width: 8),
                _TinyMetric(icon: Icons.route_outlined, label: 'route'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({
    required this.progress,
    required this.activePhase,
    required this.phases,
  });

  final double progress;
  final int activePhase;
  final List<String> phases;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  phases[activePhase],
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppTheme.coral,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.surface2,
              valueColor: const AlwaysStoppedAnimation(AppTheme.coral),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < phases.length; i++)
            _PhaseRow(
              label: phases[i],
              active: i == activePhase,
              done: i < activePhase,
            ),
        ],
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({
    required this.label,
    required this.active,
    required this.done,
  });

  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(
            done
                ? Icons.check_circle
                : active
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
            size: 16,
            color: done || active ? AppTheme.coral : AppTheme.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: active ? AppTheme.ink : AppTheme.muted,
                fontSize: 12,
                fontWeight: active ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovingPin extends StatelessWidget {
  const _MovingPin();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppTheme.coral,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x77FF6B35),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.navigation_rounded, color: Colors.white, size: 19),
    );
  }
}

class _TinyMetric extends StatelessWidget {
  const _TinyMetric({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.surface.withValues(alpha: .78),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.sand, size: 17),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, color: AppTheme.sage, size: 14),
            SizedBox(width: 6),
            Text(
              'AI planning',
              style: TextStyle(
                color: AppTheme.ink,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  const _RouteLinePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .18, size.height * .70)
      ..cubicTo(
        size.width * .36,
        size.height * .42,
        size.width * .52,
        size.height * .88,
        size.width * .74,
        size.height * .45,
      )
      ..quadraticBezierTo(
        size.width * .84,
        size.height * .25,
        size.width * .66,
        size.height * .18,
      );

    final base = Paint()
      ..color = AppTheme.ink.withValues(alpha: .25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, base);

    final metric = path.computeMetrics().first;
    final visible = metric.extractPath(0, metric.length * progress);
    final active = Paint()
      ..color = AppTheme.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(visible, active);

    for (final point in [
      Offset(size.width * .18, size.height * .70),
      Offset(size.width * .48, size.height * .63),
      Offset(size.width * .74, size.height * .45),
      Offset(size.width * .66, size.height * .18),
    ]) {
      canvas.drawCircle(point, 5, Paint()..color = AppTheme.canvas);
      canvas.drawCircle(point, 3, Paint()..color = AppTheme.sand);
    }
  }

  @override
  bool shouldRepaint(covariant _RouteLinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
