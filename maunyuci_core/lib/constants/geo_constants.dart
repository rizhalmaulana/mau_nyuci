/// Konstanta layanan peta/geocoding pihak ketiga.
///
/// Catatan keamanan: API key LocationIQ saat ini tertanam di source (sama
/// seperti sebelumnya di app customer/store). Idealnya dipindah ke
/// `--dart-define` atau konfigurasi build.
class GeoConstants {
  GeoConstants._();

  static const String locationIqBaseUrl = 'https://us1.locationiq.com/v1';
  static const String locationIqApiKey = 'pk.ec69b070d8e0ca24dd6cf88f750ceede';

  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmUserAgentPackageName = 'com.beyondtalent.maunyuci';
}
