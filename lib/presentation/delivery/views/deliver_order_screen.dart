import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/layout.dart';
import '../../../core/theme/app_typography.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/errors/failures.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/hopkid_app_bar.dart';
import '../../../core/widgets/ui_kit.dart';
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
      await ref
          .read(ordersViewModelProvider.notifier)
          .completeDelivery(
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
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e is Failure
              ? e.message
              : 'Could not complete delivery. Please try again.';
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
      appBar: const HopkidAppBar(title: 'Deliver Order'),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: 'Complete Delivery',
          isLoading: _submitting,
          onPressed: _complete,
        ),
      ),
      body: PageBody(
        children: [
          if (_error != null) ErrorBanner(_error!),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('1. Customer Verification'),
                const Text(
                  'Ask the customer for the 4-digit delivery OTP (demo: 4821 or 1234).',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  maxLength: 4,
                  style: AppTypography.headline.copyWith(letterSpacing: 12),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Enter 4-digit OTP',
                    hintStyle: AppTypography.caption.copyWith(
                      fontSize: 14,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('2. Delivery Proof Photos'),
                if (_proofPaths.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Add at least one photo of the delivered package.',
                      style: AppTypography.caption,
                    ),
                  )
                else ...[
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (i, path) in _proofPaths.indexed)
                        _thumbnail(i, path),
                    ],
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
        ],
      ),
    );
  }

  Widget _thumbnail(int index, String path) {
    const fallback = ColoredBox(
      color: AppColors.mintPastel,
      child: Icon(AppIcons.image, color: AppColors.brandPrimary),
    );
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 92,
            child: kIsWeb
                ? fallback
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton.filled(
            tooltip: 'Remove photo ${index + 1}',
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfacePrimary,
            ),
            icon: const Icon(AppIcons.close, size: 16, color: AppColors.error),
            onPressed: () => setState(() => _proofPaths.removeAt(index)),
          ),
        ),
      ],
    );
  }
}
