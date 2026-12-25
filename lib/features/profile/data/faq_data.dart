/// Static FAQ data for the app.
library;

/// Each [FaqCategory] has a display [label] and a list of [FaqItem]s.


class FaqItem {
  final String question;
  final String answer;
  const FaqItem({required this.question, required this.answer});
}

class FaqCategory {
  final String label;
  final List<FaqItem> items;
  const FaqCategory({required this.label, required this.items});
}

const List<FaqCategory> faqCategories = [
  FaqCategory(
    label: 'General',
    items: [
      FaqItem(
        question: 'Is this an official train operator app?',
        answer: 'No. It is an unofficial learning project and is not affiliated with MRT Jakarta or any other operator. Its tickets are not valid for travel.',
      ),
      FaqItem(
        question: 'Which stations can I choose?',
        answer: 'There are 16 stations on one line. Open Schedule to see the next trains in both directions.',
      ),
    ],
  ),
  FaqCategory(
    label: 'Tickets',
    items: [
      FaqItem(
        question: 'How do I buy a ticket?',
        answer: 'Choose the two stations on the home page, set the passengers, add a voucher if you have one, then pay.',
      ),
      FaqItem(
        question: 'How is the fare calculated?',
        answer: 'Rp 1.000 per station, with a minimum of Rp 3.000. A round-trip costs twice as much, and travel protection adds Rp 1.000 per passenger.',
      ),
      FaqItem(
        question: 'How long is a ticket valid?',
        answer: 'For 24 hours after payment.',
      ),
      FaqItem(
        question: 'What do the ticket statuses mean?',
        answer: '"Active" is ready to use, "Used" has been used, and "Expired" is past its validity or was never paid.',
      ),
      FaqItem(
        question: 'Where are the tickets I bought?',
        answer: 'In the Ticket tab. Past orders are under History.',
      ),
      FaqItem(
        question: 'Can I change the destination?',
        answer: 'Not after payment. Buy a new ticket instead.',
      ),
    ],
  ),
  FaqCategory(
    label: 'Payment',
    items: [
      FaqItem(
        question: 'How does payment work?',
        answer: 'The app opens an invoice and waits for the result. In the demo the invoice is simulated and no money moves.',
      ),
      FaqItem(
        question: 'What happens if I leave before paying?',
        answer: 'The order stays under Pending Payment in the Ticket tab until it is paid or expires.',
      ),
    ],
  ),
];
