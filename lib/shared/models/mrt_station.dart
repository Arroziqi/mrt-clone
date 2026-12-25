import '../../config/app_config.dart';

/// Model representing a station on the line.
class MrtStation {
  final String id;
  final String name;
  final int basePriceRp; // minimum fare

  const MrtStation({required this.id, required this.name, required this.basePriceRp});
}

/// Stations on the line, south → north.
const List<MrtStation> kMrtStations = AppConfig.demoMode ? kDemoStations : kApiStations;

/// Ids and names seeded by the backend (mrt-clone-mern, `src/seeder.ts`).
const List<MrtStation> kApiStations = [
  MrtStation(id: 'STN-LB', name: 'Lebak Bulus Grab', basePriceRp: 3000),
  MrtStation(id: 'STN-FM', name: 'Fatmawati Indomaret', basePriceRp: 3000),
  MrtStation(id: 'STN-CP', name: 'Cipete Raya', basePriceRp: 3000),
  MrtStation(id: 'STN-HJ', name: 'Haji Nawi', basePriceRp: 3000),
  MrtStation(id: 'STN-BA', name: 'Blok A', basePriceRp: 3000),
  MrtStation(id: 'STN-BL', name: 'Blok M BCA', basePriceRp: 3000),
  MrtStation(id: 'STN-AS', name: 'ASEAN', basePriceRp: 3000),
  MrtStation(id: 'STN-SN', name: 'Senayan Mastercard', basePriceRp: 3000),
  MrtStation(id: 'STN-IS', name: 'Istora Mandiri', basePriceRp: 3000),
  MrtStation(id: 'STN-BN', name: 'Bendungan Hilir', basePriceRp: 3000),
  MrtStation(id: 'STN-ST', name: 'Setiabudi Astra', basePriceRp: 3000),
  MrtStation(id: 'STN-DK', name: 'Dukuh Atas BNI', basePriceRp: 3000),
  MrtStation(id: 'STN-HI', name: 'Bundaran HI Bank Jakarta', basePriceRp: 3000),
  MrtStation(id: 'STN-SR', name: 'Sarinah', basePriceRp: 3000),
  MrtStation(id: 'STN-MN', name: 'Monas', basePriceRp: 3000),
  MrtStation(id: 'STN-HM', name: 'Harmoni', basePriceRp: 3000),
];

/// A fictional line, so the demo never shows made-up times for a real station.
const List<MrtStation> kDemoStations = [
  MrtStation(id: 'LJR-01', name: 'Bukit Kenanga', basePriceRp: 3000),
  MrtStation(id: 'LJR-02', name: 'Taman Angsana', basePriceRp: 3000),
  MrtStation(id: 'LJR-03', name: 'Pasar Teratai', basePriceRp: 3000),
  MrtStation(id: 'LJR-04', name: 'Kampung Seni', basePriceRp: 3000),
  MrtStation(id: 'LJR-05', name: 'Gelora Bahari', basePriceRp: 3000),
  MrtStation(id: 'LJR-06', name: 'Alun-Alun Selatan', basePriceRp: 3000),
  MrtStation(id: 'LJR-07', name: 'Balai Warga', basePriceRp: 3000),
  MrtStation(id: 'LJR-08', name: 'Kebun Cempaka', basePriceRp: 3000),
  MrtStation(id: 'LJR-09', name: 'Persimpangan Raya', basePriceRp: 3000),
  MrtStation(id: 'LJR-10', name: 'Menara Air', basePriceRp: 3000),
  MrtStation(id: 'LJR-11', name: 'Kota Tengah', basePriceRp: 3000),
  MrtStation(id: 'LJR-12', name: 'Museum Layar', basePriceRp: 3000),
  MrtStation(id: 'LJR-13', name: 'Pasar Lentera', basePriceRp: 3000),
  MrtStation(id: 'LJR-14', name: 'Dermaga Timur', basePriceRp: 3000),
  MrtStation(id: 'LJR-15', name: 'Teluk Mutiara', basePriceRp: 3000),
  MrtStation(id: 'LJR-16', name: 'Pelabuhan Utara', basePriceRp: 3000),
];

/// The station the app opens on. A fixed sample: the app does not read location.
final MrtStation kDefaultStation = kMrtStations[6];

/// The station with [id], if it is on the line.
MrtStation? stationById(String id) => kMrtStations.where((s) => s.id == id).firstOrNull;

/// Fare for a number of station hops (Rp 1.000 per hop, min Rp 3.000).
int fareForHops(int hops) => hops <= 1 ? 3000 : hops * 1000;

/// Compute the one-way fare for one passenger between two stations.
int computePrice(MrtStation from, MrtStation to) =>
    fareForHops((kMrtStations.indexOf(from) - kMrtStations.indexOf(to)).abs());

/// What the backend will charge for an order, before any voucher.
class FareBreakdown {
  /// Travel protection, per passenger.
  static const protectionPrice = 1000;

  final int oneWayPrice;
  final int passengers;
  final bool isRoundTrip;
  final bool hasProtection;

  const FareBreakdown({
    required this.oneWayPrice,
    required this.passengers,
    required this.isRoundTrip,
    required this.hasProtection,
  });

  int get unitPrice => isRoundTrip ? oneWayPrice * 2 : oneWayPrice;
  int get ticketSubtotal => unitPrice * passengers;
  int get protectionSubtotal => hasProtection ? protectionPrice * passengers : 0;
  int get total => ticketSubtotal + protectionSubtotal;
}

/// Format an int as "Rp X.000"
String formatRp(int amount) {
  final s = amount.toString();
  final buf = StringBuffer('Rp ');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}
