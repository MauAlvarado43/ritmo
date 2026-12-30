import 'dart:async';

import 'package:flutter/material.dart';

import 'empty_state.dart';
import 'feedback.dart';
import 'link_button.dart';

/// Content that comes from the server: shows what it had before while it asks again.
class RemoteView extends StatefulWidget {
  const RemoteView({super.key, required this.load, required this.kept, required this.builder});
  final Future<dynamic> Function() load;
  final dynamic Function() kept;
  final Widget Function(BuildContext context, dynamic data, Future<void> Function() reload) builder;
  @override
  State<RemoteView> createState() => RemoteViewState();
}

class RemoteViewState extends State<RemoteView> {
  dynamic data;
  Object? error;
  @override
  void initState() {
    super.initState();
    data = widget.kept();
    reload();
  }

  Future<void> reload() async {
    try {
      final v = await widget.load();
      if (mounted) {
        setState(() {
          data = v;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  @override
  Widget build(BuildContext context) => data != null
      ? widget.builder(context, data, reload)
      : error != null
      ? Center(
          child: EmptyState(
            Icons.cloud_off,
            errorText(error!),
            action: LinkButton('Reintentar', Icons.refresh, reload),
          ),
        )
      : const Center(child: CircularProgressIndicator());
}
