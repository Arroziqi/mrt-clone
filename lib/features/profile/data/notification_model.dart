import 'package:equatable/equatable.dart';

enum NotificationCategory { all, promo, info }

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final NotificationCategory category;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.category,
    this.isRead = false,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        category: category,
        isRead: isRead ?? this.isRead,
      );

  @override
  List<Object> get props => [id, title, body, createdAt, category, isRead];
}

/// Sample data for the notification list; the backend does not send these yet.
final List<NotificationModel> kSeedNotifications = [
  NotificationModel(
    id: '1',
    title: 'Half-price trips',
    body: 'Use voucher DISKON50 at checkout for 50% off, up to Rp 5.000.',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    category: NotificationCategory.promo,
    isRead: false,
  ),
  NotificationModel(
    id: '2',
    title: 'Platform change at Pasar Lentera',
    body: 'Trains use platform 2 this Saturday. Please allow extra travel time.',
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    category: NotificationCategory.info,
    isRead: false,
  ),
  NotificationModel(
    id: '3',
    title: 'New timetable',
    body: 'Trains now run every 5 minutes at rush hour. Check the schedule for details.',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    category: NotificationCategory.info,
    isRead: true,
  ),
  NotificationModel(
    id: '4',
    title: 'Save on longer rides',
    body: 'Voucher HEMAT3K takes Rp 3.000 off orders from Rp 5.000.',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    category: NotificationCategory.promo,
    isRead: true,
  ),
  NotificationModel(
    id: '5',
    title: 'Scheduled Maintenance Notice',
    body: 'Routine maintenance runs from 00:00 to 04:00 this Sunday.',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    category: NotificationCategory.info,
    isRead: true,
  ),
  NotificationModel(
    id: '6',
    title: 'Weekend feeder bus',
    body: 'Free feeder buses run from Kota Tengah all weekend.',
    createdAt: DateTime.now().subtract(const Duration(days: 4)),
    category: NotificationCategory.promo,
    isRead: true,
  ),
];
