import 'package:fitness_local_first/platform/watch_bridge.dart';

class FakeWatchBridge extends WatchBridge {
  bool online = true, failAck = false;
  String? catalog;
  final incoming = <Map<String, dynamic>>[];
  final acknowledgements = <Map<String, Object>>[];
  @override
  Future<List<Map<String, dynamic>>> pending() async => [];
  @override
  Future<void> acknowledge(List<Map<String, dynamic>> samples) async {}
  @override
  Future<List<Map<String, dynamic>>> sessions() async {
    if (!online) throw StateError('offline');
    return incoming;
  }

  @override
  Future<void> publishCatalog(String payload, String hash) async {
    if (!online) throw StateError('offline');
    catalog = payload;
  }

  @override
  Future<void> ackSession(
    String id,
    int revision,
    String hash,
    String status,
  ) async {
    if (failAck) throw StateError('interrupted ACK');
    acknowledgements.add({
      'id': id,
      'revision': revision,
      'hash': hash,
      'status': status,
    });
  }
}
