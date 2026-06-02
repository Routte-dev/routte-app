import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets/route_stop_card.dart';
import '../../shared/widgets/routte_scaffold.dart';
import '../route_detail/route_detail_screen.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  ExploreCategory _category = ExploreCategory.places;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final pois = controller
        .exploreForCity()
        .where((poi) => poi.exploreCategory == _category)
        .where((poi) => poi.name.toLowerCase().contains(_query.toLowerCase()))
        .toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Column(
      children: [
        RoutteHeader(kicker: 'Explore - ${controller.city}'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            children: [
              SearchBar(
                hintText: 'Search places, food, activities',
                leading: const Icon(Icons.search),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 12),
              SegmentedButton<ExploreCategory>(
                segments: const [
                  ButtonSegment(
                    value: ExploreCategory.places,
                    label: Text('Places'),
                    icon: Icon(Icons.account_balance_outlined),
                  ),
                  ButtonSegment(
                    value: ExploreCategory.food,
                    label: Text('Food'),
                    icon: Icon(Icons.restaurant_outlined),
                  ),
                  ButtonSegment(
                    value: ExploreCategory.activities,
                    label: Text('Activities'),
                    icon: Icon(Icons.terrain_outlined),
                  ),
                ],
                selected: {_category},
                onSelectionChanged: (value) =>
                    setState(() => _category = value.first),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
            itemCount: pois.length,
            itemBuilder: (context, index) {
              final poi = pois[index];
              final picked = controller.isPicked(poi.id);
              return RouteStopCard(
                stop: poi,
                compact: true,
                trailing: IconButton(
                  tooltip: picked ? 'Remove from route' : 'Add to route',
                  onPressed: () => controller.togglePickedStop(poi),
                  icon: Icon(
                    picked ? Icons.check_circle : Icons.add_circle_outline,
                  ),
                ),
                onTap: () => _showPoi(context, poi),
              );
            },
          ),
        ),
        if (controller.pickedStops.isNotEmpty)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: FilledButton.icon(
                onPressed: () {
                  controller.createRoute();
                  Navigator.of(context).pushNamed(RouteDetailScreen.routeName);
                },
                icon: const Icon(Icons.route),
                label: Text('Build with ${controller.pickedStops.length} picks'),
              ),
            ),
          ),
      ],
    );
  }

  void _showPoi(BuildContext context, RouteStop poi) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(poi.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(poi.description),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final highlight in poi.highlights)
                      Chip(label: Text(highlight)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
