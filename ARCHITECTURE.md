# Template Flutter: Library dan Struktur Project

Panduan untuk app Flutter skala menengah ke atas. Pendekatannya feature-first, dengan layer data, domain, dan presentation.

## Library

| Kebutuhan | Library |
|---|---|
| State management + DI | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| Navigasi | `go_router` |
| Networking | `dio` |
| Model immutable + JSON | `freezed`, `json_serializable` |
| Token/data sensitif | `flutter_secure_storage` |
| Setting sederhana | `shared_preferences` |
| Multi bahasa | `flutter_localizations`, `intl` |
| Lint | `flutter_lints` |
| Test | `flutter_test`, `mocktail`, `integration_test` |

Tambahkan hanya kalau dibutuhkan:

| Kebutuhan | Library |
|---|---|
| Database lokal/offline | `drift`, `drift_flutter`, `drift_dev` |
| Crash reporting | `sentry_flutter` atau `firebase_crashlytics` |
| Lint lebih ketat | `very_good_analysis` (pengganti `flutter_lints`) |

GetX dan GetIt tidak dipakai. Navigasi ditangani `go_router`, sedangkan DI ditangani Riverpod.

### Instalasi

```bash
flutter pub add flutter_riverpod riverpod_annotation go_router dio \
  freezed_annotation json_annotation flutter_secure_storage shared_preferences

flutter pub add flutter_localizations --sdk=flutter
flutter pub add intl

flutter pub add dev:build_runner dev:riverpod_generator dev:freezed \
  dev:json_serializable dev:mocktail
flutter pub add 'dev:integration_test:{"sdk":"flutter"}'
```

`flutter_test` dan `flutter_lints` sudah ada di project hasil `flutter create`.

## Struktur folder

```
lib/
  main_dev.dart
  main_staging.dart
  main_production.dart
  bootstrap.dart              # inisialisasi + ProviderScope
  app.dart                    # MaterialApp.router
  core/
    config/                   # environment, base URL
    error/                    # AppException
    network/                  # Dio provider, interceptor
    router/                   # GoRouter, redirect auth
    storage/                  # secure storage, preferences
    theme/
  shared/
    widgets/                  # widget generik lintas fitur
    extensions/
  l10n/                       # file .arb
  features/
    auth/
      data/
        auth_api.dart
        auth_repository_impl.dart
        dto/                  # DTO + mapper toDomain()
      domain/
        auth_repository.dart  # kontrak abstract
        user.dart
      presentation/
        login_screen.dart
        login_controller.dart
        widgets/
test/                         # mengikuti struktur lib/
integration_test/
```

## Alur data

```
Screen -> Controller -> Repository -> Api / Database
```

| Bagian | Tanggung jawab |
|---|---|
| Screen | Menampilkan state dan meneruskan aksi user |
| Controller | Mengelola state layar dan memanggil repository |
| Repository | Mengambil data, mengubah DTO ke domain model, menyeragamkan error |
| Api | Memanggil endpoint dan mengembalikan DTO |

## Aturan

1. **Use case opsional.** Buat hanya kalau logic menggabungkan beberapa repository atau dipakai di beberapa tempat.
2. **DTO tidak sampai ke UI.** Repository selalu mengembalikan domain model.
3. **Domain tidak bergantung pada Dio, database, atau widget.**
4. **Error diseragamkan di repository.** `DioException` diubah menjadi `AppException`.
5. **Fitur tidak mengimpor `presentation/` milik fitur lain.** Widget yang dipakai bersama pindah ke `shared/`.
6. **Hindari base widget.** Pakai `ConsumerWidget` dan `AsyncValue`. Kalau tampilan loading/error berulang, buat satu widget kecil di `shared/widgets/`.
7. **Cek login terpusat** di `redirect` milik `go_router`.
8. **Token disimpan di secure storage**, bukan `shared_preferences`.
9. **Jangan menyimpan secret di app.** Nilai dari `--dart-define` tetap bisa diekstrak dari APK/IPA.

## Contoh kode

Potongan berikut menunjukkan polanya. Import dan beberapa class pendukung tidak ditulis.

### DTO dan mapper

```dart
@freezed
abstract class UserDto with _$UserDto {
  const UserDto._();

  const factory UserDto({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  User toDomain() => User(id: id, name: fullName);
}
```

### Repository

```dart
abstract interface class AuthRepository {
  Future<User> login(String username, String password);
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api);

  final AuthApi _api;

  @override
  Future<User> login(String username, String password) async {
    try {
      final dto = await _api.login(username, password);
      return dto.toDomain();
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }
}

@riverpod
AuthRepository authRepository(Ref ref) =>
    AuthRepositoryImpl(ref.watch(authApiProvider));
```

### Controller

```dart
@riverpod
class LoginController extends _$LoginController {
  @override
  FutureOr<User?> build() => null;

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).login(username, password),
    );
    if (!ref.mounted) return;
    state = result;
  }
}
```

### Screen

```dart
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loginControllerProvider);

    ref.listen(loginControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error.toString())),
        );
      }
    });

    return Scaffold(
      body: LoginForm(
        isLoading: state.isLoading,
        onSubmit: ref.read(loginControllerProvider.notifier).login,
      ),
    );
  }
}
```

## Environment

Gunakan tiga flavor: `dev`, `staging`, dan `production`. Flavor perlu dikonfigurasi juga di sisi Android dan iOS. Config per environment dikirim lewat file JSON:

```bash
flutter run --flavor dev -t lib/main_dev.dart \
  --dart-define-from-file=config/dev.json
```

```dart
const baseUrl = String.fromEnvironment('BASE_URL');
```

## Testing

| Target | Jenis test | Yang di-mock |
|---|---|---|
| Mapper | Unit | Tidak ada |
| Repository | Unit | Api/database |
| Controller | Unit dengan `ProviderContainer` | Repository, lewat `overrides` |
| Screen penting | Widget | Repository, lewat `overrides` |
| Alur utama, misalnya login | Integration | Sesuai kebutuhan |

## CI minimal

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Urutan pengerjaan

- [ ] Buat project, pasang library, dan atur lint
- [ ] Siapkan flavor dan config per environment
- [ ] Buat `core/`: Dio, `AppException`, storage, theme, router
- [ ] Buat fitur auth: login, simpan token, refresh token, logout, redirect
- [ ] Tulis test untuk auth sebagai contoh fitur lain
- [ ] Pasang CI
- [ ] Tulis README berisi cara menjalankan project dan menambah fitur

Fitur auth menjadi acuan. Fitur baru mengikuti struktur dan pola yang sama.
