import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../models/booking.dart';

sealed class BookingsState {
  const BookingsState();
}

final class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

final class BookingsError extends BookingsState {
  const BookingsError(this.message);
  final String message;
}

final class BookingsLoaded extends BookingsState {
  const BookingsLoaded({
    required this.active,
    required this.past,
  });

  final List<Booking> active;
  final List<Booking> past;
}

class BookingsCubit extends Cubit<BookingsState> {
  BookingsCubit(this._api) : super(const BookingsLoading());

  final ApiClient _api;

  Future<void> load() async {
    emit(const BookingsLoading());
    try {
      final active = await _api.myBookings(scope: 'active');
      final past = await _api.myBookings(scope: 'past');
      if (isClosed) return;
      emit(BookingsLoaded(active: active, past: past));
    } on ApiException catch (e) {
      if (!isClosed) emit(BookingsError(e.message));
    }
  }

  Future<String?> cancel(int bookingId) async {
    try {
      await _api.cancelBooking(bookingId);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> review(int bookingId, int rating, String? comment) async {
    try {
      await _api.reviewBooking(bookingId, rating, comment);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
