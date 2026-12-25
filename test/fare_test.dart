import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/shared/models/mrt_station.dart';

void main() {
  test('one-way fare is Rp 1.000 per hop with a Rp 3.000 minimum for one hop', () {
    expect(computePrice(kMrtStations[0], kMrtStations[1]), 3000);
    expect(computePrice(kMrtStations[0], kMrtStations[10]), 10000);
    expect(computePrice(kMrtStations[10], kMrtStations[0]), 10000);
  });

  test('round-trip doubles the ticket and protection is charged per passenger', () {
    const fare = FareBreakdown(
      oneWayPrice: 8000,
      passengers: 3,
      isRoundTrip: true,
      hasProtection: true,
    );
    expect(fare.unitPrice, 16000);
    expect(fare.ticketSubtotal, 48000);
    expect(fare.protectionSubtotal, 3000);
    expect(fare.total, 51000);
  });

  test('both station lists have 16 stations with unique ids', () {
    for (final stations in [kApiStations, kDemoStations]) {
      expect(stations.map((s) => s.id).toSet(), hasLength(16));
    }
  });

  test('formats rupiah with dots', () {
    expect(formatRp(500), 'Rp 500');
    expect(formatRp(1250000), 'Rp 1.250.000');
  });
}
