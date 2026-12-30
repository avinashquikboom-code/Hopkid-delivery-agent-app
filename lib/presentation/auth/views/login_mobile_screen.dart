import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/ui_kit.dart';
import '../viewmodels/partner_auth_viewmodel.dart';

class LoginMobileScreen extends ConsumerStatefulWidget {
  const LoginMobileScreen({super.key});

  @override
  ConsumerState<LoginMobileScreen> createState() => _LoginMobileScreenState();
}

class _LoginMobileScreenState extends ConsumerState<LoginMobileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileCtrl = TextEditingController();

  @override
  void dispose() {
    _mobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref
        .read(partnerAuthViewModelProvider.notifier)
        .sendOtp(_mobileCtrl.text);
    if (ok && mounted) {
      context.push('/otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(partnerAuthViewModelProvider);
    final size = MediaQuery.sizeOf(context);
    final heroHeight = (size.height * 0.23).clamp(155.0, 210.0);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroCard(heroHeight),
                  const SizedBox(height: 18),
                  _buildLoginCard(auth),
                  const SizedBox(height: 18),
                  _buildTrustStrip(),
                  const SizedBox(height: 14),
                  Text(
                    'By continuing, you agree to Hopkid Delivery Partner terms.\nNeed help? Contact your branch manager.',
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

  Widget _buildHeroCard(double height) {
    return Container(
      height: height,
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
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Text(
                    'HOPKID PARTNER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Delivery\nPartner App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.tagline,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.45),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/delivery_hero.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: Colors.white.withValues(alpha: 0.15),
                    alignment: Alignment.center,
                    child: const Icon(
                      AppIcons.truckLine,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(PartnerAuthState auth) {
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Welcome back', style: AppTypography.headline),
            const SizedBox(height: 6),
            Text(
              'Enter your registered 10-digit mobile number to receive a one-time verification code.',
              style: AppTypography.caption.copyWith(
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            if (auth.errorMessage != null) ...[
              ErrorBanner(auth.errorMessage!),
              const SizedBox(height: 12),
            ],
            const Text('Mobile Number', style: AppTypography.label),
            const SizedBox(height: 8),
            _mobileField(auth),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Send OTP',
              icon: AppIcons.arrowRight,
              isLoading: auth.isLoading,
              onPressed: _sendOtp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _mobileField(PartnerAuthState auth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6F2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBFE2D8)),
          ),
          child: const Text(
            '+91',
            style: TextStyle(
              color: Color(0xFF057A70),
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 10,
            style: AppTypography.body.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
            onFieldSubmitted: (_) {
              if (!auth.isLoading) _sendOtp();
            },
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              hintText: 'Enter mobile number',
              hintStyle: AppTypography.caption.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Icon(
                AppIcons.phone,
                size: 19,
                color: Color(0xFF057A70),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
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
                borderSide: const BorderSide(
                  color: Color(0xFF3C9F89),
                  width: 1.6,
                ),
              ),
            ),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length != 10) return 'Enter a valid 10-digit number';
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrustStrip() {
    return const Row(
      children: [
        Expanded(child: _TrustPill(icon: AppIcons.verified, label: 'Secure OTP')),
        SizedBox(width: 8),
        Expanded(child: _TrustPill(icon: AppIcons.truckLine, label: 'Live Orders')),
        SizedBox(width: 8),
        Expanded(child: _TrustPill(icon: AppIcons.check, label: 'Fast Payout')),
      ],
    );
  }
}

class _TrustPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF057A70)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
