import '../../../core/network/api_client.dart';

/// Real backend API data source for the Hopkid Delivery Agent Flutter App.
/// Connects strictly to `/api/v1/delivery/*` with zero mock/demo fallbacks.
class DeliveryApiService {
  final ApiClient _api;

  const DeliveryApiService(this._api);

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final res = await _api.post<Map<String, dynamic>>(
      '/delivery/auth/login',
      data: {'email': identifier, 'password': password},
    );
    return res.data ?? const <String, dynamic>{};
  }

  Future<Map<String, dynamic>> me() async {
    final res = await _api.get<Map<String, dynamic>>('/delivery/auth/me');
    return res.data ?? const <String, dynamic>{};
  }

  Future<void> logout() async {
    await _api.post<Map<String, dynamic>>('/delivery/auth/logout');
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final res = await _api.get<Map<String, dynamic>>('/delivery/dashboard');
    return res.data ?? const <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> getAssignments({
    String bucket = 'assigned',
    String search = '',
  }) async {
    final res = await _api.get<Map<String, dynamic>>(
      '/delivery/assignments',
      queryParameters: {
        'bucket': bucket,
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    final raw = res.data?['items'] as List<dynamic>? ?? const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> acceptAssignment(int orderId) async {
    await _api.post<Map<String, dynamic>>('/delivery/assignments/$orderId/accept');
  }

  Future<void> rejectAssignment(int orderId, String reason) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/assignments/$orderId/reject',
      data: {'reason': reason},
    );
  }

  Future<void> confirmPickup(int orderId, {String? remarks}) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/orders/$orderId/confirm-pickup',
      data: {'remarks': ?remarks},
    );
  }

  Future<void> startDelivery(int orderId) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/orders/$orderId/start-delivery',
    );
  }

  Future<void> markArrived(int orderId) async {
    await _api.post<Map<String, dynamic>>('/delivery/orders/$orderId/arrived');
  }

  Future<void> completeDelivery(
    int orderId, {
    required String otp,
    String? photoUrl,
    String? remarks,
  }) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/orders/$orderId/complete',
      data: {
        'otp': otp,
        if (photoUrl != null && photoUrl.isNotEmpty) 'photoUrl': photoUrl,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
  }

  Future<void> failDelivery(
    int orderId, {
    required String reason,
    String? remarks,
  }) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/orders/$orderId/fail',
      data: {
        'reason': reason,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
  }

  Future<void> updateLocation({
    required int agentId,
    required double lat,
    required double lng,
  }) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/tracking/location',
      data: {'agentId': agentId, 'lat': lat, 'lng': lng},
    );
  }

  Future<void> setAvailability({
    required int agentId,
    required String availability,
  }) async {
    await _api.put<Map<String, dynamic>>(
      '/delivery/availability',
      data: {'agentId': agentId, 'availability': availability},
    );
  }

  Future<Map<String, dynamic>> getCodSummary() async {
    final res = await _api.get<Map<String, dynamic>>('/delivery/cod/summary');
    return res.data ?? const <String, dynamic>{};
  }

  Future<void> registerDevice(String fcmToken, {String platform = 'android'}) async {
    await _api.post<Map<String, dynamic>>(
      '/delivery/devices/register',
      data: {'fcmToken': fcmToken, 'platform': platform},
    );
  }
}
