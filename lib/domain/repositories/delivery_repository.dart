import '../entities/delivery_entities.dart';

abstract class PartnerAuthRepository {
  Future<bool> hasActiveSession();
  Future<String?> sendOtp({required String countryCode, required String mobile});
  Future<void> verifyOtp({
    required String countryCode,
    required String mobile,
    required String otp,
  });
  Future<void> logout();
}

abstract class DeliveryRepository {
  Future<DeliveryPartner> getProfile();
  Future<DeliveryPartner> updateProfile({
    required String name,
    required String email,
    required String city,
    required String vehicleNumber,
  });
  Future<bool> toggleOnlineStatus(bool isOnline);
  Future<DashboardOverview> getDashboardOverview();
  Future<List<DeliveryOrder>> getOrders({DeliveryOrderStatus? status});
  Future<DeliveryOrder> getOrderById(String orderId);
  Future<DeliveryOrder> acceptOrder(String orderId);
  Future<void> rejectOrder(String orderId);
  Future<DeliveryOrder> markPickedUp(String orderId);
  Future<bool> verifyDeliveryOtp(String orderId, String otp);
  Future<DeliveryOrder> completeDelivery({
    required String orderId,
    required String otp,
    required List<String> proofImagePaths,
  });
  Future<EarningsSummary> getEarnings({String range = 'month'});
  Future<List<PartnerDocument>> getDocuments();
  Future<PartnerDocument> uploadDocument(String docId, String fileName);
  Future<BankAccount> getBankAccount();
  Future<BankAccount> updateBankAccount(BankAccount account);
  Future<List<AttendanceRecord>> getAttendanceHistory();
  Future<AttendanceRecord> checkIn();
  Future<AttendanceRecord> checkOut();
  Future<List<PartnerNotification>> getNotifications();
}
