import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local/partner_local_storage.dart';
import '../../data/datasources/remote/delivery_api_service.dart';
import '../../data/repositories/delivery_repository_impl.dart';
import '../../domain/repositories/delivery_repository.dart';
import '../network/api_client.dart';
import '../routing/app_router.dart';

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    onSessionExpired: () {
      partnerRouter.go('/login');
    },
  ),
);

final partnerLocalStorageProvider = Provider<PartnerLocalStorage>(
  (ref) => PartnerLocalStorage(),
);

final partnerAuthRepositoryProvider = Provider<PartnerAuthRepository>((ref) {
  return PartnerAuthRepositoryImpl(
    ref.watch(apiClientProvider),
    ref.watch(partnerLocalStorageProvider),
  );
});

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  return DeliveryRepositoryImpl(ref.watch(apiClientProvider));
});

final deliveryApiServiceProvider = Provider<DeliveryApiService>(
  (ref) => DeliveryApiService(ref.watch(apiClientProvider)),
);
