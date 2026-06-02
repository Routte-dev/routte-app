import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../shared/widgets/route_stop_card.dart';
import '../../shared/widgets/routte_scaffold.dart';
import '../active_trip/active_trip_screen.dart';
import '../generating/generating_screen.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _locations = [
    'Lampang, Thailand',
    'Chiang Mai, Thailand',
    'Bangkok, Thailand',
    'Phuket, Thailand',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final route = controller.currentRoute;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        RoutteHeader(
          kicker: 'Spatial AI - today tailored for ${controller.city}',
          action: IconButton(
            tooltip: 'Change location',
            icon: const Icon(Icons.place_outlined),
            onPressed: () => _showLocationSheet(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 108),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroRouteCard(
                route: route,
                location: controller.lastLocation,
                onChangeLocation: () => _showLocationSheet(context),
                onCreate: () {
                  Navigator.of(context).pushNamed(GeneratingScreen.routeName);
                },
              ),
              const SizedBox(height: 16),
              _RouteSnapshot(
                route: route,
                onStart: () {
                  controller.createRoute();
                  Navigator.of(context).pushNamed(ActiveTripScreen.routeName);
                },
              ),
              const SizedBox(height: 26),
              Text(
                'Suggested rhythm',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in TransportMode.values)
                    ChoiceChip(
                      selected: controller.transport == mode,
                      label: Text(_transportLabel(mode)),
                      avatar: Icon(_transportIcon(mode), size: 18),
                      onSelected: (_) => controller.setTransport(mode),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('First stops', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              for (final stop in route.stops.take(3))
                RouteStopCard(stop: stop, compact: true),
            ],
          ),
        ),
      ],
    );
  }

  void _showLocationSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final controller = context.read<RouteController>();
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Text('Choose city', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final location in _locations)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(location),
                  onTap: () async {
                    await controller.setLocation(location);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroRouteCard extends StatelessWidget {
  const _HeroRouteCard({
    required this.route,
    required this.location,
    required this.onChangeLocation,
    required this.onCreate,
  });

  final GeneratedRoute route;
  final String location;
  final VoidCallback onChangeLocation;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final height = size.height.clamp(0, 9999) * .58;
    final firstLine = route.name.contains(' ')
        ? route.name.split(' ').take(2).join(' ')
        : route.name;
    final secondLine = route.name.split(' ').skip(2).join(' ');

    return SizedBox(
      height: height.clamp(360, 460).toDouble(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onCreate,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AssetResolver.heroHome, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x22000000),
                        Color(0xAA07090F),
                        Color(0xF207090F),
                      ],
                      stops: [.05, .48, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: 16,
                  child: Row(
                    children: [
                      Expanded(
                        child: _GlassPill(
                          icon: Icons.location_on_outlined,
                          label: location,
                          onTap: onChangeLocation,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _LivePill(),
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
                        '${route.city.toUpperCase()} - TODAY',
                        style: const TextStyle(
                          color: AppTheme.coral,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        firstLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 39,
                                ),
                      ),
                      Text(
                        secondLine.isEmpty ? 'we go?' : secondLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.instrumentSerif(
                          color: Colors.white,
                          fontSize: 48,
                          fontStyle: FontStyle.italic,
                          height: .94,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.coral,
                              AppTheme.coralGlow,
                              AppTheme.rose,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x99F97316),
                              blurRadius: 30,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.explore,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Create ROUTTE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        route.concept,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteSnapshot extends StatelessWidget {
  const _RouteSnapshot({
    required this.route,
    required this.onStart,
  });

  final GeneratedRoute route;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final dwell = route.totalDwellMinutes;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.line.withValues(alpha: .82)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          _MiniMetric(
            icon: Icons.place_outlined,
            value: '${route.stops.length}',
            label: 'stops',
          ),
          _MiniMetric(
            icon: Icons.directions_walk,
            value: route.totalDistance,
            label: 'distance',
          ),
          _MiniMetric(
            icon: Icons.schedule,
            value: '${dwell ~/ 60}h',
            label: 'pace',
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Start trip',
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppTheme.surface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.line),
            ),
            child: Icon(icon, size: 17, color: AppTheme.coral),
          ),
          const SizedBox(width: 8),
          Flexible(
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
                    fontSize: 13,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.surface.withValues(alpha: .74),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.line.withValues(alpha: .82)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppTheme.coral),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right,
                size: 15,
                color: AppTheme.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .62),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.line.withValues(alpha: .72)),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.coral,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 7, height: 7),
            ),
            SizedBox(width: 6),
            Text(
              'live',
              style: TextStyle(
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

String _transportLabel(TransportMode mode) {
  return switch (mode) {
    TransportMode.walk => 'Walk',
    TransportMode.motorbike => 'Motorbike',
    TransportMode.car => 'Car',
  };
}

IconData _transportIcon(TransportMode mode) {
  return switch (mode) {
    TransportMode.walk => Icons.directions_walk,
    TransportMode.motorbike => Icons.two_wheeler,
    TransportMode.car => Icons.directions_car,
  };
}
