import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../core/utils/google_maps_launcher.dart';
import '../active_trip/active_trip_screen.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class RouteDetailScreen extends StatelessWidget {
  const RouteDetailScreen({super.key});

  static const routeName = '/route';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final route = controller.currentRoute;
    final totalDwell = route.totalDwellMinutes;
    final hours = '${totalDwell ~/ 60}h ${totalDwell % 60}m';

    return Scaffold(
      extendBody: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0E16), AppTheme.canvas, Color(0xFF05070C)],
            stops: [0, .5, 1],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _Header(
                onBack: () => Navigator.pop(context),
                onRegenerate: () => controller.createRoute(),
                onMap: () => _openFirstStop(context, route),
                onSave: () async {
                  await controller.saveCurrentRoute();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Route saved')),
                  );
                },
              ),
              _Hero(route: route, hours: hours),
              if (route.openingLine != null || route.persona != null)
                _StoryBand(route: route),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                child: Row(
                  children: [
                    Text(
                      'THE PATH',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.6,
                          ),
                    ),
                    const Spacer(),
                    _PathChip(label: '${route.stops.length} stops'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 118),
                child: Column(
                  children: [
                    for (var i = 0; i < route.stops.length; i++)
                      _RouteStopTile(
                        stop: route.stops[i],
                        index: i,
                        total: route.stops.length,
                        isHero: i == 0,
                        onRemove: route.stops.length <= 2
                            ? null
                            : () => controller.removeStop(route.stops[i].id),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Add stop flow is coming next'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add a stop'),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      route.momentOfDay,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55FF6B35),
                blurRadius: 24,
                offset: Offset(0, 9),
              ),
            ],
          ),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              padding: EdgeInsets.zero,
            ),
            onPressed: () =>
                Navigator.of(context).pushNamed(ActiveTripScreen.routeName),
            child: Ink(
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.coral, AppTheme.rose],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Text('Start this ROUTTE')),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openFirstStop(BuildContext context, GeneratedRoute route) async {
    final opened = await GoogleMapsLauncher.openStop(route.stops.first, route.city);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps')),
      );
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onRegenerate,
    required this.onMap,
    required this.onSave,
  });

  final VoidCallback onBack;
  final VoidCallback onRegenerate;
  final VoidCallback onMap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.chevron_left),
          ),
          const Spacer(),
          Text(
            'ROUTTE',
            style: GoogleFonts.unbounded(
              color: AppTheme.ink,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface.withValues(alpha: .72),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.line),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Regenerate',
                  onPressed: onRegenerate,
                  icon: const Icon(Icons.refresh, size: 18),
                ),
                IconButton(
                  tooltip: 'Save',
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                ),
                IconButton(
                  tooltip: 'Map',
                  onPressed: onMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.route,
    required this.hours,
  });

  final GeneratedRoute route;
  final String hours;

  @override
  Widget build(BuildContext context) {
    final words = route.name.split(' ');
    final firstLine = words.take(3).join(' ');
    final secondLine = words.skip(3).join(' ');
    final heroHeight = (MediaQuery.sizeOf(context).height * .38)
        .clamp(280.0, 340.0)
        .toDouble();

    return Container(
      height: heroHeight,
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0xCC000000),
            blurRadius: 56,
            offset: Offset(0, 22),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AssetResolver.forStop(route.stops.first), fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x2207090F),
                  Color(0xAA07090F),
                  Color(0xF207090F),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: Row(
              children: [
                _HeroChip(
                  icon: Icons.location_on_outlined,
                  label: '${route.city} ${route.daypart.name}',
                ),
                const Spacer(),
                const _HeroChip(
                  icon: Icons.group_outlined,
                  label: 'Co-Routte',
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  route.date.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.coral,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  firstLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 29,
                      ),
                ),
                Text(
                  secondLine.isEmpty ? route.concept : secondLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.instrumentSerif(
                    color: Colors.white,
                    fontSize: 31,
                    fontStyle: FontStyle.italic,
                    height: .94,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _InlineStat(
                      icon: Icons.location_on_outlined,
                      label: '${route.stops.length} stops',
                    ),
                    _InlineStat(
                      icon: Icons.directions_walk,
                      label: route.totalDistance,
                    ),
                    _InlineStat(
                      icon: Icons.schedule,
                      label: hours,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line.withValues(alpha: .65)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppTheme.coral),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineStat extends StatelessWidget {
  const _InlineStat({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.coral),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.ink,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _StoryBand extends StatelessWidget {
  const _StoryBand({required this.route});

  final GeneratedRoute route;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line.withValues(alpha: .75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (route.persona != null) ...[
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.coral, size: 15),
                const SizedBox(width: 6),
                Text(
                  'FOR THE ${route.persona!.toUpperCase()}',
                  style: const TextStyle(
                    color: AppTheme.coral,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (route.openingLine != null)
            Text(
              '"${route.openingLine!}"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    height: 1.25,
                  ),
            ),
        ],
      ),
    );
  }
}

class _PathChip extends StatelessWidget {
  const _PathChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.muted,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _RouteStopTile extends StatelessWidget {
  const _RouteStopTile({
    required this.stop,
    required this.index,
    required this.total,
    required this.isHero,
    required this.onRemove,
  });

  final RouteStop stop;
  final int index;
  final int total;
  final bool isHero;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isHero ? AppTheme.coral : AppTheme.surface2,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isHero ? AppTheme.coral : AppTheme.line,
                    ),
                    boxShadow: isHero
                        ? const [
                            BoxShadow(
                              color: Color(0x88F97316),
                              blurRadius: 16,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isHero ? Colors.white : AppTheme.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (index < total - 1)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppTheme.coral, Color(0x44F97316)],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 112),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isHero ? AppTheme.coral : AppTheme.line,
                  width: isHero ? 1.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isHero
                        ? const Color(0x55F97316)
                        : const Color(0x88000000),
                    blurRadius: isHero ? 28 : 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 96,
                        height: 112,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              AssetResolver.forStop(stop),
                              fit: BoxFit.cover,
                            ),
                            if (isHero)
                              Positioned(
                                left: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.coral,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Signature',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Wrap(
                                spacing: 7,
                                runSpacing: 5,
                                children: [
                                  Text(
                                    stop.time,
                                    style: const TextStyle(
                                      color: AppTheme.ink,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  _TypeBadge(label: stop.category),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                stop.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 15),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 13,
                                    color: AppTheme.muted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    stop.rating.toStringAsFixed(1),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      stop.dwellMinutes == null
                                          ? stop.mood
                                          : '~${stop.dwellMinutes} min',
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      alignment: Alignment.center,
                      color: AppTheme.surface2.withValues(alpha: .65),
                      child: const Icon(
                        Icons.drag_indicator,
                        color: AppTheme.muted,
                        size: 17,
                      ),
                    ),
                  ),
                  if (onRemove != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: IconButton.filledTonal(
                        constraints: const BoxConstraints.tightFor(
                          width: 28,
                          height: 28,
                        ),
                        padding: EdgeInsets.zero,
                        tooltip: 'Remove',
                        onPressed: onRemove,
                        icon: const Icon(Icons.close, size: 14),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.coralSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.coral.withValues(alpha: .3)),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.coral,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: .6,
        ),
      ),
    );
  }
}
