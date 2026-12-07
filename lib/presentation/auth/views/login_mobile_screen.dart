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
import '../widgets/auth_layout.dart';
import '../viewmodels/partner_auth_viewmodel.dart';

class LoginMobileScreen extends ConsumerStatefulWidget {
  const LoginMobileScreen({super.key});

  @override
  ConsumerState<LoginMobileScreen> createState() => _LoginMobileScreenState();
}

class _LoginMobileScreenState extends ConsumerState<LoginMobileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileCtrl = TextEditingController(text: '9876511223');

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
    final vm = ref.read(partnerAuthViewModelProvider.notifier);
    final bannerHeight = (MediaQuery.sizeOf(context).height * 0.22).clamp(
      120.0,
      190.0,
    );

    return AuthLayout(
      children: [
        AuthBanner(
          height: bannerHeight,
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final word in AppConstants.tagline.split(' • '))
                        Text(
                          word,
                          style: AppTypography.headline.copyWith(height: 1.15),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/delivery_hero.jpg',
                    fit: BoxFit.cover,
                    height: double.infinity,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Login with Mobile', style: AppTypography.headline),
              const SizedBox(height: 4),
              Text(
                'Log in with your registered mobile number. '
                'We will send you a 4-digit OTP.',
                style: AppTypography.caption.copyWith(
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (auth.errorMessage != null) ErrorBanner(auth.errorMessage!),
              const Text('Mobile Number', style: AppTypography.label),
              const SizedBox(height: 8),
              _mobileField(auth, vm),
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
      ],
    );
  }

  Widget _mobileField(PartnerAuthState auth, PartnerAuthViewModel vm) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.only(left: 12, right: 4),
          decoration: BoxDecoration(
            color: AppColors.surfacePrimary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: auth.countryCode,
              icon: const Icon(AppIcons.arrowDown, size: 18),
              style: AppTypography.label.copyWith(fontSize: 14.5),
              dropdownColor: AppColors.surfacePrimary,
              borderRadius: BorderRadius.circular(14),
              items: const [
                DropdownMenuItem(value: '+91', child: Text('+91')),
                DropdownMenuItem(value: '+1', child: Text('+1')),
                DropdownMenuItem(value: '+971', child: Text('+971')),
              ],
              onChanged: (v) {
                if (v != null) vm.setCountryCode(v);
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 10,
            style: AppTypography.body.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
            onFieldSubmitted: (_) {
              if (!auth.isLoading) _sendOtp();
            },
            decoration: const InputDecoration(
              counterText: '',
              hintText: '10-digit number',
              prefixIcon: Icon(AppIcons.phone, size: 19),
            ),
            validator: (v) {
              final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 10) return 'Enter valid 10-digit number';
              return null;
            },
          ),
        ),
      ],
    );
  }
}
