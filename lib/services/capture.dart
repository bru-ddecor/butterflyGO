import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'collection.dart';

abstract interface class Lens {
  Future<void> open();
  Widget preview();
  Future<File> shoot();
  Future<void> close();
}

class DeviceLens implements Lens {
  CameraController? controller;
  @override
  Future<void> open() async {
    final devices = await availableCameras();
    if (devices.isEmpty) throw CameraException('Unavailable', '');
    final rear = devices.firstWhere(
      (d) => d.lensDirection == CameraLensDirection.back,
      orElse: () => devices.first,
    );
    final camera = CameraController(
      rear,
      ResolutionPreset.veryHigh,
      enableAudio: false,
    );
    controller = camera;
    await camera.initialize();
  }

  @override
  Widget preview() {
    final camera = controller!;
    final ratio = camera.value.aspectRatio;
    return Center(
      child: AspectRatio(
        aspectRatio: camera.value.deviceOrientation.name.startsWith('portrait')
            ? 1 / ratio
            : ratio,
        child: CameraPreview(camera),
      ),
    );
  }

  @override
  Future<File> shoot() async => File((await controller!.takePicture()).path);
  @override
  Future<void> close() async {
    final old = controller;
    controller = null;
    await old?.dispose();
  }
}

typedef Shot = ({File file, DateTime taken});

enum Phase { live, review, confirm }

class Capture extends ChangeNotifier {
  Capture(this.lens);
  final Lens lens;
  final shots = <Shot>[];
  int selected = 0;
  Category? category;
  Phase phase = Phase.live;
  bool ready = false, shooting = false, saving = false;
  String? error;
  bool _held = false, _disposed = false;
  int _generation = 0;
  Future<void> _queue = Future.value();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Serializa a inicialização, cada foto e a liberação do dispositivo.
  void activate(bool active) {
    if (_disposed) return;
    final token = ++_generation;
    ready = false;
    _held = false;
    error = null;
    _notify();
    _queue = _queue
        .then((_) async {
          await lens.close();
          if (!active ||
              _disposed ||
              token != _generation ||
              phase != Phase.live) {
            return;
          }
          await lens.open();
          if (token == _generation) ready = true;
        })
        .catchError((Object e) {
          if (token != _generation) return;
          error = e is CameraException && e.code.startsWith('CameraAccess')
              ? 'Permita o acesso à câmera nas configurações do aparelho.'
              : 'Não foi possível abrir a câmera.';
        })
        .whenComplete(_notify);
  }

  void release() => _held = false;

  Future<void> take({bool burst = false}) async {
    if (!ready || shooting || phase != Phase.live || _disposed) return;
    final token = _generation;
    shooting = true;
    _held = burst;
    error = null;
    _notify();
    do {
      _queue = _queue
          .then((_) async {
            if (_disposed || token != _generation) return;
            final taken = DateTime.now();
            final file = await lens.shoot();
            if (_disposed || token != _generation) {
              await _discard(file);
              return;
            }
            shots.add((file: file, taken: taken));
            selected = shots.length - 1;
            _notify();
          })
          .catchError((Object e) {
            _held = false;
            if (token == _generation) {
              error = 'Falha ao fotografar. Tente novamente.';
            }
          });
      await _queue;
      if (_held) await Future<void>.delayed(const Duration(milliseconds: 80));
    } while (_held && !_disposed && token == _generation);
    shooting = false;
    _notify();
  }

  void review(int index) {
    if (shooting || saving) return;
    selected = index;
    phase = Phase.review;
    activate(false);
  }

  void back() {
    if (saving) return;
    if (phase == Phase.confirm) {
      phase = Phase.review;
      category = null;
      error = null;
      _notify();
    } else {
      phase = Phase.live;
      activate(true);
    }
  }

  void confirm() {
    phase = Phase.confirm;
    _notify();
  }

  void choose(Category value) {
    category = value;
    _notify();
  }

  Future<bool> save(Collection collection) async {
    if (phase != Phase.confirm || category == null || saving) return false;
    saving = true;
    error = null;
    _notify();
    final shot = shots[selected];
    try {
      await collection.add(shot.file, shot.taken, category!);
      return true;
    } catch (_) {
      saving = false;
      error = 'Não foi possível salvar. Confira o espaço no aparelho.';
      _notify();
      return false;
    }
  }

  Future<void> _discard(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // O sistema também pode limpar o cache da câmera.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    release();
    unawaited(_queue.then((_) => lens.close()).catchError((Object _) {}));
    unawaited(Future.wait(shots.map((s) => _discard(s.file))));
    super.dispose();
  }
}
