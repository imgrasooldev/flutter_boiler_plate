import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// "Rate this app" — always opens the store page (the automatic dialog is
/// rationed by the stores, so a button must not rely on it).
class RateAppSection extends StatelessWidget {
  const new({required this.review, super.key});

  final AppReview review;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.star_outline),
      title: Text(context.l10n.reviewRateApp),
      subtitle: Text(context.l10n.reviewRateAppHint),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: review.openStoreListing,
    ),
  );
}
