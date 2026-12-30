import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import 'session.dart';
import 'session_screen.dart';

/// Begins a session, with a routine or without one, and opens it. If one is going on, that is the one it opens.
Future<void> startSession(BuildContext context, Doc? routine) async {
  // Taken before: the card that starts it changes for another as soon as there is a session.
  final navigator = Navigator.of(context);
  Future<void> open() => navigator.push(MaterialPageRoute(builder: (_) => const SessionScreen()));
  if (Session.current != null) return open();
  final id = newId(), now = DateTime.now();
  await store.put('workouts', id, {
    'routine_id': routine?['id'],
    'name': routine?['name'] ?? 'Entrenamiento libre',
    'started_at': stamp(now),
    'ended_at': null,
    'seconds': 0,
    'source': 'phone',
    'notes': '',
  });
  await store.set('active', {
    'id': id,
    'name': routine?['name'] ?? 'Entrenamiento libre',
    'routine_id': routine?['id'],
    'started': now.toIso8601String(),
    'paused': 0,
    'paused_at': null,
    'rest_until': null,
    'index': 0,
    'items': routine?['items'] ?? [],
  });
  if (navigator.mounted) await open();
}
