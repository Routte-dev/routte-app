import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../core/utils/google_maps_launcher.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class ActiveTripScreen extends StatefulWidget {
  const ActiveTripScreen({super.key});

  static const routeName = '/active-trip';

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  var _index = 0;
  final _visited = <int>{};
  final _skipped = <int>{};

  @override
  Widget build(BuildContext context) {
    final route = context.watch<RouteController>().currentRoute;
    final stop = route.stops[_index];
    final progress = (_index + 1) / route.stops.length;

    return Scaffold(
      extendBody: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF12161B), AppTheme.canvas],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
            children: [
              _TripHeader(
                route: route,
                progress: progress,
                onClose: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              _StopProgress(
                count: route.stops.length,
                index: _index,
                visited: _visited,
                skipped: _skipped,
              ),
              const SizedBox(height: 18),
              _ActiveStopCard(stop: stop, index: _index, total: route.stops.length),
              const SizedBox(height: 16),
              _Highlights(stop: stop),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 30,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () => _openMap(route, stop),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Open in Google Maps'),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _skip,
                      icon: const Icon(Icons.skip_next),
                      label: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _complete,
                      icon: const Icon(Icons.check),
                      label: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _complete() {
    setState(() => _visited.add(_index));
    _advance();
  }

  void _skip() {
    setState(() => _skipped.add(_index));
    _advance();
  }

  void _advance() {
    final route = context.read<RouteController>().currentRoute;
    if (_index >= route.stops.length - 1) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Trip complete'),
          content: Text(
            'Visited ${_visited.length} stops and skipped ${_skipped.length}.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() => _index += 1);
  }

  Future<void> _openMap(GeneratedRoute route, RouteStop stop) async {
    final opened = await GoogleMapsLauncher.openStop(stop, route.city);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps')),
      );
    }
  }
}

class _TripHeader extends StatelessWidget {
  const _TripHeader({
    required this.route,
    required this.progress,
    required this.onClose,
  });

  final GeneratedRoute route;
  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ACTIVE ROUTTE',
                    style: TextStyle(
                      color: AppTheme.sand,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    route.city,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'End trip',
              onPressed: onClose,
              icon: const Icon(Icons.flag_outlined),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: AppTheme.surface2,
            valueColor: const AlwaysStoppedAnimation(AppTheme.coral),
          ),
        ),
      ],
    );
  }
}

class _StopProgress extends StatelessWidget {
  const _StopProgress({
    required this.count,
    required this.index,
    required this.visited,
    required this.skipped,
  });

  final int count;
  final int index;
  final Set<int> visited;
  final Set<int> skipped;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          Expanded(
            child: Container(
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _colorFor(i),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: i == index ? AppTheme.coral : AppTheme.line,
                ),
              ),
              child: Text(
                '${i + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          if (i != count - 1) const SizedBox(width: 7),
        ],
      ],
    );
  }

  Color _colorFor(int i) {
    if (i == index) return AppTheme.coral;
    if (visited.contains(i)) return AppTheme.sage.withValues(alpha: .72);
    if (skipped.contains(i)) return AppTheme.surface3;
    return AppTheme.surface2;
  }
}

class _ActiveStopCard extends StatelessWidget {
  const _ActiveStopCard({
    required this.stop,
    required this.index,
    required this.total,
  });

  final RouteStop stop;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 270,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AssetResolver.forStop(stop), fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x11080A0D), Color(0xE6080A0D)],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STOP ${index + 1} OF $total - ${stop.time}',
                        style: const TextStyle(
                          color: AppTheme.sand,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        stop.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 30,
                              height: 1.02,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stop.description),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoPill(icon: Icons.star, label: stop.rating.toStringAsFixed(1)),
                    const SizedBox(width: 8),
                    _InfoPill(icon: Icons.timer_outlined, label: '~${stop.dwellMinutes ?? 45} min'),
                    const SizedBox(width: 8),
                    _InfoPill(icon: Icons.groups_outlined, label: stop.crowdLevel),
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

class _Highlights extends StatelessWidget {
  const _Highlights({required this.stop});

  final RouteStop stop;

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
          Text('Good to know', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in stop.highlights)
                Chip(
                  avatar: const Icon(Icons.check, size: 14),
                  label: Text(item),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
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
          color: AppTheme.surface2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppTheme.coral, size: 15),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
