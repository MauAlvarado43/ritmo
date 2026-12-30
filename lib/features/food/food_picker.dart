import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/nutrition.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import 'macro_line.dart';
import 'new_food_sheet.dart';

/// Chooses a food; what one eats the most goes first.
class FoodPicker extends StatefulWidget {
  const FoodPicker({super.key});
  @override
  State<FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends State<FoodPicker> with LiveState {
  final text = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final q = plain(text.text.trim()), uses = <String, int>{};
    for (final m in store.list('meals')) {
      for (final i in m['items'] as List) {
        uses['${i['name']}'] = (uses['${i['name']}'] ?? 0) + 1;
      }
    }
    final list = store.list('foods').where((f) => plain(f['name']).contains(q)).toList()
      ..sort((a, b) {
        final c = (uses[b['name']] ?? 0).compareTo(uses[a['name']] ?? 0);
        return c != 0 ? c : plain(a['name']).compareTo(plain(b['name']));
      });
    return Screen(
      title: 'Elegir alimento',
      actions: [LinkButton('Nuevo', Icons.add, _new)],
      children: [
        TextField(
          key: const Key('food-search'),
          controller: text,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Buscar', prefixIcon: Icon(Icons.search)),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        for (final f in list.take(120))
          ListRow(
            onTap: () => Navigator.pop(context, f),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${f['name']}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            TextSpan(
                              text: '  ${f['portion']}',
                              style: TextStyle(color: context.skin.muted),
                            ),
                          ],
                        ),
                      ),
                      MacroLine(macrosOf(f)),
                    ],
                  ),
                ),
                Text('${number(f['kcal'])} kcal'),
              ],
            ),
          ),
        if (list.isEmpty)
          EmptyState(
            Icons.search_off,
            'Ningún alimento coincide',
            action: LinkButton('Crear «${text.text}»', Icons.add, _new),
          ),
      ],
    );
  }

  Future<void> _new() => showNewFood(context, text.text);
}
