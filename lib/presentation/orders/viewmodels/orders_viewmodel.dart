import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers.dart';
import '../../../domain/entities/delivery_entities.dart';
import '../../dashboard/viewmodels/dashboard_viewmodel.dart';

class OrdersViewModel extends AsyncNotifier<List<DeliveryOrder>> {
  @override
  Future<List<DeliveryOrder>> build() {
    return ref.read(deliveryRepositoryProvider).getOrders();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(deliveryRepositoryProvider).getOrders(),
    );
  }

  Future<DeliveryOrder> acceptOrder(String orderId) async {
    final updated = await ref
        .read(deliveryRepositoryProvider)
        .acceptOrder(orderId);
    await refresh();
    await ref.read(dashboardViewModelProvider.notifier).refresh();
    return updated;
  }

  Future<void> rejectOrder(String orderId) async {
    await ref.read(deliveryRepositoryProvider).rejectOrder(orderId);
    await refresh();
    await ref.read(dashboardViewModelProvider.notifier).refresh();
  }

  Future<DeliveryOrder> markPickedUp(String orderId) async {
    final updated = await ref
        .read(deliveryRepositoryProvider)
        .markPickedUp(orderId);
    await refresh();
    return updated;
  }

  Future<DeliveryOrder> completeDelivery({
    required String orderId,
    required String otp,
    required List<String> proofImagePaths,
  }) async {
    final updated = await ref
        .read(deliveryRepositoryProvider)
        .completeDelivery(
          orderId: orderId,
          otp: otp,
          proofImagePaths: proofImagePaths,
        );
    await refresh();
    await ref.read(dashboardViewModelProvider.notifier).refresh();
    return updated;
  }
}

final ordersViewModelProvider =
    AsyncNotifierProvider<OrdersViewModel, List<DeliveryOrder>>(
      OrdersViewModel.new,
    );
