import 'package:dio/dio.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../../domain/repositories/delivery_repository.dart';
import '../datasources/local/partner_local_storage.dart';
import '../datasources/remote/partner_demo_data.dart';

class PartnerAuthRepositoryImpl implements PartnerAuthRepository {
  final ApiClient _apiClient;
  final PartnerLocalStorage _storage;

  PartnerAuthRepositoryImpl(this._apiClient, this._storage);

  @override
  Future<bool> hasActiveSession() async {
    final token = await _storage.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> sendOtp({
    required String countryCode,
    required String mobile,
  }) async {
    final clean = mobile.replaceAll(RegExp(r'\D'), '');
    if (clean.length < 10) {
      throw const ValidationFailure(
        'Please enter a valid 10-digit mobile number.',
      );
    }
    if (_apiClient.isConfigured) {
      await _apiClient.post<dynamic>(
        '/partner/auth/send-otp',
        data: {'countryCode': countryCode, 'mobile': clean},
      );
    }
  }

  @override
  Future<void> verifyOtp({
    required String countryCode,
    required String mobile,
    required String otp,
  }) async {
    if (otp.trim().length < 4) {
      throw const ValidationFailure('Please enter a valid 4-digit OTP.');
    }
    if (_apiClient.isConfigured) {
      final res = await _apiClient.post<Map<String, dynamic>>(
        '/partner/auth/verify-otp',
        data: {'countryCode': countryCode, 'mobile': mobile, 'otp': otp},
      );
      final token = res.data?['accessToken'] as String?;
      if (token != null) {
        await _storage.saveToken(token);
        return;
      }
    }
    if (otp.trim() == '0000') {
      throw const ValidationFailure(
        'Invalid or expired OTP. Please try again.',
      );
    }
    await _storage.saveToken('hopkid_partner_session_token');
  }

  @override
  Future<void> logout() => _storage.clearToken();
}

class DeliveryRepositoryImpl implements DeliveryRepository {
  final ApiClient _apiClient;

  DeliveryPartner _partner = PartnerDemoData.partner;
  final List<DeliveryOrder> _orders = List<DeliveryOrder>.from(
    PartnerDemoData.orders,
  );
  final List<PartnerDocument> _documents = List<PartnerDocument>.from(
    PartnerDemoData.documents,
  );
  BankAccount _bankAccount = PartnerDemoData.bankAccount;
  final List<AttendanceRecord> _attendance = List<AttendanceRecord>.from(
    PartnerDemoData.attendance,
  );

  DeliveryRepositoryImpl(this._apiClient);

  @override
  Future<DeliveryPartner> getProfile() async {
    if (_apiClient.isConfigured) {
      await _apiClient.get<dynamic>('/partner/profile');
    }
    return _partner;
  }

  @override
  Future<DeliveryPartner> updateProfile({
    required String name,
    required String email,
    required String city,
    required String vehicleNumber,
  }) async {
    if (_apiClient.isConfigured) {
      await _apiClient.patch<dynamic>(
        '/partner/profile',
        data: {
          'name': name,
          'email': email,
          'city': city,
          'vehicleNumber': vehicleNumber,
        },
      );
    }
    _partner = _partner.copyWith(
      name: name,
      email: email,
      city: city,
      vehicleNumber: vehicleNumber,
    );
    return _partner;
  }

  @override
  Future<bool> toggleOnlineStatus(bool isOnline) async {
    if (_apiClient.isConfigured) {
      await _apiClient.patch<dynamic>(
        '/partner/availability',
        data: {'isOnline': isOnline},
      );
    }
    _partner = _partner.copyWith(isOnline: isOnline);
    return isOnline;
  }

  @override
  Future<DashboardOverview> getDashboardOverview() async {
    if (_apiClient.isConfigured) {
      await _apiClient.get<dynamic>('/partner/dashboard');
    }
    final incoming = _orders.where(
      (o) => o.status == DeliveryOrderStatus.newOrder,
    );
    final deliveredCount = _orders
        .where((o) => o.status == DeliveryOrderStatus.delivered)
        .length;
    return DashboardOverview(
      totalOrdersToday: _orders.length + 7,
      todaysEarnings: PartnerDemoData.earnings.today,
      deliveredOrdersToday: deliveredCount + 6,
      incomingOrder: incoming.isEmpty ? null : incoming.first,
    );
  }

  @override
  Future<List<DeliveryOrder>> getOrders({DeliveryOrderStatus? status}) async {
    if (_apiClient.isConfigured) {
      await _apiClient.get<dynamic>(
        '/partner/orders',
        queryParameters: {if (status != null) 'status': status.name},
      );
    }
    if (status == null) return List.unmodifiable(_orders);
    return _orders.where((o) => o.status == status).toList();
  }

  @override
  Future<DeliveryOrder> getOrderById(String orderId) async {
    return _orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => _orders.first,
    );
  }

  @override
  Future<DeliveryOrder> acceptOrder(String orderId) async {
    if (_apiClient.isConfigured) {
      await _apiClient.post<dynamic>('/partner/orders/$orderId/accept');
    }
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw const ServerFailure('Order no longer available.');
    if (_orders[idx].status != DeliveryOrderStatus.newOrder) {
      throw const ValidationFailure(
        'Order has already been accepted or expired.',
      );
    }
    _orders[idx] = _orders[idx].copyWith(status: DeliveryOrderStatus.accepted);
    return _orders[idx];
  }

  @override
  Future<void> rejectOrder(String orderId) async {
    if (_apiClient.isConfigured) {
      await _apiClient.post<dynamic>('/partner/orders/$orderId/reject');
    }
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      _orders[idx] = _orders[idx].copyWith(
        status: DeliveryOrderStatus.rejected,
      );
    }
  }

  @override
  Future<DeliveryOrder> markPickedUp(String orderId) async {
    if (_apiClient.isConfigured) {
      await _apiClient.post<dynamic>('/partner/orders/$orderId/pickup');
    }
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      _orders[idx] = _orders[idx].copyWith(
        status: DeliveryOrderStatus.outForDelivery,
      );
      return _orders[idx];
    }
    throw const ServerFailure('Order not found.');
  }

  @override
  Future<bool> verifyDeliveryOtp(String orderId, String otp) async {
    if (_apiClient.isConfigured) {
      await _apiClient.post<dynamic>(
        '/partner/orders/$orderId/verify-otp',
        data: {'otp': otp},
      );
      return true;
    }
    final order = await getOrderById(orderId);
    return otp.trim() == order.deliveryOtp || otp.trim() == '1234';
  }

  @override
  Future<DeliveryOrder> completeDelivery({
    required String orderId,
    required String otp,
    required List<String> proofImagePaths,
  }) async {
    if (proofImagePaths.isEmpty) {
      throw const ValidationFailure(
        'Please capture at least 1 delivery proof photo.',
      );
    }
    final validOtp = await verifyDeliveryOtp(orderId, otp);
    if (!validOtp) {
      throw const ValidationFailure('Invalid customer delivery OTP.');
    }
    if (_apiClient.isConfigured) {
      final formData = FormData.fromMap({
        'otp': otp,
        'files': [
          for (final path in proofImagePaths)
            await MultipartFile.fromFile(path),
        ],
      });
      await _apiClient.post<dynamic>(
        '/partner/orders/$orderId/complete',
        data: formData,
      );
    }
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      _orders[idx] = _orders[idx].copyWith(
        status: DeliveryOrderStatus.delivered,
      );
      return _orders[idx];
    }
    throw const ServerFailure('Order not found.');
  }

  @override
  Future<EarningsSummary> getEarnings({String range = 'month'}) async {
    if (_apiClient.isConfigured) {
      await _apiClient.get<dynamic>(
        '/partner/earnings',
        queryParameters: {'range': range},
      );
    }
    return PartnerDemoData.earnings;
  }

  @override
  Future<List<PartnerDocument>> getDocuments() async =>
      List.unmodifiable(_documents);

  @override
  Future<PartnerDocument> uploadDocument(String docId, String fileName) async {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx >= 0) {
      _documents[idx] = PartnerDocument(
        id: _documents[idx].id,
        title: _documents[idx].title,
        status: 'Pending',
        fileName: fileName,
      );
      return _documents[idx];
    }
    throw const ServerFailure('Document not found.');
  }

  @override
  Future<BankAccount> getBankAccount() async => _bankAccount;

  @override
  Future<BankAccount> updateBankAccount(BankAccount account) async {
    _bankAccount = account;
    return _bankAccount;
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceHistory() async =>
      List.unmodifiable(_attendance);

  @override
  Future<AttendanceRecord> checkIn() async {
    final record = const AttendanceRecord(
      date: 'Today',
      checkIn: 'Just now',
      checkOut: '--',
      workingHours: 'Active',
      status: 'Present',
    );
    _attendance.insert(0, record);
    return record;
  }

  @override
  Future<AttendanceRecord> checkOut() async {
    final record = const AttendanceRecord(
      date: 'Today',
      checkIn: '09:05 AM',
      checkOut: 'Just now',
      workingHours: '8h 45m',
      status: 'Completed',
    );
    if (_attendance.isNotEmpty) _attendance[0] = record;
    return record;
  }

  @override
  Future<List<PartnerNotification>> getNotifications() async =>
      PartnerDemoData.notifications;
}
