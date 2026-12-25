import '../../../../shared/widget/policy_sheet_content.dart';

/// Static privacy content for the Privacy Policy page.
const List<PolicySection> privacyPolicySections = [
  PolicySection(
    heading: 'About this app',
    body: 'This is an unofficial learning project. It is not affiliated with, endorsed by or '
        'connected to MRT Jakarta or any other train operator.',
  ),
  PolicySection(
    heading: 'In the demo',
    body: 'Everything is sample data kept in the memory of your browser tab and gone when you '
        'reload. The demo has no backend, asks for no personal data and has no analytics.',
  ),
  PolicySection(
    heading: 'With a backend',
    body: 'If you run the app against your own backend, your name, phone number, email and a hashed '
        'PIN are stored in the database of that backend.',
  ),
];
