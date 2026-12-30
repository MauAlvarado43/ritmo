import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/option_chips.dart';
import 'catalog_groups.dart';
import 'exercise_form.dart';
import 'exercise_screen.dart';
import 'exercise_tile.dart';

/// Every exercise one can use. With `pick` it gives back the chosen one.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.pick = false, this.group, this.origin});
  final bool pick;
  final String? group, origin;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> with LiveState {
  final text = TextEditingController();
  late String? group = widget.group;
  String? gear;
  late String origin = widget.origin ?? 'all';

  /// The whole list, without having chosen anything.
  bool everything = false;

  bool get _grouped =>
      !everything && origin == 'all' && group == null && gear == null && text.text.trim().isEmpty;

  void _backToGroups() => setState(() {
    text.clear();
    group = gear = null;
    origin = 'all';
    everything = false;
  });

  @override
  Widget build(BuildContext context) {
    final k = context.skin,
        all = store.exercises,
        words = plain(text.text.trim()).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    bool from(Doc e) => switch (origin) {
      'mine' => e['owner_id'] == store.myId,
      'all' => true,
      _ => e['scope'] == origin && e['owner_id'] != store.myId,
    };
    final found = all
        .where(
          (e) =>
              from(e) &&
              (group == null || worksGroup(e, group!)) &&
              (gear == null || gearOf(e) == gear) &&
              words.every(
                (w) => plain(
                  '${e['name']} ${e['also'] ?? ''} ${muscleNames(e['muscles'])} ${e['equipment']}',
                ).contains(w),
              ),
        )
        .toList();
    // The ones called like that go before the ones that only match by another name or by their muscle.
    bool named(Doc e) => words.every(plain('${e['name']}').contains);
    final sorted = [...found.where(named), ...found.where((e) => !named(e))],
        seen = sorted.where(ExerciseMedia.has).toList(),
        unseen = sorted.where((e) => !ExerciseMedia.has(e)).toList();
    void choose(Doc e) =>
        widget.pick ? Navigator.pop(context, e) : push(context, ExerciseScreen(e));
    Widget filter(String name, String? value, List<String> options, ValueChanged<String?> set) =>
        Expanded(
          child: DropdownButtonFormField<String?>(
            key: ValueKey('$name$value'),
            initialValue: value,
            isExpanded: true,
            dropdownColor: k.bg,
            items: [
              DropdownMenuItem(child: Text(name)),
              for (final o in options)
                DropdownMenuItem(
                  value: o,
                  child: Text(o, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => set(v)),
          ),
        );
    return PopScope(
      // Coming from the groups, going back returns to them.
      canPop: _grouped || widget.group != null || widget.origin != null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _backToGroups();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.pick ? 'Elegir ejercicio' : 'Ejercicios'),
          leading: IconButton(
            tooltip: 'Volver',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.maybePop(context),
          ),
          actions: [
            LinkButton('Crear', Icons.videocam_outlined, () async {
              final e = await push<Doc>(context, const ExerciseForm());
              if (e != null && widget.pick && context.mounted) Navigator.pop(context, e);
            }),
            const SizedBox(width: 12),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('search'),
                      controller: text,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Buscar',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: text.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Borrar',
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(text.clear),
                              ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    OptionChips(
                      value: origin,
                      options: [
                        ('all', 'Todos'),
                        ('mine', 'Míos'),
                        if (!Config.local) ...[
                          ('gym', '${store.gym?['name'] ?? 'Gimnasio'}'),
                          if (store.coach != null)
                            ('coach', 'De ${'${store.coach!['coach']['name']}'.split(' ').first}'),
                          if (store.asCoach) ('personal', 'De alumnos'),
                        ],
                        const ('general', 'Generales'),
                      ],
                      onChanged: (v) => setState(() => origin = v),
                    ),
                    if (_grouped)
                      CatalogGroups(
                        found,
                        onMuscle: (v) => setState(() => group = v),
                        onGear: (v) => setState(() => gear = v),
                      )
                    else ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          filter('Músculo', group, groups, (v) => group = v),
                          const SizedBox(width: 10),
                          filter('Equipo', gear, gears, (v) => gear = v),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        plural(found.length, 'ejercicio', 'ejercicios'),
                        style: TextStyle(color: k.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_grouped)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                  child: AppButton(
                    'Ver todos',
                    Icons.list,
                    () => setState(() => everything = true),
                    look: ButtonLook.plain,
                  ),
                ),
              )
            else if (found.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  Icons.search_off,
                  origin == 'mine' && text.text.isEmpty
                      ? 'Todavía no creas ejercicios'
                      : 'Ningún ejercicio coincide',
                  action: LinkButton(
                    'Crear uno',
                    Icons.videocam_outlined,
                    () => push(context, const ExerciseForm()),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.builder(
                  gridDelegate: exerciseGridDelegate(context),
                  itemCount: seen.length,
                  itemBuilder: (_, i) => ExerciseTile(seen[i], onTap: () => choose(seen[i])),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverList.builder(
                  itemCount: unseen.length,
                  itemBuilder: (_, i) => ExerciseRow(unseen[i], onTap: () => choose(unseen[i])),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
