import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/app_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_text_style.dart';
import '../../../../shared/models/mrt_station.dart';
import '../../../../shared/widget/app_button.dart';
import '../../../../shared/widget/station_selector_sheet.dart';
import '../widgets/ticket_route_card.dart';
import '../widgets/passenger_selector.dart';
import '../widgets/voucher_card.dart';
import '../widgets/purchase_summary.dart';
import '../bloc/payment/payment_cubit.dart';
import '../bloc/payment/payment_state.dart';
import '../bloc/voucher/voucher_cubit.dart';
import '../bloc/voucher/voucher_state.dart';
import '../../data/models/payment_models.dart';
import 'checkout_webview_page.dart';

class BuyTicketPage extends StatefulWidget {
  final MrtStation? initialDeparture;
  final MrtStation? initialDestination;

  const BuyTicketPage({
    super.key,
    this.initialDeparture,
    this.initialDestination,
  });

  @override
  State<BuyTicketPage> createState() => _BuyTicketPageState();
}

class _BuyTicketPageState extends State<BuyTicketPage> {
  MrtStation? _departure;
  MrtStation? _destination;
  bool _isRoundTrip = false;
  int _passengers = 1;
  bool _addOnEnabled = false;
  final _voucherController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _departure = widget.initialDeparture;
    _destination = widget.initialDestination;
    context.read<VoucherCubit>().clear();
  }

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  Future<void> _pickDeparture() async {
    final result = await showModalBottomSheet<MrtStation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StationSelectorSheet(
        mode: StationSelectorMode.departure,
        currentSelection: _departure,
      ),
    );
    if (result != null) {
      _updateOrder(() {
        _departure = result;
        if (_destination == result) _destination = null;
      });
    }
  }

  Future<void> _pickDestination() async {
    if (_departure == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a departure station first.')),
      );
      return;
    }
    final result = await showModalBottomSheet<MrtStation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StationSelectorSheet(
        mode: StationSelectorMode.destination,
        departureStation: _departure,
        currentSelection: _destination,
      ),
    );
    if (result != null) _updateOrder(() => _destination = result);
  }

  void _swap() {
    _updateOrder(() {
      final tmp = _departure;
      _departure = _destination;
      _destination = tmp;
    });
  }

  FareBreakdown get _fare => FareBreakdown(
        oneWayPrice: (_departure != null && _destination != null)
            ? computePrice(_departure!, _destination!)
            : fareForHops(0),
        passengers: _passengers,
        isRoundTrip: _isRoundTrip,
        hasProtection: _addOnEnabled,
      );

  PaymentRequest? get _order => (_departure == null || _destination == null)
      ? null
      : PaymentRequest(
          departureId: _departure!.id,
          destinationId: _destination!.id,
          passengers: _passengers,
          isRoundTrip: _isRoundTrip,
          addOnProteksi: _addOnEnabled,
        );

  /// Applies a change to the order and prices the voucher again, because the
  /// discount depends on the fare.
  void _updateOrder(VoidCallback change) {
    setState(change);
    final vouchers = context.read<VoucherCubit>();
    if (vouchers.state is VoucherNone) return;
    _order == null ? vouchers.clear() : _applyVoucher();
  }

  void _applyVoucher() {
    final code = _voucherController.text.trim();
    final order = _order;
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both stations first.')),
      );
    } else if (code.isEmpty) {
      context.read<VoucherCubit>().clear();
    } else {
      context.read<VoucherCubit>().apply(code, order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = context.watch<PaymentCubit>().state;
    final isLoading = paymentState is PaymentLoading;
    final voucherState = context.watch<VoucherCubit>().state;
    final discount = voucherState is VoucherApplied ? voucherState.quote.discountAmount : 0;
    final fare = _fare;

    return BlocListener<PaymentCubit, PaymentState>(
      listener: (context, state) {
        if (state is PaymentSuccess) {
          final cubit = context.read<PaymentCubit>();
          final repo = cubit.repository;
          cubit.reset(); // Reset state so going back doesn't trigger again

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CheckoutWebviewPage(
                invoiceUrl: state.response.invoiceUrl,
                orderId: state.response.orderId,
                paymentRepository: repo,
                departure: _departure!,
                destination: _destination!,
                passengers: _passengers,
                amount: state.response.finalAmount,
              ),
            ),
          );
        } else if (state is PaymentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text('Buy Ticket',
              style: AppTextStyle.title.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
          centerTitle: false,
          titleSpacing: 0,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route card
                  TicketRouteCard(
                    departure: _departure,
                    destination: _destination,
                    isRoundTrip: _isRoundTrip,
                    onToggleRoundTrip: () => _updateOrder(() => _isRoundTrip = !_isRoundTrip),
                    onTapDeparture: _pickDeparture,
                    onTapDestination: _pickDestination,
                    onSwap: _swap,
                  ),
                  const SizedBox(height: 24),
                  // Passengers
                  PassengerSelector(
                    count: _passengers,
                    onChanged: (n) => _updateOrder(() => _passengers = n),
                  ),
                  const SizedBox(height: 20),
                  // Voucher
                  VoucherCard(
                    controller: _voucherController,
                    state: voucherState,
                    onApply: _applyVoucher,
                    onEdited: () => context.read<VoucherCubit>().clear(),
                  ),
                  const SizedBox(height: 20),
                  // Add-On
                  _AddOnSection(
                    enabled: _addOnEnabled,
                    onToggle: (v) => _updateOrder(() => _addOnEnabled = v),
                  ),
                  const SizedBox(height: 20),
                  // Purchase summary
                  PurchaseSummary(
                    departure: _departure,
                    destination: _destination,
                    fare: fare,
                    discount: discount,
                  ),
                  const SizedBox(height: 20),
                  // Promo mini-banners
                  _PromoBanners(),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => AppRouter.showTerms(context),
                    child: const Center(
                      child: Text('Read Term and Conditions',
                          style: TextStyle(color: AppColors.ink)),
                    ),
                  ),
                  const SizedBox(height: 80), // space for FAB
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.ink,
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: AppButton(
              text: 'Pay ${formatRp(fare.total - discount)}',
              onPressed: (_departure != null && _destination != null && !isLoading)
                  ? () {
                      context.read<PaymentCubit>().createPayment(
                            departureId: _departure!.id,
                            destinationId: _destination!.id,
                            passengers: _passengers,
                            isRoundTrip: _isRoundTrip,
                            addOnProteksi: _addOnEnabled,
                            voucherCode: _voucherController.text.trim(),
                          );
                    }
                  : null,
              variant: AppButtonVariant.action,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _AddOnSection extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const _AddOnSection({required this.enabled, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add-On', style: AppTextStyle.body.copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield_outlined, color: AppColors.ink, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Travel protection',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text('${formatRp(FareBreakdown.protectionPrice)} per passenger',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                onChanged: onToggle,
                key: const Key('protection-switch'),
                activeTrackColor: AppColors.ink,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PromoBanners extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.inkSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Trips with DISKON50', style: TextStyle(color: Colors.white, fontSize: 10)),
                const Text('50%',
                    style: TextStyle(color: AppColors.accentYellow, fontWeight: FontWeight.w900, fontSize: 26)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFF00838F),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Off with HEMAT3K', style: TextStyle(color: Colors.white, fontSize: 10)),
                const Text('3K',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 26)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
