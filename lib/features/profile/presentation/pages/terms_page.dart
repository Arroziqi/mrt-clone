import 'package:flutter/material.dart';
import '../../../../shared/widget/policy_sheet_content.dart';

/// Terms and Conditions static content (reuses same structure as Privacy Policy).
const List<PolicySection> _termsSections = [
  PolicySection(
    heading: 'Learning project',
    body: 'This app was built to practise Flutter and BLoC. It is not a commercial product and is '
        'not affiliated with MRT Jakarta or any other train operator.',
  ),
  PolicySection(
    heading: 'Tickets are samples',
    body: 'Tickets, fares, schedules and vouchers are examples. They are not valid for travel and '
        'must not be used to plan a trip.',
  ),
  PolicySection(
    heading: 'Payments',
    body: 'Payments in the demo are simulated. Never enter a real PIN, card or account number.',
  ),
];

/// Terms and Conditions — presented as a modal bottom sheet.
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => PolicySheetContent(
        title: 'Terms and Conditions',
        sections: _termsSections,
      ),
    );
  }
}
