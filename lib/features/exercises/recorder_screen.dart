import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../ui/theme/num_style.dart';
import '../../ui/widgets/link_button.dart';

/// The camera, with a countdown to get into position and thirty seconds at most. Without sound.
class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends State<RecorderScreen> with WidgetsBindingObserver {
  List<CameraDescription> cameras = [];
  CameraController? camera;
  int which = 0, count = 0, seconds = 0;
  String? problem;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  /// The permission dialog sends the app to the background and back: without this the camera would open twice.
  bool opening = false;
  Future<void> _open([int? to]) async {
    if (opening) return;
    opening = true;
    try {
      if (cameras.isEmpty) cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('none', '');
      which =
          to ??
          cameras
              .indexWhere((c) => c.lensDirection == CameraLensDirection.back)
              .clamp(0, cameras.length - 1);
      await camera?.dispose();
      camera = null;
      if (mounted) setState(() {});
      final c = CameraController(cameras[which], ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      if (!mounted) return await c.dispose();
      setState(() => camera = c);
    } on CameraException catch (e) {
      if (mounted) {
        setState(
          () => problem = e.code.contains('Denied') || e.code.contains('Restricted')
              ? 'Permite el uso de la cámara en los ajustes del celular, o elige un video que ya tengas.'
              : 'No pudimos abrir la cámara. Puedes elegir un video que ya tengas.',
        );
      }
    } finally {
      opening = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.inactive && camera != null) {
      timer?.cancel();
      camera!.dispose();
      setState(() {
        camera = null;
        count = seconds = 0;
      });
    }
    if (s == AppLifecycleState.resumed && camera == null && problem == null) _open(which);
  }

  bool get recording => camera?.value.isRecordingVideo ?? false;
  Future<void> _press() async {
    if (recording) return _stop();
    if (count > 0 || camera == null) return;
    setState(() => count = 3);
    timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      HapticFeedback.selectionClick();
      if (count > 1) return setState(() => count--);
      t.cancel();
      setState(() => count = 0);
      await camera?.startVideoRecording();
      if (!mounted) return;
      setState(() => seconds = 0);
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => seconds++);
        if (seconds >= 30) _stop();
      });
    });
  }

  Future<void> _stop() async {
    timer?.cancel();
    final f = await camera!.stopVideoRecording();
    if (mounted) Navigator.pop(context, f.path);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (problem != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  problem!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
              ),
            )
          else if (camera != null)
            Center(child: CameraPreview(camera!))
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (count > 0)
            Center(
              child: Text('$count', style: numStyle(160, color: Colors.white)),
            ),
          if (recording)
            Positioned(
              top: 16,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFC4353D),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '0:${seconds.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.black45,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LinkButton(
                        'Cancelar',
                        Icons.close,
                        () => Navigator.pop(context),
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (problem == null)
                    Semantics(
                      button: true,
                      label: recording ? 'Detener' : 'Grabar',
                      child: GestureDetector(
                        onTap: _press,
                        child: Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: recording ? 28 : 54,
                            height: recording ? 28 : 54,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD8262F),
                              borderRadius: BorderRadius.circular(recording ? 6 : 40),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: cameras.length < 2 || recording || count > 0
                          ? null
                          : LinkButton(
                              'Voltear',
                              Icons.cameraswitch_outlined,
                              () => _open((which + 1) % cameras.length),
                              color: Colors.white,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
