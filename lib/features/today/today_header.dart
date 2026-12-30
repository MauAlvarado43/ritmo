import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/brand/logo.dart';
import '../../ui/theme/brand.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/avatar.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/surface_card.dart';
import '../profile/profile_screen.dart';
import '../session/session.dart';
import 'active_session_card.dart';
import 'day_mark.dart';
import 'done_today_card.dart';
import 'next_routine_card.dart';
import 'no_routine_card.dart';

/// The top of the day, over the gym's color: who one is, the week, and what to train.
class TodayHeader extends LiveWidget {
  const TodayHeader(this.now, {super.key});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        // The color ends halfway through the card.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 262 + top,
          child: BrandTop(child: ColoredBox(color: context.skin.brand)),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, top + 14, 20, 0),
          child: Column(
            children: [
              _Greeting(now),
              const SizedBox(height: 18),
              _Week(now),
              const SizedBox(height: 16),
              SurfaceCard(outlined: true, padding: EdgeInsets.zero, child: _training),
            ],
          ),
        ),
      ],
    );
  }

  Widget get _training {
    if (Session.current case final session?) return ActiveSessionCard(session);
    final routine = store.routineFor(now);
    final done = store.workouts.where((w) => iso(at(w['started_at'])) == iso(now)).firstOrNull;
    return done != null
        ? DoneTodayCard(done)
        : routine == null
        ? const NoRoutineCard()
        : NextRoutineCard(routine, now);
  }
}

class _Greeting extends LiveWidget {
  const _Greeting(this.now);
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final color = context.skin.onBrand, name = store.user['name'];
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Tu perfil',
          child: InkWell(
            onTap: () => push(context, const ProfileScreen()),
            customBorder: const CircleBorder(),
            child: Avatar(store.user, size: 46, color: color.withValues(alpha: .2), on: color),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullDate(now),
                style: TextStyle(fontSize: 14, color: color.withValues(alpha: .86)),
              ),
              Text(
                name == null ? 'Hola' : 'Hola, ${'$name'.split(' ').first}',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
        if (store.gym != null) const GymLogo(height: 30, plate: true),
      ],
    );
  }
}

class _Week extends LiveWidget {
  const _Week(this.now);
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final trained = store.trainedDays, start = monday(now);
    return Row(
      children: [
        for (final day in [for (var i = 0; i < 7; i++) addDays(start, i)])
          Expanded(child: DayMark(day, trained.contains(iso(day)))),
      ],
    );
  }
}
