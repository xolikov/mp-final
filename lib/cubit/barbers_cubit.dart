import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/api_client.dart';
import '../data/api_exception.dart';
import '../data/prefs_store.dart';
import '../models/barber.dart';

sealed class BarbersState {
  const BarbersState();
}

final class BarbersLoading extends BarbersState {
  const BarbersLoading();
}

final class BarbersError extends BarbersState {
  const BarbersError(this.message);
  final String message;
}

final class BarbersLoaded extends BarbersState {
  const BarbersLoaded({
    required this.barbers,
    required this.districts,
    this.selectedDistrict,
    this.query = '',
    this.sort = 'rating',
  });

  final List<BarberSummary> barbers;
  final List<String> districts;
  final String? selectedDistrict;
  final String query;
  final String sort;
}

class BarbersCubit extends Cubit<BarbersState> {
  BarbersCubit(this._api, this._prefs) : super(const BarbersLoading());

  final ApiClient _api;
  final PrefsStore _prefs;

  List<String> _districts = [];
  String? _selectedDistrict;
  String _query = '';
  String _sort = 'rating';

  Future<void> load({bool restoreSavedDistrict = false}) async {
    if (restoreSavedDistrict) {
      _selectedDistrict = _prefs.lastDistrict;
    }
    emit(const BarbersLoading());
    try {
      if (_districts.isEmpty) {
        _districts = await _api.districts();
      }
      if (_selectedDistrict != null && !_districts.contains(_selectedDistrict)) {
        _selectedDistrict = null;
        await _prefs.setLastDistrict(null);
      }
      final list = await _api.barbers(
        district: _selectedDistrict,
        q: _query,
        sort: _sort,
      );
      if (isClosed) return;
      emit(BarbersLoaded(
        barbers: list,
        districts: _districts,
        selectedDistrict: _selectedDistrict,
        query: _query,
        sort: _sort,
      ));
    } on ApiException catch (e) {
      if (!isClosed) emit(BarbersError(e.message));
    }
  }

  Future<void> selectDistrict(String? district) async {
    _selectedDistrict = district;
    await _prefs.setLastDistrict(district);
    await load();
  }

  Future<void> search(String query) async {
    _query = query;
    await load();
  }

  Future<void> setSort(String sort) async {
    _sort = sort;
    await load();
  }
}
