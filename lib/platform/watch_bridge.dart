import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

class WatchBridge {
  const WatchBridge();
  static const channel = MethodChannel('dev.localfirst.fitness/watch');
  Future<List<Map<String, dynamic>>> sessions() async {
    if (!Platform.isAndroid) return [];
    final list = await channel.invokeListMethod('readSessions') ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> publishCatalog(String payload, String hash) async {
    if (Platform.isAndroid) {
      await channel.invokeMethod('publishCatalog', {
        'payloadJson': payload,
        'sha256': hash,
      });
    }
  }

  Future<void> ackSession(
    String id,
    int revision,
    String hash,
    String status,
  ) async {
    if (Platform.isAndroid) {
      await channel.invokeMethod('ackSession', {
        'id': id,
        'revision': revision,
        'sha256': hash,
        'status': status,
      });
    }
  }

  Future<List<Map<String, dynamic>>> pending() async {
    if (!Platform.isAndroid) return [];
    final list = await channel.invokeListMethod<dynamic>('readPulse') ?? [];
    return list.map((i) => Map<String, dynamic>.from(i as Map)).toList();
  }

  Future<void> acknowledge(List<Map<String, dynamic>> samples) async {
    if (Platform.isAndroid && samples.isNotEmpty) {
      await channel.invokeMethod<void>('ackPulse', samples);
    }
  }
}
