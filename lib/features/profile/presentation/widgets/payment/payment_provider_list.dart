import 'package:flutter/material.dart';
import '../../../../../config/theme/app_colors.dart';
import 'payment_provider_tile.dart';

/// Static list of e-wallet providers.
const _eWalletProviders = [
  PaymentProvider(name: 'Wallet A', iconColor: AppColors.inkSoft, iconLetter: 'A'),
  PaymentProvider(name: 'Wallet B', iconColor: Color(0xFF0077B6), iconLetter: 'B'),
  PaymentProvider(name: 'Pay Later', iconColor: Color(0xFF00897B), iconLetter: 'P'),
  PaymentProvider(name: 'Wallet C', iconColor: Color(0xFF00ACC1), iconLetter: 'C'),
  PaymentProvider(name: 'Wallet D', iconColor: Color(0xFFE53935), iconLetter: 'D'),
];

/// Static list of bank / credit card providers.
const _bankProviders = [
  PaymentProvider(name: 'Bank A Virtual Account', iconColor: AppColors.inkSoft, iconLetter: 'A'),
  PaymentProvider(name: 'Bank B Virtual Account', iconColor: Color(0xFF00796B), iconLetter: 'B'),
  PaymentProvider(name: 'Bank C Virtual Account', iconColor: Color(0xFFFF8F00), iconLetter: 'C'),
];

/// Renders the correct list of payment providers based on [tabIndex].
/// 0 = E-wallet/Paylater, 1 = Bank/Credit Card
class PaymentProviderList extends StatelessWidget {
  final int tabIndex;

  const PaymentProviderList({super.key, required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    final providers = tabIndex == 0 ? _eWalletProviders : _bankProviders;
    return Column(
      children: providers
          .map((p) => PaymentProviderTile(provider: p))
          .toList(),
    );
  }
}
