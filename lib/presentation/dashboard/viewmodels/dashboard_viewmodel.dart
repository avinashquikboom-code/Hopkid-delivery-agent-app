import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/providers.dart';
import '../../../domain/entities/delivery_entities.dart';

class DashboardState {
  final DeliveryPartner partner;
  final DashboardOverview overview;

  const DashboardState({
    required this.partner,
    required this.overview,
  });
}

class DashboardViewModel extends AsyncNotifier<DashboardState> {
  @override
  Future<DashboardState> build() => _load();

  Future<DashboardState> _load() async {
    final repo = ref.read(deliveryRepositoryProvider);
    final partner = await repo.getProfile();
    final overview = await repo.getDashboardOverview();
    return DashboardState(partner: partner, overview: overview);
  }

  Future<void> toggleOnline(bool online) async {
    final current = state.value;
    if (current == null) return;
    await ref.read(deliveryRepositoryProvider).toggleOnlineStatus(online);
    state = AsyncData(
      DashboardState(
        partner: current.partner.copyWith(isOnline: online),
        overview: current.overview,
      ),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }
}

final dashboardViewModelProvider =
    AsyncNotifierProvider<DashboardViewModel, DashboardState>(
  DashboardViewModel.new,
);
