import '../shared/models/mrt_station.dart';
import 'demo_backend.dart';

/// (start hour, end hour, minutes between trains), as in the backend's seeder.
const _weekday = [(5, 6, 10), (6, 9, 5), (9, 16, 10), (16, 19, 5), (19, 22, 10), (22, 24, 15)];
const _weekend = [(5, 6, 12), (6, 9, 10), (9, 16, 10), (16, 19, 10), (19, 22, 12), (22, 24, 15)];

const _minutesPerHop = 2;
const _upcomingCount = 6;
const _minutesPerDay = 24 * 60;

/// `GET /schedules/:stationId` — next trains in both directions at [now],
/// computed in Jakarta time (UTC+7) like the backend does.
Map<String, dynamic> demoStationSchedule(String stationId, DateTime now) {
  final index = kDemoStations.indexWhere((s) => s.id == stationId);
  if (index < 0) throw const DemoApiError(404, 'Station not found');

  final local = now.toUtc().add(const Duration(hours: 7));
  final minute = local.hour * 60 + local.minute;
  final isWeekend = local.weekday >= DateTime.saturday;
  final last = kDemoStations.length - 1;

  Map<String, dynamic> direction(MrtStation terminus, int hopsFromStart) {
    final departures = [
      for (final (start, end, interval) in isWeekend ? _weekend : _weekday)
        for (var m = start * 60; m < end * 60; m += interval)
          if (m + hopsFromStart * _minutesPerHop < _minutesPerDay) m + hopsFromStart * _minutesPerHop,
    ].where((m) => m >= minute).take(_upcomingCount + 1).map(_clock).toList();
    return {
      'direction': 'To ${terminus.name}',
      'nextDeparture': departures.firstOrNull ?? 'Service ended',
      'upcoming': departures.skip(1).toList(),
    };
  }

  return {
    'station': {'stationId': stationId, 'name': kDemoStations[index].name},
    'dayType': isWeekend ? 'weekend' : 'weekday',
    'serverTime': _clock(minute),
    if (index < last) 'northbound': direction(kDemoStations.last, index),
    if (index > 0) 'southbound': direction(kDemoStations.first, last - index),
  };
}

String _clock(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
