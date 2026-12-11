import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../models/barber.dart';
import '../models/review.dart';

sealed class BarberDetailState {
  const BarberDetailState();
}

final class BarberDetailLoading extends BarberDetailState {
  const BarberDetailLoading();
}

final class BarberDetailError extends BarberDetailState {
  const BarberDetailError(this.message);
  final String message;
}

final class BarberDetailLoaded extends BarberDetailState {
  const BarberDetailLoaded(this.barber, this.reviews);
  final BarberDetail barber;
  final List<Review> reviews;
}

class BarberDetailCubit extends Cubit<BarberDetailState> {
  BarberDetailCubit(this._api) : super(const BarberDetailLoading());

  final ApiClient _api;

  Future<void> load(int barberId) async {
    emit(const BarberDetailLoading());
    try {
      final detail = await _api.barber(barberId);
      final reviews = await _api.barberReviews(barberId);
      if (isClosed) return;
      emit(BarberDetailLoaded(detail, reviews));
    } on ApiException catch (e) {
      if (!isClosed) emit(BarberDetailError(e.message));
    }
  }
}
