import 'package:material_ui/material_ui.dart';

import '../extensions/context_x.dart';
import '../tokens/space.dart';

/// A thin strip above [child] that slides in while [online] says `false`.
///
/// ```dart
/// OfflineBanner(
///   online: connectivity.watchOnline(),
///   message: l10n.offlineBanner,
///   child: page,
/// )
/// ```
class OfflineBanner extends StatelessWidget {
  const new({
    required this.online,
    required this.message,
    required this.child,
    super.key,
  });

  final Stream<bool> online;
  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      StreamBuilder<bool>(
        stream: online,
        initialData: true,
        builder: (context, snapshot) => AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: snapshot.data ?? true
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: context.colors.inverseSurface,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.xs,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cloud_off,
                            size: 16,
                            color: context.colors.onInverseSurface,
                          ),
                          Space.gapSm,
                          Expanded(
                            child: Text(
                              message,
                              style: context.text.labelMedium?.copyWith(
                                color: context.colors.onInverseSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
      Expanded(child: child),
    ],
  );
}
