import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_state.dart';

class CameraCapturePageCubit extends Cubit<CameraCapturePageState> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = <CameraDescription>[];
  bool _busyBool = false;
  late Future<void> _cameraOperation;

  CameraCapturePageCubit() : super(const CameraCapturePageState.loading()) {
    _cameraOperation = _initializeCamera();
  }

  @override
  Future<void> close() async {
    await super.close();
    // The plugin updates its controller as initialization and capture complete.
    await _cameraOperation;
    await _cameraController?.dispose();
  }

  Future<void> flipCamera() async {
    CameraController? cameraController = state.cameraController;
    bool unavailableBool = isClosed || _busyBool || cameraController == null || _cameras.length < 2;
    if (unavailableBool) {
      return;
    }

    int currentIndex = _cameras.indexOf(cameraController.description);
    CameraDescription nextCamera = _cameras[(currentIndex + 1) % _cameras.length];
    emit(const CameraCapturePageState.loading());
    _cameraOperation = _switchCamera(cameraController, nextCamera);
    await _cameraOperation;
  }

  Future<Uint8List?> generateEntropy() async {
    CameraController? cameraController = state.cameraController;
    bool cameraUnavailableBool = isClosed || _busyBool || cameraController == null;
    if (cameraUnavailableBool) {
      return null;
    }

    emit(const CameraCapturePageState.loading());
    Future<Uint8List?> captureFuture = _captureEntropy(cameraController);
    _cameraOperation = captureFuture;
    return captureFuture;
  }

  Future<void> toggleFlash() async {
    CameraController? cameraController = state.cameraController;
    bool unavailableBool = isClosed || _busyBool || cameraController == null;
    if (unavailableBool) {
      return;
    }

    _busyBool = true;
    FlashMode mode = cameraController.value.flashMode == FlashMode.torch ? FlashMode.off : FlashMode.torch;
    _cameraOperation = _setFlash(cameraController, mode);
    await _cameraOperation;
    _busyBool = false;
  }

  Future<Uint8List?> _captureEntropy(CameraController cameraController) async {
    try {
      XFile image = await cameraController.takePicture();
      Uint8List imageBytes;
      try {
        imageBytes = await image.readAsBytes();
      } finally {
        await File(image.path).delete();
      }
      return await compute(_generateEntropy, imageBytes);
    } catch (_) {
      _reportFailure('Unable to use this photo. Go back and try again.');
      return null;
    }
  }

  static Uint8List _generateEntropy(Uint8List imageBytes) {
    return EntropyGenerator(imageBytes).entropy;
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (isClosed) {
        return;
      }

      bool cameraMissingBool = _cameras.isEmpty;
      if (cameraMissingBool) {
        emit(const CameraCapturePageState.failed('No camera available.'));
        return;
      }

      CameraController cameraController = CameraController(_cameras.first, ResolutionPreset.high, enableAudio: false);
      _cameraController = cameraController;
      await cameraController.initialize();
      await _setFlash(cameraController, FlashMode.off);
      bool cameraActiveBool = isClosed == false;
      if (cameraActiveBool) {
        emit(CameraCapturePageState.ready(cameraController));
      }
    } catch (_) {
      _reportFailure('Unable to open the camera. Check camera access in Settings.');
    }
  }

  void _reportFailure(String message) {
    bool cameraActiveBool = isClosed == false;
    if (cameraActiveBool) {
      emit(CameraCapturePageState.failed(message));
    }
  }

  Future<void> _setFlash(CameraController cameraController, FlashMode flashMode) async {
    try {
      await cameraController.setFlashMode(flashMode);
    } on CameraException catch (exception) {
      debugPrint(exception.description);
    }
  }

  Future<void> _switchCamera(CameraController cameraController, CameraDescription cameraDescription) async {
    try {
      await cameraController.setDescription(cameraDescription);
      await _setFlash(cameraController, FlashMode.off);
      bool activeBool = isClosed == false;
      if (activeBool) {
        emit(CameraCapturePageState.ready(cameraController));
      }
    } on CameraException {
      _reportFailure('Unable to switch cameras. Go back and try again.');
    }
  }
}
