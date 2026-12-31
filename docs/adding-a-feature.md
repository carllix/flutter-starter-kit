# Adding a feature

This example loads a list of products. Imports are omitted.

```
lib/features/products/
  products_providers.dart
  data/
    product_dto.dart
    products_api.dart
    products_repository_impl.dart
  domain/
    product.dart
    products_repository.dart
  presentation/
    product_list_screen.dart
    product_list_view_model.dart
```

**1. Define the model and the repository contract**

```dart
// domain/product.dart
class Product {
  const new({required this.id, required this.name});

  final String id;
  final String name;
}
```

```dart
// domain/products_repository.dart
abstract interface class ProductsRepository {
  Future<List<Product>> getAll();
}
```

**2. Load the data**

```dart
// data/product_dto.dart
part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
abstract class ProductDto with _$ProductDto {
  const factory({required String id, required String name}) = _ProductDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$ProductDtoFromJson(json);

  Product toDomain() => Product(id: id, name: name);
}
```

```dart
// data/products_api.dart
class ProductsApi {
  const new(this._dio);

  final Dio _dio;

  Future<List<ProductDto>> getAll() async {
    final response = await _dio.get<List<dynamic>>('/products');
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(ProductDto.fromJson)
        .toList();
  }
}
```

```dart
// data/products_repository_impl.dart
class ProductsRepositoryImpl implements ProductsRepository {
  const new(this._api);

  final ProductsApi _api;

  @override
  Future<List<Product>> getAll() async {
    try {
      final products = await _api.getAll();
      return products.map((product) => product.toDomain()).toList();
    } on DioException catch (e) {
      throw e.toAppException();
    }
  }
}
```

**3. Connect the dependencies**

```dart
// products_providers.dart
part 'products_providers.g.dart';

@riverpod
ProductsRepository productsRepository(Ref ref) =>
    ProductsRepositoryImpl(ProductsApi(ref.watch(dioProvider)));
```

**4. Build the screen**

```dart
// presentation/product_list_view_model.dart
part 'product_list_view_model.g.dart';

@riverpod
class ProductListViewModel extends _$ProductListViewModel {
  @override
  Future<List<Product>> build() =>
      ref.watch(productsRepositoryProvider).getAll();
}
```

```dart
// presentation/product_list_screen.dart
class ProductListScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListViewModelProvider);

    return Scaffold(
      body: products.when(
        data: (items) => ListView(
          children: [
            for (final item in items) ListTile(title: Text(item.name)),
          ],
        ),
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(productListViewModelProvider),
        ),
      ),
    );
  }
}
```

**5. Register the route**

Add the path to `lib/core/router/app_routes.dart` and the `GoRoute` to `lib/app/router/app_router.dart`, then run code generation.
