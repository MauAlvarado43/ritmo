import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/rows.dart';

/// An exercise in the editor. It moves by holding it, or by its handle.
class RoutineItemRow extends LiveWidget {
  const RoutineItemRow(this.item, {super.key, required this.index, required this.onTap});
  final Doc item;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return ReorderableDelayedDragStartListener(
      index: index,
      child: Material(
        color: skin.bg,
        child: ListRow(
          onTap: onTap,
          child: Row(
            children: [
              SizedBox(
                width: 76,
                child: ExerciseMedia(
                  store.exercise('${item['exercise_id']}') ?? item,
                  radius: 5,
                  ratio: 4 / 3,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item['name']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(goalText(item), style: TextStyle(color: skin.muted)),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, size: 20, color: skin.muted),
              const SizedBox(width: 8),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  child: Icon(Icons.drag_handle, color: skin.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
