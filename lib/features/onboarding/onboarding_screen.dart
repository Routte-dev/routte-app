import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../routes/application/route_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  var _step = 0;
  final _interests = <String>{};
  String? _mood;

  static const _interestOptions = {
    'art': Icons.palette_outlined,
    'nature': Icons.park_outlined,
    'food': Icons.restaurant_outlined,
    'history': Icons.account_balance_outlined,
    'nightlife': Icons.nightlife_outlined,
    'relaxation': Icons.local_cafe_outlined,
  };

  static const _moodOptions = {
    'energetic': Icons.local_fire_department_outlined,
    'calm': Icons.wb_sunny_outlined,
    'cultural': Icons.menu_book_outlined,
    'romantic': Icons.favorite_border,
  };

  @override
  Widget build(BuildContext context) {
    final canContinue = _step == 0 ? _interests.isNotEmpty : _mood != null;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'ROUTTE',
                    style: GoogleFonts.unbounded(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () =>
                        context.read<RouteController>().skipOnboarding(),
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              LinearProgressIndicator(
                value: (_step + 1) / 2,
                backgroundColor: AppTheme.line,
                color: AppTheme.coral,
                borderRadius: BorderRadius.circular(99),
              ),
              const SizedBox(height: 28),
              Text(
                _step == 0
                    ? 'What pulls you into a city?'
                    : 'What kind of day should ROUTTE shape?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _step == 0
                    ? 'Pick at least one interest so the route has a point of view.'
                    : 'Choose one travel mood. You can change this later.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.18,
                  children: [
                    for (final option in (_step == 0
                            ? _interestOptions
                            : _moodOptions)
                        .entries)
                      _ChoiceTile(
                        label: option.key,
                        icon: option.value,
                        selected: _step == 0
                            ? _interests.contains(option.key)
                            : _mood == option.key,
                        onTap: () {
                          setState(() {
                            if (_step == 0) {
                              _interests.contains(option.key)
                                  ? _interests.remove(option.key)
                                  : _interests.add(option.key);
                            } else {
                              _mood = option.key;
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: canContinue
                    ? () {
                        if (_step == 0) {
                          setState(() => _step = 1);
                          return;
                        }
                        context.read<RouteController>().completeOnboarding(
                              interests: _interests.toList(),
                              mood: _mood,
                            );
                      }
                    : null,
                icon: const Icon(Icons.arrow_forward),
                label: Text(_step == 0 ? 'Continue' : 'Enter ROUTTE'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? AppTheme.coralSoft : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? AppTheme.coral : AppTheme.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: selected ? AppTheme.coral : AppTheme.muted),
              const Spacer(),
              Text(
                label[0].toUpperCase() + label.substring(1),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: selected ? AppTheme.coral : AppTheme.ink,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
