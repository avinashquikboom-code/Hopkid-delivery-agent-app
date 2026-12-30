import 'package:dio/dio.dart';

import '../../../core/errors/failures.dart';
import '../../../core/network/api_client.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../../domain/repositories/delivery_repository.dart';
import '../datasources/local/partner_local_storage.dart';

class PartnerAuthRepositoryImpl implements PartnerAuthRepository {
  final ApiClient _apiClient;
  final PartnerLocalStorage _storage;

  PartnerAuthRepositoryImpl(this._apiClient, this._storage);

  @override
  Future<bool> hasActiveSession() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) return false;
    try {
      await _apiClient.get<Map<String, dynamic>>('/partner/auth/me');
      return true;
    } on AuthFailure {
      await _storage.clearSession();
      return false;
    } on NetworkFailure {
      // Allow offline launch to proceed to UI where retry is available.
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String?> sendOtp({
    required String countryCode,
    required String mobile,
  }) async {
    final clean = mobile.replaceAll(RegExp(r'\D'), '');
    if (clean.length < 10) {
      throw const ValidationFailure(
        'Please enter a valid 10-digit mobile number.',
      );
    }
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/auth/send-otp',
      data: {'countryCode': countryCode, 'mobile': clean},
    );
    return res.data?['devOtp']?.toString();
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
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/auth/verify-otp',
      data: {'countryCode': countryCode, 'mobile': mobile, 'otp': otp.trim()},
    );
    final token = res.data?['accessToken']?.toString();
    final refreshToken = res.data?['refreshToken']?.toString();
    if (token == null || token.isEmpty) {
      throw const ServerFailure('Login token was not returned by the server.');
    }
    await _storage.saveTokens(accessToken: token, refreshToken: refreshToken);
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.post<dynamic>('/partner/auth/logout');
    } catch (_) {
      // Clear local session regardless of network errors.
    }
    await _storage.clearSession();
  }
}

class DeliveryRepositoryImpl implements DeliveryRepository {
  final ApiClient _apiClient;

  DeliveryRepositoryImpl(this._apiClient);

  DeliveryPartner _parsePartner(Map<String, dynamic> raw) {
    final m = (raw['partner'] is Map)
        ? Map<String, dynamic>.from(raw['partner'] as Map)
        : raw;
    return DeliveryPartner(
      id: (m['id'] ?? '0').toString(),
      name: (m['name'] ?? 'Delivery Partner').toString(),
      mobile: (m['mobile'] ?? '').toString(),
      email: (m['email'] ?? '').toString(),
      city: (m['city'] ?? 'Hopkid Hub').toString(),
      vehicleNumber: (m['vehicleNumber'] ?? '').toString(),
      isVerified: m['isVerified'] == true,
      isOnline: m['isOnline'] == true,
    );
  }

  DeliveryOrderStatus _parseStatus(String? value) => switch (value) {
    'accepted' => DeliveryOrderStatus.accepted,
    'pickedUp' => DeliveryOrderStatus.pickedUp,
    'outForDelivery' => DeliveryOrderStatus.outForDelivery,
    'delivered' => DeliveryOrderStatus.delivered,
    'rejected' => DeliveryOrderStatus.rejected,
    _ => DeliveryOrderStatus.newOrder,
  };

  DeliveryOrder _parseOrder(Map<String, dynamic> m) {
    final rawItems = m['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((it) {
          final map = Map<String, dynamic>.from(it);
          return OrderProductItem(
            id: (map['id'] ?? '1').toString(),
            name: (map['name'] ?? 'Hopkid Product').toString(),
            size: (map['size'] ?? 'Std').toString(),
            quantity: _toInt(map['quantity'], fallback: 1),
            imageAsset: (map['imageAsset'] ?? 'assets/images/delivery_hero.jpg')
                .toString(),
          );
        })
        .toList();

    return DeliveryOrder(
      id: (m['id'] ?? '').toString(),
      status: _parseStatus(m['status']?.toString()),
      distanceKm: _toDouble(m['distanceKm'], fallback: 2.5),
      etaMinutes: _toInt(m['etaMinutes'], fallback: 20),
      acceptCountdownSeconds: _toInt(m['acceptCountdownSeconds'], fallback: 45),
      estimatedEarnings: _toDouble(m['estimatedEarnings'], fallback: 45),
      pickupName: (m['pickupName'] ?? 'Hopkid Store Hub').toString(),
      pickupAddress: (m['pickupAddress'] ?? '').toString(),
      pickupPhone: (m['pickupPhone'] ?? '').toString(),
      customerName: (m['customerName'] ?? 'Customer').toString(),
      customerAddress: (m['customerAddress'] ?? '').toString(),
      customerPhone: (m['customerPhone'] ?? '').toString(),
      customerLat: _toDouble(m['customerLat'], fallback: 19.076),
      customerLng: _toDouble(m['customerLng'], fallback: 72.8777),
      items: items.isEmpty
          ? const [
              OrderProductItem(
                id: '1',
                name: 'Hopkid Package',
                size: 'Std',
                quantity: 1,
                imageAsset: 'assets/images/delivery_hero.jpg',
              ),
            ]
          : items,
      deliveryOtp: (m['deliveryOtp'] ?? '').toString(),
      createdAt: (m['createdAt'] ?? '').toString(),
    );
  }

  static int _toInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static double _toDouble(dynamic v, {double fallback = 0}) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? fallback;
  }

  @override
  Future<DeliveryPartner> getProfile() async {
    final res = await _apiClient.get<Map<String, dynamic>>('/partner/profile');
    return _parsePartner(res.data ?? const {});
  }

  @override
  Future<DeliveryPartner> updateProfile({
    required String name,
    required String email,
    required String city,
    required String vehicleNumber,
  }) async {
    final res = await _apiClient.patch<Map<String, dynamic>>(
      '/partner/profile',
      data: {
        'name': name,
        'email': email,
        'city': city,
        'vehicleNumber': vehicleNumber,
      },
    );
    return _parsePartner(res.data ?? const {});
  }

  @override
  Future<bool> toggleOnlineStatus(bool isOnline) async {
    final res = await _apiClient.patch<Map<String, dynamic>>(
      '/partner/availability',
      data: {
        'isOnline': isOnline,
        'availability': isOnline ? 'ONLINE' : 'OFFLINE',
      },
    );
    return res.data?['isOnline'] == true;
  }

  @override
  Future<DashboardOverview> getDashboardOverview() async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/dashboard',
    );
    final data = res.data ?? const {};
    final incoming = data['incomingOrder'];
    return DashboardOverview(
      totalOrdersToday: _toInt(data['totalOrdersToday']),
      todaysEarnings: _toDouble(data['todaysEarnings']),
      deliveredOrdersToday: _toInt(data['deliveredOrdersToday']),
      incomingOrder: incoming is Map
          ? _parseOrder(Map<String, dynamic>.from(incoming))
          : null,
    );
  }

  @override
  Future<List<DeliveryOrder>> getOrders({DeliveryOrderStatus? status}) async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/orders',
      queryParameters: {if (status != null) 'status': status.name},
    );
    final raw = (res.data?['items'] ?? res.data?['orders']) as List<dynamic>? ??
        const [];
    return raw
        .whereType<Map>()
        .map((m) => _parseOrder(Map<String, dynamic>.from(m)))
        .toList();
  }

  @override
  Future<DeliveryOrder> getOrderById(String orderId) async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/orders/${Uri.encodeComponent(orderId)}',
    );
    final order = res.data?['order'];
    if (order is Map) {
      return _parseOrder(Map<String, dynamic>.from(order));
    }
    throw const ServerFailure('Order not found.');
  }

  @override
  Future<DeliveryOrder> acceptOrder(String orderId) async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/orders/${Uri.encodeComponent(orderId)}/accept',
    );
    final order = res.data?['order'];
    if (order is Map) return _parseOrder(Map<String, dynamic>.from(order));
    return getOrderById(orderId);
  }

  @override
  Future<void> rejectOrder(String orderId) async {
    await _apiClient.post<dynamic>(
      '/partner/orders/${Uri.encodeComponent(orderId)}/reject',
      data: {'reason': 'Rejected by delivery partner'},
    );
  }

  @override
  Future<DeliveryOrder> markPickedUp(String orderId) async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/orders/${Uri.encodeComponent(orderId)}/pickup',
    );
    final order = res.data?['order'];
    if (order is Map) return _parseOrder(Map<String, dynamic>.from(order));
    return getOrderById(orderId);
  }

  @override
  Future<bool> verifyDeliveryOtp(String orderId, String otp) async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/orders/${Uri.encodeComponent(orderId)}/verify-otp',
      data: {'otp': otp.trim()},
    );
    return res.data?['verified'] == true;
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
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/orders/${Uri.encodeComponent(orderId)}/complete',
      data: FormData.fromMap({
        'otp': otp.trim(),
        'photoUrl': proofImagePaths.first,
      }),
    );
    final order = res.data?['order'];
    if (order is Map) return _parseOrder(Map<String, dynamic>.from(order));
    return getOrderById(orderId);
  }

  @override
  Future<EarningsSummary> getEarnings({String range = 'month'}) async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/earnings',
      queryParameters: {'range': range},
    );
    final d = res.data ?? const {};
    final rawPayouts = d['payouts'] as List<dynamic>? ?? const [];
    return EarningsSummary(
      totalEarnings: _toDouble(d['totalEarnings']),
      thisMonth: _toDouble(d['thisMonth']),
      today: _toDouble(d['today']),
      thisWeek: _toDouble(d['thisWeek']),
      fixedSalary: _toDouble(d['fixedSalary']),
      deliveryIncentive: _toDouble(d['deliveryIncentive']),
      otherBonuses: _toDouble(d['otherBonuses']),
      payouts: rawPayouts
          .whereType<Map>()
          .map((p) {
            final m = Map<String, dynamic>.from(p);
            return PayoutTransaction(
              id: (m['id'] ?? '').toString(),
              date: (m['date'] ?? '').toString(),
              amount: _toDouble(m['amount']),
              status: (m['status'] ?? 'Pending').toString(),
              method: (m['method'] ?? 'Bank Transfer').toString(),
            );
          })
          .toList(),
    );
  }

  @override
  Future<List<PartnerDocument>> getDocuments() async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/documents',
    );
    final raw = res.data?['items'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map>()
        .map((it) {
          final m = Map<String, dynamic>.from(it);
          return PartnerDocument(
            id: (m['id'] ?? '').toString(),
            title: (m['title'] ?? '').toString(),
            status: (m['status'] ?? 'Pending').toString(),
            fileName: m['fileName']?.toString(),
          );
        })
        .toList();
  }

  @override
  Future<PartnerDocument> uploadDocument(String docId, String fileName) async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/documents/${Uri.encodeComponent(docId)}',
      data: {'fileName': fileName},
    );
    final m = (res.data?['document'] is Map)
        ? Map<String, dynamic>.from(res.data!['document'] as Map)
        : <String, dynamic>{};
    return PartnerDocument(
      id: (m['id'] ?? docId).toString(),
      title: (m['title'] ?? docId).toString(),
      status: (m['status'] ?? 'Pending').toString(),
      fileName: m['fileName']?.toString() ?? fileName,
    );
  }

  @override
  Future<BankAccount> getBankAccount() async {
    final res = await _apiClient.get<Map<String, dynamic>>('/partner/bank');
    final m = (res.data?['bankAccount'] is Map)
        ? Map<String, dynamic>.from(res.data!['bankAccount'] as Map)
        : <String, dynamic>{};
    return BankAccount(
      accountHolder: (m['accountHolder'] ?? '').toString(),
      bankName: (m['bankName'] ?? '').toString(),
      accountNumber: (m['accountNumber'] ?? '').toString(),
      ifscCode: (m['ifscCode'] ?? '').toString(),
    );
  }

  @override
  Future<BankAccount> updateBankAccount(BankAccount account) async {
    final res = await _apiClient.put<Map<String, dynamic>>(
      '/partner/bank',
      data: {
        'accountHolder': account.accountHolder,
        'bankName': account.bankName,
        'accountNumber': account.accountNumber,
        'ifscCode': account.ifscCode,
      },
    );
    final m = (res.data?['bankAccount'] is Map)
        ? Map<String, dynamic>.from(res.data!['bankAccount'] as Map)
        : <String, dynamic>{};
    return BankAccount(
      accountHolder: (m['accountHolder'] ?? account.accountHolder).toString(),
      bankName: (m['bankName'] ?? account.bankName).toString(),
      accountNumber: (m['accountNumber'] ?? account.accountNumber).toString(),
      ifscCode: (m['ifscCode'] ?? account.ifscCode).toString(),
    );
  }

  @override
  Future<List<AttendanceRecord>> getAttendanceHistory() async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/attendance',
    );
    final raw = res.data?['items'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map>()
        .map((it) {
          final m = Map<String, dynamic>.from(it);
          return AttendanceRecord(
            date: (m['date'] ?? '').toString(),
            checkIn: (m['checkIn'] ?? '--').toString(),
            checkOut: (m['checkOut'] ?? '--').toString(),
            workingHours: (m['workingHours'] ?? '--').toString(),
            status: (m['status'] ?? 'Present').toString(),
          );
        })
        .toList();
  }

  @override
  Future<AttendanceRecord> checkIn() async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/attendance/check-in',
    );
    final m = (res.data?['record'] is Map)
        ? Map<String, dynamic>.from(res.data!['record'] as Map)
        : <String, dynamic>{};
    return AttendanceRecord(
      date: (m['date'] ?? 'Today').toString(),
      checkIn: (m['checkIn'] ?? 'Just now').toString(),
      checkOut: (m['checkOut'] ?? '--').toString(),
      workingHours: (m['workingHours'] ?? 'Active').toString(),
      status: (m['status'] ?? 'Present').toString(),
    );
  }

  @override
  Future<AttendanceRecord> checkOut() async {
    final res = await _apiClient.post<Map<String, dynamic>>(
      '/partner/attendance/check-out',
    );
    final m = (res.data?['record'] is Map)
        ? Map<String, dynamic>.from(res.data!['record'] as Map)
        : <String, dynamic>{};
    return AttendanceRecord(
      date: (m['date'] ?? 'Today').toString(),
      checkIn: (m['checkIn'] ?? '--').toString(),
      checkOut: (m['checkOut'] ?? 'Just now').toString(),
      workingHours: (m['workingHours'] ?? 'Completed').toString(),
      status: (m['status'] ?? 'Completed').toString(),
    );
  }

  @override
  Future<List<PartnerNotification>> getNotifications() async {
    final res = await _apiClient.get<Map<String, dynamic>>(
      '/partner/notifications',
    );
    final raw = res.data?['items'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map>()
        .map((it) {
          final m = Map<String, dynamic>.from(it);
          return PartnerNotification(
            id: (m['id'] ?? '').toString(),
            title: (m['title'] ?? '').toString(),
            body: (m['body'] ?? '').toString(),
            time: (m['time'] ?? '').toString(),
            type: (m['type'] ?? 'order').toString(),
            isRead: m['isRead'] == true,
          );
        })
        .toList();
  }
}
