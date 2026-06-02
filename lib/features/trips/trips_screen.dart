import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../shared/widgets/routte_scaffold.dart';
import '../active_trip/active_trip_screen.dart';
import '../route_detail/route_detail_screen.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final route = controller.currentRoute;
    final saved = controller.savedRoutes;
    final picks = controller.pickedStops;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        const RoutteHeader(kicker: 'Trips - current, saved, and picked'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 116),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CurrentTripCard(
                route: route,
                onOpen: () =>
                    Navigator.of(context).pushNamed(RouteDetailScreen.routeName),
                onStart: () =>
                    Navigator.of(context).pushNamed(ActiveTripScreen.routeName),
              ),
              const SizedBox(height: 22),
              _HeaderRow(title: 'Saved routes', count: saved.length),
              const SizedBox(height: 12),
              if (saved.isEmpty)
                const _EmptyBlock(
                  icon: Icons.bookmark_border,
                  title: 'No saved routes yet',
                  body: 'Save a route from route detail and it will appear here.',
                )
              else
                for (final item in saved)
                  _SavedRouteRow(
                    route: item,
                    onOpen: () =>
                        Navigator.of(context).pushNamed(RouteDetailScreen.routeName),
                    onRemove: () => controller.removeSavedRoute(item.id),
                  ),
              const SizedBox(height: 22),
              _HeaderRow(title: 'Picked places', count: picks.length),
              const SizedBox(height: 12),
              if (picks.isEmpty)
                const _EmptyBlock(
                  icon: Icons.add_circle_outline,
                  title: 'Nothing picked yet',
                  body: 'Add places in Explore to personalize your next route.',
                )
              else
                _PickedGrid(picks: picks),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentTripCard extends StatelessWidget {
  const _CurrentTripCard({
    required this.route,
    required this.onOpen,
    required this.onStart,
  });

  final GeneratedRoute route;
  final VoidCallback onOpen;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final totalDwell = route.totalDwellMinutes;
    final duration = '${totalDwell ~/ 60}h ${totalDwell % 60}m';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  AssetResolver.forStop(route.stops.first),
                  fit: BoxFit.cover,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x16080A0D), Color(0xEA080A0D)],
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
                        '${route.city.toUpperCase()} - ${route.date.toUpperCase()}',
                        style: const TextStyle(
                          color: AppTheme.sand,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        route.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 25,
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
              children: [
                Row(
                  children: [
                    _MiniStat(label: 'Stops', value: '${route.stops.length}'),
                    _MiniStat(label: 'Distance', value: route.totalDistance),
                    _MiniStat(label: 'Duration', value: duration),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onOpen,
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Detail'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onStart,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start'),
                      ),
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

class _SavedRouteRow extends StatelessWidget {
  const _SavedRouteRow({
    required this.route,
    required this.onOpen,
    required this.onRemove,
  });

  final GeneratedRoute route;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.asset(
            AssetResolver.forStop(route.stops.first),
            width: 54,
            height: 54,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(route.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${route.city} - ${route.stops.length} stops'),
        trailing: IconButton(
          tooltip: 'Remove saved route',
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline),
        ),
        onTap: onOpen,
      ),
    );
  }
}

class _PickedGrid extends StatelessWidget {
  const _PickedGrid({required this.picks});

  final List<RouteStop> picks;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: picks.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: .9,
      ),
      itemBuilder: (context, index) {
        final stop = picks[index];
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                AssetResolver.forStop(stop),
                height: 102,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.all(9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      stop.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.surface2,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.line),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyBlock extends StatelessWidget {
  const _EmptyBlock({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.coral),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
