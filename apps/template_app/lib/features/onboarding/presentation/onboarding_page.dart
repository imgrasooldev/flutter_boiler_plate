import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// A few swipeable welcome pages. Edit `_slides` to change the story.
class OnboardingPage extends StatefulWidget {
  const new({required this.onDone, super.key});

  /// Called by "Get started" and "Skip". The router guard then moves on.
  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

typedef _Slide = ({IconData icon, String title, String body});

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Slide> _slides(AppLocalizations l10n) => [
    (
      icon: Icons.bolt,
      title: l10n.onboarding1Title,
      body: l10n.onboarding1Body,
    ),
    (
      icon: Icons.cloud_off,
      title: l10n.onboarding2Title,
      body: l10n.onboarding2Body,
    ),
    (
      icon: Icons.lock,
      title: l10n.onboarding3Title,
      body: l10n.onboarding3Body,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = _slides(l10n);
    final isLast = _index == slides.length - 1;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!isLast)
            TextButton(
              onPressed: widget.onDone,
              child: Text(l10n.onboardingSkip),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  for (final slide in slides)
                    MessageView(
                      icon: slide.icon,
                      title: slide.title,
                      message: slide.body,
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(Space.xs),
                    width: i == _index ? Space.lg : Space.sm,
                    height: Space.sm,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(Space.xs),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: Space.screen,
              child: AppButton(
                label: isLast ? l10n.onboardingStart : l10n.onboardingNext,
                expand: true,
                onPressed: isLast
                    ? widget.onDone
                    : () => _pages.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
