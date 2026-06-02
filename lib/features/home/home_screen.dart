import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../shared/widgets/routte_scaffold.dart';
import '../active_trip/active_trip_screen.dart';
import '../generating/generating_screen.dart';
import '../route_detail/route_detail_screen.dart';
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
          kicker: 'Plan a cleaner day in ${controller.city}',
          action: IconButton(
            tooltip: 'Change location',
            icon: const Icon(Icons.place_outlined),
            onPressed: () => _showLocationSheet(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 116),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TodayPanel(
                route: route,
                location: controller.lastLocation,
                onLocationTap: () => _showLocationSheet(context),
                onOpenRoute: () =>
                    Navigator.of(context).pushNamed(RouteDetailScreen.routeName),
              ),
              const SizedBox(height: 16),
              _BuilderPanel(
                controller: controller,
                onCreate: () =>
                    Navigator.of(context).pushNamed(GeneratingScreen.routeName),
              ),
              const SizedBox(height: 22),
              _SectionHeader(
                title: 'Today preview',
                actionLabel: 'View all',
                onAction: () =>
                    Navigator.of(context).pushNamed(RouteDetailScreen.routeName),
              ),
              const SizedBox(height: 12),
              _StopTimeline(stops: route.stops.take(4).toList()),
              const SizedBox(height: 18),
              _QuickActions(
                onStart: () {
                  controller.createRoute();
                  Navigator.of(context).pushNamed(ActiveTripScreen.routeName);
                },
                onSave: () async {
                  await controller.saveCurrentRoute();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Route saved')),
                  );
                },
              ),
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
      backgroundColor: AppTheme.surface,
      builder: (context) {
        final controller = context.read<RouteController>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose city', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final location in _locations)
                  _SheetLocationRow(
                    location: location,
                    selected: controller.lastLocation == location,
                    onTap: () async {
                      await controller.setLocation(location);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayPanel extends StatelessWidget {
  const _TodayPanel({
    required this.route,
    required this.location,
    required this.onLocationTap,
    required this.onOpenRoute,
  });

  final GeneratedRoute route;
  final String location;
  final VoidCallback onLocationTap;
  final VoidCallback onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final totalDwell = route.totalDwellMinutes;
    final duration = '${totalDwell ~/ 60}h ${totalDwell % 60}m';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 218,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AssetResolver.heroHome, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x22080A0D), Color(0xE6080A0D)],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 14,
                  right: 14,
                  child: Row(
                    children: [
                      Expanded(
                        child: _IconPill(
                          icon: Icons.location_on_outlined,
                          label: location,
                          onTap: onLocationTap,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _IconPill(
                        icon: Icons.auto_awesome,
                        label: route.daypart.name,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        route.date.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.sand,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        route.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 29,
                              height: 1.02,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        route.concept,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: const Color(0xFFD8D3C8),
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
                    _MetricCell(
                      icon: Icons.place_outlined,
                      value: '${route.stops.length}',
                      label: 'Stops',
                    ),
                    _MetricCell(
                      icon: Icons.route_outlined,
                      value: route.totalDistance,
                      label: 'Distance',
                    ),
                    _MetricCell(
                      icon: Icons.schedule_outlined,
                      value: duration,
                      label: 'Pace',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: onOpenRoute,
                  icon: const Icon(Icons.route),
                  label: const Text('Open route'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuilderPanel extends StatelessWidget {
  const _BuilderPanel({
    required this.controller,
    required this.onCreate,
  });

  final RouteController controller;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final interests = controller.interests.isEmpty
        ? ['hidden gems', 'food', 'culture']
        : controller.interests.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .86),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Build your day'),
          const SizedBox(height: 12),
          _ChoiceRow<Daypart>(
            values: Daypart.values,
            selected: controller.daypart,
            labelBuilder: (value) => value.name,
            iconBuilder: _daypartIcon,
            onChanged: controller.setDaypart,
          ),
          const SizedBox(height: 10),
          _ChoiceRow<TransportMode>(
            values: TransportMode.values,
            selected: controller.transport,
            labelBuilder: _transportLabel,
            iconBuilder: _transportIcon,
            onChanged: controller.setTransport,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final interest in interests)
                _SmallTag(icon: Icons.auto_awesome, label: interest),
              if (controller.mood != null)
                _SmallTag(icon: Icons.favorite_border, label: controller.mood!),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.bolt),
            label: const Text('Create new ROUTTE'),
          ),
        ],
      ),
    );
  }
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.iconBuilder,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelBuilder;
  final IconData Function(T value) iconBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final value in values) ...[
          Expanded(
            child: _SegmentButton(
              active: selected == value,
              icon: iconBuilder(value),
              label: labelBuilder(value),
              onTap: () => onChanged(value),
            ),
          ),
          if (value != values.last) const SizedBox(width: 7),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.active,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        decoration: BoxDecoration(
          color: active ? AppTheme.surface3 : AppTheme.surface2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? AppTheme.coral : AppTheme.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: active ? AppTheme.coral : AppTheme.muted),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? AppTheme.ink : AppTheme.muted,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopTimeline extends StatelessWidget {
  const _StopTimeline({required this.stops});

  final List<RouteStop> stops;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < stops.length; i++)
          _CompactStopRow(
            stop: stops[i],
            index: i,
            isLast: i == stops.length - 1,
          ),
      ],
    );
  }
}

class _CompactStopRow extends StatelessWidget {
  const _CompactStopRow({
    required this.stop,
    required this.index,
    required this.isLast,
  });

  final RouteStop stop;
  final int index;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: index == 0 ? AppTheme.coral : AppTheme.surface2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: index == 0 ? AppTheme.coral : AppTheme.line,
                  ),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 1,
                  height: 46,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  color: AppTheme.line,
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.line),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    AssetResolver.forStop(stop),
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${stop.time}  -  ${stop.category}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        stop.mood,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onStart,
    required this.onSave,
  });

  final VoidCallback onStart;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onSave,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Save'),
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
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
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
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.line),
            ),
            child: Icon(icon, size: 17, color: AppTheme.coral),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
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

class _IconPill extends StatelessWidget {
  const _IconPill({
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
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.surface.withValues(alpha: .78),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppTheme.sand),
              const SizedBox(width: 6),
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

class _SmallTag extends StatelessWidget {
  const _SmallTag({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.sage, size: 14),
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
        ),
      ),
    );
  }
}

class _SheetLocationRow extends StatelessWidget {
  const _SheetLocationRow({
    required this.location,
    required this.selected,
    required this.onTap,
  });

  final String location;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected ? Icons.check_circle : Icons.location_on_outlined,
        color: selected ? AppTheme.coral : AppTheme.muted,
      ),
      title: Text(location),
      onTap: onTap,
    );
  }
}

String _transportLabel(TransportMode mode) {
  return switch (mode) {
    TransportMode.walk => 'Walk',
    TransportMode.motorbike => 'Bike',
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

IconData _daypartIcon(Daypart value) {
  return switch (value) {
    Daypart.morning => Icons.wb_sunny_outlined,
    Daypart.afternoon => Icons.light_mode_outlined,
    Daypart.evening => Icons.nights_stay_outlined,
    Daypart.night => Icons.dark_mode_outlined,
  };
}
