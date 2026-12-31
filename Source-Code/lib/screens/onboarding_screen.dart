import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../routes/app_routes.dart';
import '../widgets/responsive_body.dart';

/// Three-step onboarding carousel introducing Volenta's core features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      icon: Icons.groups_rounded,
      title: 'Connect With Your Neighborhood',
      description:
          'Discover local mutual-aid updates, share resources, and stay close to what matters nearby.',
    ),
    _OnboardingSlide(
      icon: Icons.volunteer_activism_rounded,
      title: 'Join Local Volunteer Drives',
      description:
          'Browse cleanups, food drives, and study mentoring events and RSVP in a single tap.',
    ),
    _OnboardingSlide(
      icon: Icons.verified_rounded,
      title: 'Track Your Community Impact',
      description:
          'See your volunteer hours, joined events, and neighborhood contributions grow over time.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.pushReplacementNamed(context, AppRoutes.shell);
  }

  void _nextPage() {
    if (_currentPage == _slides.length - 1) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text('Skip'),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.10),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              slide.icon,
                              size: 56,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            slide.title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            slide.description,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List<Widget>.generate(_slides.length, (index) {
                        final active = index == _currentPage;
                        return AnimatedContainer(
                          duration: AppConstants.animDuration,
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: active ? 24 : 8,
                          decoration: BoxDecoration(
                            color: active
                                ? colorScheme.primary
                                : colorScheme.primary.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        );
                      }),
                    ),
                    FilledButton.icon(
                      onPressed: _nextPage,
                      icon: Icon(
                        isLastPage ? Icons.check_rounded : Icons.arrow_forward_rounded,
                      ),
                      label: Text(isLastPage ? 'Get Started' : 'Next'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
