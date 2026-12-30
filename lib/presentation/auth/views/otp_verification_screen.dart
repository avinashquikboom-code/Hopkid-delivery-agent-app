import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/ui_kit.dart';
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
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes.first.requestFocus();
    });
  }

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
    if (_otp.length < 4) return;
    final ok = await ref
        .read(partnerAuthViewModelProvider.notifier)
        .verifyOtp(_otp);
    if (ok && mounted) {
      context.go('/dashboard');
    }
  }

  void _onDigit(int idx, String value) {
    if (value.isNotEmpty) {
      if (idx < 3) {
        _focusNodes[idx + 1].requestFocus();
      } else {
        _focusNodes[idx].unfocus();
        if (_otp.length == 4 && !ref.read(partnerAuthViewModelProvider).isLoading) {
          _verify();
        }
      }
    } else if (idx > 0) {
      _focusNodes[idx - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(partnerAuthViewModelProvider);
    final vm = ref.read(partnerAuthViewModelProvider.notifier);
    final number = '${auth.countryCode} ${auth.mobile}'.trim();

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          AppIcons.back,
                          size: 20,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildHeaderCard(number),
                  const SizedBox(height: 18),
                  _buildOtpCard(auth, vm),
                  const SizedBox(height: 16),
                  Text(
                    'Never share your OTP with anyone.\nHopkid staff will never ask for your code.',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11.5,
                      height: 1.45,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(String number) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3C9F89), Color(0xFF057A70)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF057A70).withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: const Icon(
              AppIcons.verified,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Code sent to',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    number.isNotEmpty ? number : '+91',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              'Change',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpCard(PartnerAuthState auth, PartnerAuthViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Enter Verification Code', style: AppTypography.headline),
          const SizedBox(height: 6),
          Text(
            'Type the 4-digit OTP sent to your registered mobile number.',
            style: AppTypography.caption.copyWith(fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 20),
          if (auth.devOtp != null && auth.devOtp!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFE2D8)),
              ),
              child: Row(
                children: [
                  const Icon(
                    AppIcons.verified,
                    size: 18,
                    color: Color(0xFF057A70),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF057A70),
                        ),
                        children: [
                          const TextSpan(
                            text: 'Your OTP: ',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text: auth.devOtp!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final code = auth.devOtp!;
                      for (var i = 0; i < 4 && i < code.length; i++) {
                        _digits[i].text = code[i];
                      }
                      _focusNodes.last.unfocus();
                      setState(() {});
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0xFF3C9F89),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Fill',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (auth.errorMessage != null) ...[
            ErrorBanner(auth.errorMessage!),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              for (var idx = 0; idx < 4; idx++) ...[
                Expanded(child: _digitBox(idx)),
                if (idx < 3) const SizedBox(width: 12),
              ],
            ],
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Verify & Continue',
            icon: AppIcons.verified,
            isLoading: auth.isLoading,
            onPressed: _verify,
          ),
          const SizedBox(height: 14),
          Center(
            child: auth.resendSeconds > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          AppIcons.timer,
                          size: 15,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Resend OTP in ${auth.resendSeconds}s',
                          style: AppTypography.label.copyWith(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  )
                : TextButton.icon(
                    onPressed: () {
                      for (final c in _digits) {
                        c.clear();
                      }
                      _focusNodes.first.requestFocus();
                      vm.sendOtp(auth.mobile);
                    },
                    icon: const Icon(
                      AppIcons.refresh,
                      size: 17,
                      color: Color(0xFF057A70),
                    ),
                    label: const Text(
                      'Resend OTP',
                      style: TextStyle(
                        color: Color(0xFF057A70),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _digitBox(int idx) {
    return TextField(
      controller: _digits[idx],
      focusNode: _focusNodes[idx],
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      maxLength: 1,
      style: AppTypography.headline.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryText,
      ),
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF3C9F89), width: 1.8),
        ),
      ),
      onChanged: (v) => _onDigit(idx, v),
    );
  }
}
