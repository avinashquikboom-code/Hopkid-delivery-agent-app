import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers.dart';
import '../../../domain/entities/delivery_entities.dart';

class ProfileBundle {
  final DeliveryPartner partner;
  final List<PartnerDocument> documents;
  final BankAccount bankAccount;
  final List<AttendanceRecord> attendance;
  final List<PartnerNotification> notifications;

  const ProfileBundle({
    required this.partner,
    required this.documents,
    required this.bankAccount,
    required this.attendance,
    required this.notifications,
  });
}

class PartnerProfileViewModel extends AsyncNotifier<ProfileBundle> {
  @override
  Future<ProfileBundle> build() => _load();

  Future<ProfileBundle> _load() async {
    final repo = ref.read(deliveryRepositoryProvider);
    return ProfileBundle(
      partner: await repo.getProfile(),
      documents: await repo.getDocuments(),
      bankAccount: await repo.getBankAccount(),
      attendance: await repo.getAttendanceHistory(),
      notifications: await repo.getNotifications(),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String city,
    required String vehicleNumber,
  }) async {
    await ref
        .read(deliveryRepositoryProvider)
        .updateProfile(
          name: name,
          email: email,
          city: city,
          vehicleNumber: vehicleNumber,
        );
    state = await AsyncValue.guard(_load);
  }

  Future<void> uploadDocument(String docId, String fileName) async {
    await ref.read(deliveryRepositoryProvider).uploadDocument(docId, fileName);
    state = await AsyncValue.guard(_load);
  }

  Future<void> updateBank(BankAccount account) async {
    await ref.read(deliveryRepositoryProvider).updateBankAccount(account);
    state = await AsyncValue.guard(_load);
  }

  Future<void> checkIn() async {
    await ref.read(deliveryRepositoryProvider).checkIn();
    state = await AsyncValue.guard(_load);
  }

  Future<void> checkOut() async {
    await ref.read(deliveryRepositoryProvider).checkOut();
    state = await AsyncValue.guard(_load);
  }
}

final partnerProfileViewModelProvider =
    AsyncNotifierProvider<PartnerProfileViewModel, ProfileBundle>(
      PartnerProfileViewModel.new,
    );
