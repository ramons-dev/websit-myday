import 'package:flutter/foundation.dart';

/// Ganti saat build:  flutter build apk --dart-define=API_URL=https://myday-api.onrender.com
/// 10.0.2.2 = localhost komputer jika dijalankan di Android Emulator.
const String apiBaseUrl =
    String.fromEnvironment(
  'API_URL',
  defaultValue: kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000',
);

/// Zona waktu untuk statistik di server.
const String appTimeZone = 'Asia/Jakarta';
