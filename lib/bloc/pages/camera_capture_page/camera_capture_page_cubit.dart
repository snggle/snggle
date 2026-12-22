import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_state.dart';

class CameraCapturePageCubit extends Cubit<CameraCapturePageState> {
  CameraController? _cameraController;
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

  Future<Uint8List?> generateEntropy() async {
    CameraController? cameraController = state.cameraController;
    bool cameraUnavailableBool = isClosed || cameraController == null;
    if (cameraUnavailableBool) {
      return null;
    }

    emit(const CameraCapturePageState.loading());
    Future<Uint8List?> captureFuture = _captureEntropy(cameraController);
    _cameraOperation = captureFuture;
    return captureFuture;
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
      List<CameraDescription> cameras = await availableCameras();
      if (isClosed) {
        return;
      }

      bool cameraMissingBool = cameras.isEmpty;
      if (cameraMissingBool) {
        emit(const CameraCapturePageState.failed('No camera available.'));
        return;
      }

      CameraController cameraController = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
      _cameraController = cameraController;
      await cameraController.initialize();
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
}
