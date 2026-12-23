import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_cubit.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_state.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/views/widgets/custom/custom_app_bar.dart';
import 'package:snggle/views/widgets/qr/camera_viewfinder.dart';
import 'package:snggle/views/widgets/qr/qr_camera_tooltip.dart';

@RoutePage()
class CameraCapturePage extends StatelessWidget {
  const CameraCapturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CameraCapturePageCubit>(
      create: (BuildContext context) => CameraCapturePageCubit(),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<CameraCapturePageCubit, CameraCapturePageState>(
          builder: (BuildContext context, CameraCapturePageState state) {
            CameraCapturePageCubit cameraCapturePageCubit = context.read<CameraCapturePageCubit>();
            CameraController? cameraController = state.cameraController;
            String? errorMessage = state.errorMessage;
            bool readyBool = cameraController != null;
            bool failedBool = errorMessage != null;
            bool portraitBool = MediaQuery.orientationOf(context) == Orientation.portrait;

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (readyBool) ...<Widget>[
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: portraitBool ? 1 : cameraController.value.aspectRatio,
                      height: portraitBool ? cameraController.value.aspectRatio : 1,
                      child: CameraPreview(cameraController),
                    ),
                  ),
                  CameraViewfinder(
                    qrOverlayVisibleBool: false,
                    controls: ValueListenableBuilder<CameraValue>(
                      valueListenable: cameraController,
                      builder: (BuildContext context, CameraValue cameraValue, Widget? child) {
                        return QRCameraTooltip(
                          flipCameraCallback: cameraCapturePageCubit.flipCamera,
                          toggleFlashCallback: cameraCapturePageCubit.toggleFlash,
                          flashEnabledBool: cameraValue.flashMode == FlashMode.torch,
                        );
                      },
                    ),
                    footer: Center(
                      child: IconButton(
                        tooltip: 'Capture',
                        iconSize: 64,
                        color: AppColors.body2,
                        icon: const Icon(Icons.radio_button_checked),
                        onPressed: () => _captureImage(context),
                      ),
                    ),
                  ),
                ] else if (failedBool)
                  Center(
                    child: Text(
                      errorMessage,
                      style: TextStyle(color: AppColors.body2),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  const Center(child: CircularProgressIndicator()),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: CustomAppBar(title: 'Capture Image', popButtonVisible: true, foregroundColor: AppColors.body2),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _captureImage(BuildContext context) async {
    Uint8List? imageEntropy = await context.read<CameraCapturePageCubit>().generateEntropy();
    bool captureCompletedBool = context.mounted && imageEntropy != null && ModalRoute.of(context)?.isCurrent == true;
    if (captureCompletedBool) {
      AutoRouter.of(context).pop<Uint8List>(imageEntropy);
    }
  }
}
