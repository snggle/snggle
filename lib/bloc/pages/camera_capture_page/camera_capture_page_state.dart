import 'package:camera/camera.dart';

class CameraCapturePageState {
  final CameraController? cameraController;
  final String? errorMessage;

  const CameraCapturePageState.loading() : cameraController = null, errorMessage = null;

  const CameraCapturePageState.ready(CameraController this.cameraController) : errorMessage = null;

  const CameraCapturePageState.failed(String this.errorMessage) : cameraController = null;
}
