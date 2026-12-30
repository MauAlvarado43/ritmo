import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/stat_value.dart';
import 'route_shape.dart';
import 'run_detail.dart';
import 'run_form.dart';
import 'running.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({super.key});
  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  late final Timer tick;
  final r = Running.it;
  @override
  void initState() {
    super.initState();
    tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && r.on) setState(() {});
    });
  }

  @override
  void dispose() {
    tick.cancel();
    super.dispose();
  }

  Future<void> _end() async {
    if (r.meters < 20 || r.watch.elapsed.inSeconds < 10) {
      if (await confirm(
        context,
        title: '¿Descartar la carrera?',
        text: 'Apenas empezaba, así que no se registra.',
        action: 'Descartar carrera',
      )) {
        await r.finish(keep: false);
        if (mounted) Navigator.pop(context);
      }
      return;
    }
    final d = await r.finish();
    if (mounted) {
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RunDetailScreen(d!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: r,
    builder: (context, _) {
      final k = context.skin, km = r.meters / 1000, s = r.watch.elapsed.inSeconds;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Volver',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Correr'),
          actions: [
            if (!r.on)
              LinkButton(
                'Anotar una',
                Icons.edit_calendar_outlined,
                () => push(context, const RunForm()),
              ),
            const SizedBox(width: 10),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                km.toStringAsFixed(2),
                textAlign: TextAlign.center,
                style: numStyle(110, color: k.ink),
              ),
              Text(
                'kilómetros',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: k.muted),
              ),
              const SizedBox(height: 34),
              Row(
                children: [
                  Expanded(child: Center(child: StatValue(stopwatch(s), 'tiempo', size: 38))),
                  Expanded(
                    child: Center(
                      child: StatValue(
                        km < .05 ? 'Sin datos' : stopwatch((s / km).round()),
                        'min por km',
                        size: km < .05 ? 24 : 38,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (r.route.length > 3)
                Expanded(flex: 3, child: RouteShape(r.route))
              else
                const Spacer(),
              if (!r.on)
                AppButton('Empezar', Icons.play_arrow, () async {
                  final e = await r.start();
                  if (e != null && context.mounted) toast(context, e, bad: true);
                })
              else ...[
                AppButton(
                  r.watch.isRunning ? 'Pausar' : 'Seguir',
                  r.watch.isRunning ? Icons.pause : Icons.play_arrow,
                  r.watch.isRunning ? r.pause : r.resume,
                ),
                const SizedBox(height: 10),
                AppButton('Terminar', Icons.stop, _end, look: ButtonLook.plain),
              ],
            ],
          ),
        ),
      );
    },
  );
}
