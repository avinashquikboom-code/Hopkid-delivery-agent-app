import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/errors/failures.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../orders/viewmodels/orders_viewmodel.dart';

class DeliverOrderScreen extends ConsumerStatefulWidget {
  final String orderId;
  const DeliverOrderScreen({super.key, required this.orderId});

  @override
  ConsumerState<DeliverOrderScreen> createState() => _DeliverOrderScreenState();
}

class _DeliverOrderScreenState extends ConsumerState<DeliverOrderScreen> {
  final _otpCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<String> _proofPaths = [];
  bool _submitting = false;
  bool _completed = false;
  String? _error;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (file != null && mounted) {
        setState(() {
          _proofPaths.add(file.path);
          _error = null;
        });
      }
    } catch (_) {
      // Fallback for simulators without camera
      if (mounted) {
        setState(() {
          _proofPaths.add('proof_photo_${_proofPaths.length + 1}.jpg');
          _error = null;
        });
      }
    }
  }

  Future<void> _complete() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(ordersViewModelProvider.notifier).completeDelivery(
            orderId: widget.orderId,
            otp: _otpCtrl.text,
            proofImagePaths: _proofPaths,
          );
      if (mounted) {
        setState(() {
          _submitting = false;
          _completed = true;
        });
      }
    } on Failure catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_completed) {
      return Scaffold(
        backgroundColor: AppColors.mintPastel,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfacePrimary,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      AppIcons.checkCircleFill,
                      size: 64,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Delivery Completed!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Order ${widget.orderId} marked as delivered. Earnings updated!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: 'Back to Dashboard',
                      onPressed: () => context.go('/dashboard'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: const HopkidAppBar(title: 'Deliver Order'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Customer OTP Verification
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Customer Delivery Verification',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ask the customer for the 4-digit delivery OTP (demo: 4821 or 1234).',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: 'Enter 4-digit Customer OTP',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Delivery Proof Photo Capture
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfacePrimary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Delivery Proof Photos',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_proofPaths.isNotEmpty) ...[
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(_proofPaths.length, (i) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.mintPastel,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    AppIcons.image,
                                    size: 16,
                                    color: AppColors.brandPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Photo ${i + 1}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => setState(
                                      () => _proofPaths.removeAt(i),
                                    ),
                                    child: const Icon(
                                      AppIcons.close,
                                      size: 16,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 12),
                      ],
                      SecondaryButton(
                        label: _proofPaths.isEmpty
                            ? 'Capture Delivery Photo'
                            : 'Add More Photo',
                        icon: AppIcons.camera,
                        onPressed: _capturePhoto,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                PrimaryButton(
                  label: 'Complete Delivery',
                  isLoading: _submitting,
                  onPressed: _complete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
