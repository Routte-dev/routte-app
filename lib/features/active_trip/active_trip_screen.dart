import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../core/utils/google_maps_launcher.dart';
import '../routes/application/route_controller.dart';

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
      appBar: AppBar(
        title: const Text('Active trip'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.flag_outlined),
            label: const Text('End'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress, color: AppTheme.coral),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < route.stops.length; i++)
                CircleAvatar(
                  radius: 12,
                  backgroundColor: i == _index
                      ? AppTheme.coral
                      : _visited.contains(i)
                          ? AppTheme.sage
                          : _skipped.contains(i)
                              ? AppTheme.muted
                              : AppTheme.line,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              AssetResolver.forStop(stop),
              height: 260,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Stop ${_index + 1} of ${route.stops.length} - ${stop.time}',
            style: const TextStyle(
              color: AppTheme.coral,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(stop.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(stop.description),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final item in stop.highlights) Chip(label: Text(item))],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _openMap(stop.name),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open in Google Maps'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _skip,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Skip'),
                ),
              ),
              const SizedBox(width: 12),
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

  Future<void> _openMap(String query) async {
    final route = context.read<RouteController>().currentRoute;
    final opened = await GoogleMapsLauncher.openStop(route.stops[_index], route.city);
    if (!opened) {
      final uri = Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': query,
      });
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
