import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/services/providers.dart';
import '../../dashboard/viewmodels/dashboard_viewmodel.dart';
import '../../earnings/viewmodels/earnings_viewmodel.dart';
import '../../orders/viewmodels/orders_viewmodel.dart';
import '../../profile/viewmodels/profile_viewmodel.dart';

class PartnerAuthState {
  final String countryCode;
  final String mobile;
  final bool isLoading;
  final bool isAuthenticated;
  final int resendSeconds;
  final String? devOtp;
  final String? errorMessage;

  const PartnerAuthState({
    this.countryCode = '+91',
    this.mobile = '',
    this.isLoading = false,
    this.isAuthenticated = false,
    this.resendSeconds = 0,
    this.devOtp,
    this.errorMessage,
  });

  PartnerAuthState copyWith({
    String? countryCode,
    String? mobile,
    bool? isLoading,
    bool? isAuthenticated,
    int? resendSeconds,
    String? devOtp,
    bool clearDevOtp = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PartnerAuthState(
      countryCode: countryCode ?? this.countryCode,
      mobile: mobile ?? this.mobile,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      devOtp: clearDevOtp ? null : (devOtp ?? this.devOtp),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PartnerAuthViewModel extends Notifier<PartnerAuthState> {
  Timer? _timer;

  @override
  PartnerAuthState build() {
    ref.onDispose(() => _timer?.cancel());
    return const PartnerAuthState();
  }

  void setCountryCode(String code) {
    state = state.copyWith(countryCode: code, clearError: true);
  }

  Future<bool> sendOtp(String mobile) async {
    state = state.copyWith(isLoading: true, mobile: mobile, clearError: true, clearDevOtp: true);
    try {
      final otp = await ref
          .read(partnerAuthRepositoryProvider)
          .sendOtp(countryCode: state.countryCode, mobile: mobile);
      _startResendTimer();
      state = state.copyWith(isLoading: false, devOtp: otp);
      return true;
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to send OTP. Please try again.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref
          .read(partnerAuthRepositoryProvider)
          .verifyOtp(
            countryCode: state.countryCode,
            mobile: state.mobile,
            otp: otp,
          );
      _timer?.cancel();
      _invalidateDataProviders();
      state = state.copyWith(isLoading: false, isAuthenticated: true);
      return true;
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'OTP verification failed.',
      );
      return false;
    }
  }

  void _startResendTimer() {
    _timer?.cancel();
    state = state.copyWith(resendSeconds: 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state.resendSeconds <= 1) {
        t.cancel();
        state = state.copyWith(resendSeconds: 0);
      } else {
        state = state.copyWith(resendSeconds: state.resendSeconds - 1);
      }
    });
  }

  void _invalidateDataProviders() {
    ref.invalidate(dashboardViewModelProvider);
    ref.invalidate(ordersViewModelProvider);
    ref.invalidate(earningsViewModelProvider);
    ref.invalidate(partnerProfileViewModelProvider);
  }

  Future<void> logout() async {
    await ref.read(partnerAuthRepositoryProvider).logout();
    _invalidateDataProviders();
    state = const PartnerAuthState();
  }
}

final partnerAuthViewModelProvider =
    NotifierProvider<PartnerAuthViewModel, PartnerAuthState>(
      PartnerAuthViewModel.new,
    );
