import 'package:intl/intl.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/note.dart';

/// One row in the notes list: title, first line of the body, and date.
class NoteTile extends StatelessWidget {
  const new({required this.note, required this.onTap, super.key});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMd(locale)
        .add_jm()
        .format(note.updatedAt.toLocal());
    final preview = note.body.trim().split('\n').first;

    return Card(
      child: ListTile(
        onTap: onTap,
        shape: const RoundedRectangleBorder(borderRadius: Corners.mdBorder),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.xs,
        ),
        title: Text(
          note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (preview.isNotEmpty)
              Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
            Space.gapXs,
            Text(
              date,
              style: context.text.labelSmall?.copyWith(
                color: context.colors.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
