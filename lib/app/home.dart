import 'package:flutter/material.dart';

import '../data/live.dart';
import '../data/store/store.dart';
import '../features/coach/coach_home.dart';
import '../features/onboarding/welcome_screen.dart';
import 'member_home.dart';

class Home extends LiveWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => store.value<bool>('welcome') == true && !store.asCoach
      ? const WelcomeScreen()
      : store.asCoach
      ? const CoachHome(key: ValueKey('coach'))
      : const MemberHome(key: ValueKey('member'));
}
