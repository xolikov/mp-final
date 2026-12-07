import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../models/slot.dart';

sealed class SlotsState {
  const SlotsState();
}

final class SlotsLoading extends SlotsState {
  const SlotsLoading();
}

final class SlotsError extends SlotsState {
  const SlotsError(this.message);
  final String message;
}

final class SlotsLoaded extends SlotsState {
  const SlotsLoaded(this.daySlots);
  final DaySlots daySlots;
}

class SlotsCubit extends Cubit<SlotsState> {
  SlotsCubit(this._api) : super(const SlotsLoading());

  final ApiClient _api;

  Future<void> load(
    int barberId,
    DateTime date,
    List<int> serviceIds,
  ) async {
    emit(const SlotsLoading());
    try {
      final result = await _api.slots(barberId, date, serviceIds);
      if (isClosed) return;
      emit(SlotsLoaded(result));
    } on ApiException catch (e) {
      if (!isClosed) emit(SlotsError(e.message));
    }
  }
}
