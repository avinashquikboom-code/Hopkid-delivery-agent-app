import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/ui_kit.dart';
import '../widgets/auth_layout.dart';
import '../viewmodels/partner_auth_viewmodel.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _digits = List.generate(
    4,
    (idx) => TextEditingController(text: '${idx + 1}'),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _digits) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _digits.map((e) => e.text).join();

  Future<void> _verify() async {
    final ok = await ref
        .read(partnerAuthViewModelProvider.notifier)
        .verifyOtp(_otp);
    if (ok && mounted) {
      context.go('/dashboard');
    }
  }

  /// Selects the digit so that typing replaces it.
  void _select(int idx) {
    _digits[idx].selection = TextSelection(
      baseOffset: 0,
      extentOffset: _digits[idx].text.length,
    );
  }

  void _onDigit(int idx, String value) {
    if (value.isNotEmpty) {
      if (idx < 3) {
        _focusNodes[idx + 1].requestFocus();
        _select(idx + 1);
      } else {
        _focusNodes[idx].unfocus();
      }
    } else if (idx > 0) {
      _focusNodes[idx - 1].requestFocus();
      _select(idx - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(partnerAuthViewModelProvider);
    final vm = ref.read(partnerAuthViewModelProvider.notifier);
    final number = '${auth.countryCode} ${auth.mobile}'.trim();

    return AuthLayout(
      showBack: true,
      children: [
        AuthBanner(
          child: Row(
            children: [
              const IconBadge(
                icon: AppIcons.verified,
                background: AppColors.surfacePrimary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Code sent to', style: AppTypography.caption),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        number,
                        style: AppTypography.title.copyWith(letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Enter Verification Code', style: AppTypography.headline),
        const SizedBox(height: 4),
        Text(
          'Type the 4-digit OTP from the SMS.',
          style: AppTypography.caption.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 20),
        if (auth.errorMessage != null) ErrorBanner(auth.errorMessage!),
        Row(
          spacing: 12,
          children: [
            for (var idx = 0; idx < 4; idx++) Expanded(child: _box(idx)),
          ],
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Verify & Continue',
          icon: AppIcons.verified,
          isLoading: auth.isLoading,
          onPressed: _verify,
        ),
        const SizedBox(height: 12),
        Center(
          child: auth.resendSeconds > 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        AppIcons.timer,
                        size: 16,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Resend OTP in ${auth.resendSeconds}s',
                        style: AppTypography.label.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                )
              : TextButton.icon(
                  onPressed: () => vm.sendOtp(auth.mobile),
                  icon: const Icon(AppIcons.refresh, size: 18),
                  label: const Text('Resend OTP'),
                ),
        ),
      ],
    );
  }

  Widget _box(int idx) {
    return TextField(
      controller: _digits[idx],
      focusNode: _focusNodes[idx],
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      maxLength: 1,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      style: AppTypography.headline.copyWith(fontSize: 26),
      decoration: const InputDecoration(
        counterText: '',
        fillColor: AppColors.surfaceSecondary,
        contentPadding: EdgeInsets.symmetric(vertical: 18),
      ),
      onTap: () => _select(idx),
      onChanged: (v) => _onDigit(idx, v),
    );
  }
}
