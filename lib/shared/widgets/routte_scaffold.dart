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
              Color(0xFF0B0E16),
              AppTheme.canvas,
              Color(0xFF05070C),
            ],
            stops: [0, .42, 1],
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
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.line.withValues(alpha: .72)),
            boxShadow: const [
              BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 34,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Row(
                children: [
                  _NavButton(
                    active: currentIndex == 0,
                    icon: Icons.auto_awesome_outlined,
                    activeIcon: Icons.auto_awesome,
                    label: 'Routte',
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
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'You',
                    onTap: () => onTabChanged(2),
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
                  colors: [AppTheme.coral, AppTheme.coralGlow],
                )
              : null,
          borderRadius: BorderRadius.circular(15),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x66F97316),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  active ? activeIcon : icon,
                  color: active ? Colors.white : AppTheme.muted,
                  size: 22,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? Colors.white : AppTheme.muted,
                    fontSize: 11,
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
          if (action != null) action!,
        ],
      ),
    );
  }
}
