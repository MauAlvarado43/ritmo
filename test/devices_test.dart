import 'dart:convert';

import 'package:fitness_local_first/core/config.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/devices/devices.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  prepare();
  void mock(String channel, Future<Object?> Function(MethodCall) f) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(channel),
        f,
      );

  test('takes in a session from the watch and only then lets it go', () async {
    store = await openStore();
    // As magnesia-watch writes it (Model.kt, Active.log).
    final log = jsonEncode({
      'v': 1,
      'changes': [
        {
          'kind': 'workouts',
          'id': 'w',
          'data': {
            'routine_id': null,
            'name': 'Torso A',
            'started_at': '2026-12-24T18:00:00Z',
            'ended_at': '2026-12-24T18:40:00Z',
            'seconds': 2400,
            'source': 'watch',
            'notes': '',
            'avg_hr': 121,
            'max_hr': 160,
            'hr': [
              [0, 90],
              [5, 121],
            ],
          },
        },
        {
          'kind': 'sets',
          'id': 's',
          'data': {
            'workout_id': 'w',
            'exercise_id': 'x',
            'exercise_name': 'Press',
            'muscles': ['chest'],
            'position': 0,
            'reps': 10,
            'weight_lb': 90,
            'seconds': null,
            'done_at': '2026-12-24T18:05:00Z',
          },
        },
      ],
    });
    var there = true;
    final done = <Object?>[];
    mock('magnesia/watch', (c) async {
      if (c.method == 'collect') {
        return there
            ? [
                {'uri': 'wear://n/magnesia/log/w', 'data': log},
              ]
            : [];
      }
      if (c.method == 'done') {
        expect(store.get('sets', 's'), isNotNull);
        done.add(c.arguments);
        there = false;
      }
      return null;
    });
    await devices.refresh();
    await devices.refresh();
    expect(done, ['wear://n/magnesia/log/w']);
    expect(store.workouts.single['avg_hr'], 121);
    expect(store.setsOf('w').single['weight_lb'], 90);
    expect(await store.waiting, Config.local ? 0 : 2);
  });

  test('sends the watch the next weights, not only the plan', () async {
    store = await openStore();
    await store.saveRoutine({
      'id': 'r',
      'name': 'Torso',
      'days': [0, 1, 2, 3, 4, 5, 6],
      'items': [
        {
          'exercise_id': 'x',
          'name': 'Press',
          'muscles': ['chest'],
          'sets': 4,
          'reps': 8,
          'reps_max': 10,
          'weight_lb': 80,
          'seconds': null,
          'rest': 90,
        },
      ],
    });
    var item = (devices.watchState()['routines'] as List).single['items'][0];
    expect([item['reps'], item['lb']], [10, 80]);
    await store.put('workouts', 'w', {
      'name': 'Torso',
      'started_at': '2026-12-20T18:00:00Z',
      'ended_at': '2026-12-20T19:00:00Z',
      'seconds': 1,
    });
    await store.put('sets', 's', {
      'workout_id': 'w',
      'exercise_id': 'x',
      'exercise_name': 'Press',
      'position': 0,
      'reps': 9,
      'weight_lb': 85,
      'done_at': '2026-12-20T18:05:00Z',
    });
    item = (devices.watchState()['routines'] as List).single['items'][0];
    expect([item['reps'], item['lb'], devices.watchState()['today']], [9, 85, 'r']);
  });

  test(
    'reading Health Connect twice does not repeat anything, and what was written by hand stays',
    () async {
      store = await openStore();
      await store.put('measurements', 'm', {
        'day': '2026-12-23',
        'weight_kg': 77,
        'source': 'manual',
      });
      mock(
        'magnesia/health',
        (c) async => c.method == 'status'
            ? {
                'available': true,
                'granted': ['sleep', 'steps', 'weight'],
              }
            : {
                'sleep': [
                  {
                    'id': 'n1',
                    'start': 1798096000000,
                    'end': 1798123000000,
                    'stages': [
                      ['light', 200],
                      ['deep', 90],
                      ['rem', 100],
                      ['awake', 10],
                    ],
                  },
                ],
                'steps': [
                  {'day': '2026-12-23', 'steps': 8000},
                ],
                'weight': [
                  {'day': '2026-12-23', 'kg': 76.44},
                  {'day': '2026-12-22', 'kg': 76.44},
                ],
              },
      );
      await devices.refresh();
      await devices.readHealth();
      expect(store.nights, hasLength(1));
      expect(store.stepsOn(DateTime(2026, 12, 23)), 8000);
      expect(store.series('weight_kg').map((p) => p.$2), [76.4, 77]);
      expect(await store.waiting, Config.local ? 0 : 4);
    },
  );
}
