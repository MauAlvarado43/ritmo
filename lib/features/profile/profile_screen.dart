import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/local.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/segmented_control.dart';
import 'about_sheet.dart';
import 'account_section.dart';
import 'edit_profile_screen.dart';
import 'gym_section.dart';
import 'leave_section.dart';
import 'no_gym_card.dart';
import 'profile_header.dart';
import 'sharing_section.dart';
import 'training_settings.dart';

/// One's profile and settings. A coach and a local build see only what applies to them.
class ProfileScreen extends LiveWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Screen(
    actions: [
      LinkButton('Editar', Icons.edit_outlined, () => push(context, const EditProfileScreen())),
    ],
    children: [
      const ProfileHeader(),
      if (store.isCoach) const _ModeSwitch(),
      if (store.gym != null) const GymSection() else if (!Config.local) const NoGymCard(),
      if (!store.asCoach && !Config.local) const SharingSection(),
      if (store.asCoach) const SectionTitle('Ajustes') else const TrainingSettings(),
      if (Config.local) const LocalSettings(),
      const _ThemeSwitch(),
      if (!Config.local) const AccountSection(),
      DetailRow('Acerca de', '', onTap: () => showAbout(context)),
      if (!Config.local) const LeaveSection(),
    ],
  );
}

/// Someone who is a coach and also trains picks which side they are on.
class _ModeSwitch extends LiveWidget {
  const _ModeSwitch();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: SegmentedControl(
      value: store.asCoach,
      options: const [(true, 'Como coach'), (false, 'Entrenar')],
      onChanged: (v) async {
        Navigator.of(context).popUntil((r) => r.isFirst);
        await store.set('mode', v ? 'coach' : 'member');
      },
    ),
  );
}

class _ThemeSwitch extends LiveWidget {
  const _ThemeSwitch();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: SegmentedControl(
      value: store.value<String>('theme') ?? 'light',
      options: const [('light', 'Claro'), ('dark', 'Oscuro'), ('system', 'Sistema')],
      onChanged: (v) => store.set('theme', v),
    ),
  );
}
