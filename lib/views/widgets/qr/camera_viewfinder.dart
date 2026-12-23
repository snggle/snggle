import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/views/widgets/qr/qr_area_clipper.dart';
import 'package:snggle/views/widgets/qr/qr_area_painter.dart';

class CameraViewfinder extends StatelessWidget {
  final Widget controls;
  final Widget footer;
  final bool qrOverlayVisibleBool;

  const CameraViewfinder({
    required this.controls,
    required this.footer,
    this.qrOverlayVisibleBool = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double frameSize = (constraints.maxHeight - 260).clamp(0.0, constraints.maxWidth);
        double horizontalPadding = (constraints.maxWidth - frameSize) / 2 + 16;
        return Stack(
          children: <Widget>[
            if (qrOverlayVisibleBool) ...<Widget>[
              Positioned.fill(
                child: Column(
                  children: <Widget>[
                    Container(height: 80, color: Colors.black),
                    const Spacer(),
                    Container(height: 80, color: Colors.black),
                  ],
                ),
              ),
              Positioned.fill(
                child: ClipPath(
                  clipper: QRAreaClipper(horizontalPadding: horizontalPadding),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      color: AppColors.body1.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ],
            Positioned.fill(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 100,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: controls,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox.square(
                    dimension: frameSize,
                    child: qrOverlayVisibleBool ? const CustomPaint(painter: QRAreaPainter()) : null,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(height: 100, child: footer),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
