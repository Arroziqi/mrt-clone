import 'package:equatable/equatable.dart';
import '../../../data/models/voucher_quote.dart';

sealed class VoucherState extends Equatable {
  const VoucherState();

  @override
  List<Object?> get props => [];
}

class VoucherNone extends VoucherState {
  const VoucherNone();
}

class VoucherChecking extends VoucherState {
  const VoucherChecking();
}

class VoucherApplied extends VoucherState {
  final VoucherQuote quote;

  const VoucherApplied(this.quote);

  @override
  List<Object?> get props => [quote];
}

class VoucherRejected extends VoucherState {
  final String message;

  const VoucherRejected(this.message);

  @override
  List<Object?> get props => [message];
}
