import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';

/// Mock Face Camera View Widget
class FaceCameraView extends StatelessWidget {
  final String status; // 'idle', 'scanning', 'recognized', 'failed'
  final VoidCallback? onScanComplete;

  const FaceCameraView({
    Key? key,
    this.status = 'idle',
    this.onScanComplete,
  }) : super(key: key);

  Widget _getStatusWidget() {
    switch (status) {
      case 'scanning':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Scanning face...',
              style: AppTextStyles.body.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        );
      case 'recognized':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.withOpacity(0.2),
                border: Border.all(
                  color: Colors.green,
                  width: 3,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Face Recognized!',
              style: AppTextStyles.body.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        );
      case 'failed':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withOpacity(0.2),
                border: Border.all(
                  color: AppColors.error,
                  width: 3,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.close,
                  size: 60,
                  color: AppColors.error,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Face Recognition Failed',
              style: AppTextStyles.body.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        );
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white70,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 60,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Align your face in the frame',
              style: AppTextStyles.body.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 400,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accentBlue,
          width: 2,
        ),
      ),
      child: _getStatusWidget(),
    );
  }
}

/// Oval Face Frame (alternative design)
class OvalFaceFrame extends StatelessWidget {
  final String status;

  const OvalFaceFrame({
    Key? key,
    this.status = 'idle',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      height: 300,
      decoration: BoxDecoration(
        color: Colors.black87,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: status == 'recognized'
              ? Colors.green
              : status == 'failed'
                  ? AppColors.error
                  : AppColors.accentBlue,
          width: 3,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Oval frame indicator
          Container(
            width: 180,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white30,
                width: 2,
                strokeAlign: BorderSide.strokeAlignCenter,
              ),
            ),
          ),

          // Status indicator
          if (status == 'scanning')
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.accentBlue),
              ),
            )
          else if (status == 'recognized')
            const Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green,
            )
          else if (status == 'failed')
            const Icon(
              Icons.cancel,
              size: 80,
              color: AppColors.error,
            ),

          // Corner brackets
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                  left: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                  right: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                  left: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                  right: BorderSide(
                    color: AppColors.accentBlue,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
