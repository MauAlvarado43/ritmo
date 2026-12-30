import 'package:flutter/widgets.dart';

import '../devices/devices.dart';
import 'store/store.dart';

/// A widget that reads the store (or the devices) and is drawn again when they change.
abstract class LiveWidget extends StatelessWidget {
  const LiveWidget({super.key});
  @override
  StatelessElement createElement() => _LiveElement(this);
}

class _LiveElement extends StatelessElement {
  _LiveElement(super.widget);
  late final Listenable _data = Listenable.merge([store, devices]);

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    _data.addListener(markNeedsBuild);
  }

  @override
  void unmount() {
    _data.removeListener(markNeedsBuild);
    super.unmount();
  }
}

/// The same for a screen with state of its own.
mixin LiveState<T extends StatefulWidget> on State<T> {
  late final Listenable _data = Listenable.merge([store, devices]);
  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    _data.addListener(_changed);
  }

  @override
  void dispose() {
    _data.removeListener(_changed);
    super.dispose();
  }
}
