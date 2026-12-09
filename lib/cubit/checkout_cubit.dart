import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../models/booking.dart';

sealed class CheckoutState {
  const CheckoutState();
}

final class CheckoutIdle extends CheckoutState {
  const CheckoutIdle();
}

final class CheckoutSubmitting extends CheckoutState {
  const CheckoutSubmitting();
}

final class CheckoutSuccess extends CheckoutState {
  const CheckoutSuccess(this.booking);
  final Booking booking;
}

final class CheckoutConflict extends CheckoutState {
  const CheckoutConflict(this.message);
  final String message;
}

final class CheckoutError extends CheckoutState {
  const CheckoutError(this.message, [this.fieldErrors = const {}]);
  final String message;
  final Map<String, String> fieldErrors;
}

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._api) : super(const CheckoutIdle());

  final ApiClient _api;

  Future<void> submit({
    required int barberId,
    required List<int> serviceIds,
    required DateTime date,
    required String slotTime,
    required String clientName,
    required String clientPhone,
    String? notes,
  }) async {
    emit(const CheckoutSubmitting());
    try {
      final booking = await _api.createBooking(
        barberId: barberId,
        serviceIds: serviceIds,
        date: date,
        slotTime: slotTime,
        clientName: clientName,
        clientPhone: clientPhone,
        notes: notes,
      );
      if (isClosed) return;
      emit(CheckoutSuccess(booking));
    } on ApiException catch (e) {
      if (isClosed) return;
      if (e.isConflict) {
        emit(CheckoutConflict(e.message));
      } else {
        emit(CheckoutError(e.message, e.fieldErrors));
      }
    }
  }

  void reset() => emit(const CheckoutIdle());
}
