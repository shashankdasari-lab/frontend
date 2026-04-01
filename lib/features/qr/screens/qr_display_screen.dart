import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/layouts/main_scaffold.dart';
import '../../../shared/widgets/custom_appbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../controllers/qr_controller.dart';

/// QR Display Screen - Shows user's QR code for scanning
class QRDisplayScreen extends StatefulWidget {
  const QRDisplayScreen({Key? key}) : super(key: key);

  @override
  State<QRDisplayScreen> createState() => _QRDisplayScreenState();
}

class _QRDisplayScreenState extends State<QRDisplayScreen> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: 'My QR Code',
      appBar: CustomAppBar.standard(
        title: 'My QR Code',
        context: context,
        subtitle: 'Share with others to add you to groups',
      ),
      body: Consumer<QRController>(
        builder: (context, qrController, _) {
          final qrData = qrController.currentQRData;

          if (qrData == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Status badge
                if (!qrData.isExpired)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      '✓ Valid - ${qrController.getFormattedExpiryTime()}',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.green,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      '✗ Expired - Generate new',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // QR Code display area
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Column(
                    children: [
                      // Mock QR code (gradient placeholder)
                      Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.qr_code,
                                size: 100,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'QR Code',
                                style: AppTextStyles.body.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                qrData.id,
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // QR code data (for testing)
                      Text(
                        'ID: ${qrData.id}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // User info card
                _buildInfoCard(qrData),

                const SizedBox(height: 20),

                // Action buttons
                CustomButton.gradient(
                  label: 'Refresh QR Code',
                  onPressed: () {
                    qrController.refreshQRCode();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('QR code refreshed'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                CustomButton.outline(
                  label: 'Share QR Code',
                  onPressed: () async {
                    await qrController.shareQRCode();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('QR code shared'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Toggle details button
                InkWell(
                  onTap: () {
                    setState(() {
                      _showDetails = !_showDetails;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _showDetails ? 'Hide Details' : 'Show Details',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.accentBlue,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          _showDetails
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: AppColors.accentBlue,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),

                // Detailed info if expanded
                if (_showDetails) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow('QR ID', qrData.id),
                        const SizedBox(height: 8),
                        _buildDetailRow('User ID', qrData.userId),
                        const SizedBox(height: 8),
                        _buildDetailRow('Created', qrData.createdAt.toString()),
                        const SizedBox(height: 8),
                        _buildDetailRow('Expires', qrData.expiresAt.toString()),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(QRData qrData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Information',
            style: AppTextStyles.titleSmall,
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Name', qrData.userName),
          const SizedBox(height: 8),
          _buildDetailRow('Email', qrData.userEmail),
          const SizedBox(height: 8),
          _buildDetailRow('Role', qrData.userRole),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.secondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
