import 'dart:typed_data';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_cubit.dart';
import 'package:snggle/bloc/pages/camera_capture_page/camera_capture_page_state.dart';
import 'package:snggle/views/widgets/button/gradient_outlined_button.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';

@RoutePage()
class CameraCapturePage extends StatelessWidget {
  const CameraCapturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CameraCapturePageCubit>(
      create: (BuildContext context) => CameraCapturePageCubit(),
      child: CustomScaffold(
        title: 'Capture Image',
        body: BlocBuilder<CameraCapturePageCubit, CameraCapturePageState>(
          builder: (BuildContext context, CameraCapturePageState state) {
            String? errorMessage = state.errorMessage;
            bool failedBool = errorMessage != null;
            if (failedBool) {
              return Center(child: Text(errorMessage, textAlign: TextAlign.center));
            }

            CameraController? cameraController = state.cameraController;
            bool loadingBool = cameraController == null;
            if (loadingBool) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: <Widget>[
                Expanded(child: Center(child: CameraPreview(cameraController))),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: GradientOutlinedButton.small(
                    label: 'Capture',
                    onPressed: () => _captureImage(context),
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
