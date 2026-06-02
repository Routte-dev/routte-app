import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';

class RoutteScaffold extends StatelessWidget {
  const RoutteScaffold({
    required this.child,
    required this.currentIndex,
    required this.onTabChanged,
    super.key,
  });

  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF101318),
              AppTheme.canvas,
              Color(0xFF080A0D),
            ],
            stops: [0, .36, 1],
          ),
        ),
        child: SafeArea(child: child),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTheme.surface.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.line.withValues(alpha: .72)),
            boxShadow: const [
              BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  _NavButton(
                    active: currentIndex == 0,
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: 'Home',
                    onTap: () => onTabChanged(0),
                  ),
                  _NavButton(
                    active: currentIndex == 1,
                    icon: Icons.explore_outlined,
                    activeIcon: Icons.explore,
                    label: 'Explore',
                    onTap: () => onTabChanged(1),
                  ),
                  _NavButton(
                    active: currentIndex == 2,
                    icon: Icons.route_outlined,
                    activeIcon: Icons.route,
                    label: 'Trips',
                    onTap: () => onTabChanged(2),
                  ),
                  _NavButton(
                    active: currentIndex == 3,
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'You',
                    onTap: () => onTabChanged(3),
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

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.active,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [AppTheme.coral, AppTheme.rose],
                )
              : null,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x44FF6B35),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  active ? activeIcon : icon,
                  color: active ? Colors.white : AppTheme.muted,
                  size: 21,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? Colors.white : AppTheme.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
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

class RoutteHeader extends StatelessWidget {
  const RoutteHeader({
    this.kicker,
    this.action,
    super.key,
  });

  final String? kicker;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ROUTTE',
                  style: GoogleFonts.unbounded(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: AppTheme.ink,
                  ),
                ),
                if (kicker != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    kicker!,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (action != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.surface2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.line),
              ),
              child: action!,
            ),
        ],
      ),
    );
  }
}
