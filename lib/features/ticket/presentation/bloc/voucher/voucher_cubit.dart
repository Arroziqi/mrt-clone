import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/payment_models.dart';
import '../../../data/repositories/voucher_repository.dart';
import 'voucher_state.dart';

/// Checks a voucher against the current order before paying.
class VoucherCubit extends Cubit<VoucherState> {
  final VoucherRepository _repository;

  VoucherCubit({required this._repository}) : super(const VoucherNone());

  // Only the answer to the latest request may change the state.
  int _request = 0;

  Future<void> apply(String code, PaymentRequest order) async {
    final request = ++_request;
    emit(const VoucherChecking());
    try {
      final quote = await _repository.apply(code, order);
      if (request == _request) emit(VoucherApplied(quote));
    } catch (e) {
      if (request == _request) {
        emit(VoucherRejected(e.toString().replaceFirst('Exception: ', '')));
      }
    }
  }

  void clear() {
    _request++;
    emit(const VoucherNone());
  }
}
