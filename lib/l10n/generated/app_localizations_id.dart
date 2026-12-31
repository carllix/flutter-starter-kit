// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get homeTitle => 'Beranda';

  @override
  String get retry => 'Coba lagi';

  @override
  String get errorOffline =>
      'Tidak ada koneksi internet. Periksa jaringan, lalu coba lagi.';

  @override
  String get errorTimeout =>
      'Server terlalu lama merespons. Coba lagi sebentar lagi.';

  @override
  String get errorUnauthorized =>
      'Kamu tidak punya akses. Silakan masuk kembali.';

  @override
  String get errorServer => 'Terjadi gangguan di server. Coba lagi nanti.';

  @override
  String get errorUnknown => 'Terjadi kesalahan. Coba lagi.';
}
