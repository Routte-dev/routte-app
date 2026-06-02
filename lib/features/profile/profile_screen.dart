import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/asset_resolver.dart';
import '../../shared/widgets/routte_scaffold.dart';
import '../auth/application/auth_controller.dart';
import '../route_detail/route_detail_screen.dart';
import '../routes/application/route_controller.dart';
import '../routes/domain/route_models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RouteController>();
    final saved = controller.savedRoutes;
    final picks = controller.pickedStops;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        RoutteHeader(
          kicker: 'You - taste, saves, travel memory',
          action: IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 112),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileHero(controller: controller),
              const SizedBox(height: 18),
              Row(
                children: [
                  _Metric(label: 'Trips', value: '${saved.length}', icon: Icons.route),
                  const SizedBox(width: 10),
                  _Metric(label: 'Places', value: '${picks.length}', icon: Icons.favorite),
                  const SizedBox(width: 10),
                  _Metric(label: 'City', value: controller.city, icon: Icons.place),
                ],
              ),
              const SizedBox(height: 24),
              _TastePanel(controller: controller),
              const SizedBox(height: 24),
              _SegmentedTabs(
                value: _tab,
                onChanged: (value) => setState(() => _tab = value),
                savedCount: saved.length,
                pickCount: picks.length,
              ),
              const SizedBox(height: 14),
              if (_tab == 0)
                _SavedRoutes(controller: controller)
              else
                _PickedPlaces(picks: picks),
              const SizedBox(height: 24),
              _AccountPanel(),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.controller});

  final RouteController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 42,
            offset: Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/hero-home.webp', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x2207090F), Color(0xEE07090F)],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.coral,
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explorer profile',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${controller.city} based - ${controller.transport.name}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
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

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface.withValues(alpha: .76),
          border: Border.all(color: AppTheme.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.coral, size: 18),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _TastePanel extends StatelessWidget {
  const _TastePanel({required this.controller});

  final RouteController controller;

  @override
  Widget build(BuildContext context) {
    final interests = controller.interests.isEmpty
        ? ['art', 'food', 'hidden gems']
        : controller.interests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Taste Profile', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final interest in interests)
              Chip(
                avatar: const Icon(Icons.auto_awesome, size: 15),
                label: Text(interest),
              ),
            if (controller.mood != null)
              Chip(
                avatar: const Icon(Icons.favorite, size: 15),
                label: Text(controller.mood!),
              ),
            Chip(
              avatar: const Icon(Icons.directions_walk, size: 15),
              label: Text(controller.transport.name),
            ),
          ],
        ),
      ],
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
    required this.value,
    required this.onChanged,
    required this.savedCount,
    required this.pickCount,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int savedCount;
  final int pickCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Row(
        children: [
          _TabButton(
            active: value == 0,
            label: 'Saved trips',
            count: savedCount,
            onTap: () => onChanged(0),
          ),
          _TabButton(
            active: value == 1,
            label: 'Picked places',
            count: pickCount,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.active,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final bool active;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [AppTheme.coral, AppTheme.coralGlow],
                  )
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$label  $count',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : AppTheme.muted,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedRoutes extends StatelessWidget {
  const _SavedRoutes({required this.controller});

  final RouteController controller;

  @override
  Widget build(BuildContext context) {
    final routes = controller.savedRoutes;
    if (routes.isEmpty) {
      return _EmptyState(
        icon: Icons.bookmark_border,
        title: 'No saved ROUTTE yet',
        body: 'Save a route from the route screen and it will live here.',
      );
    }

    return Column(
      children: [
        for (final route in routes)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.line),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  AssetResolver.forStop(route.stops.first),
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(route.name),
              subtitle: Text('${route.city} - ${route.stops.length} stops'),
              trailing: IconButton(
                onPressed: () => controller.removeSavedRoute(route.id),
                icon: const Icon(Icons.delete_outline),
              ),
              onTap: () => Navigator.pushNamed(context, RouteDetailScreen.routeName),
            ),
          ),
      ],
    );
  }
}

class _PickedPlaces extends StatelessWidget {
  const _PickedPlaces({required this.picks});

  final List<RouteStop> picks;

  @override
  Widget build(BuildContext context) {
    if (picks.isEmpty) {
      return _EmptyState(
        icon: Icons.favorite_border,
        title: 'No picked places',
        body: 'Pick places from Explore to build a route around them.',
      );
    }

    return GridView.builder(
      itemCount: picks.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: .86,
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
                height: 104,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stop.rating.toStringAsFixed(1)} - ${stop.category}',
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

class _AccountPanel extends StatelessWidget {
  const _AccountPanel();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: AppTheme.coral),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.user?.email ?? 'Signed in',
                  style: const TextStyle(color: AppTheme.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: auth.busy ? null : auth.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
          if (auth.error != null) ...[
            const SizedBox(height: 8),
            Text(
              auth.error!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        border: Border.all(color: AppTheme.line),
        borderRadius: BorderRadius.circular(8),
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
