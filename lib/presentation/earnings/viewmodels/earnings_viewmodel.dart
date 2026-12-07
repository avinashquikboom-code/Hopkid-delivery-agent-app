import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers.dart';
import '../../../domain/entities/delivery_entities.dart';

class EarningsViewModel extends AsyncNotifier<EarningsSummary> {
  String _range = 'month';
  String get selectedRange => _range;

  @override
  Future<EarningsSummary> build() {
    return ref.read(deliveryRepositoryProvider).getEarnings(range: _range);
  }

  Future<void> setRange(String range) async {
    _range = range;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(deliveryRepositoryProvider).getEarnings(range: _range),
    );
  }
}

final earningsViewModelProvider =
    AsyncNotifierProvider<EarningsViewModel, EarningsSummary>(
      EarningsViewModel.new,
    );
