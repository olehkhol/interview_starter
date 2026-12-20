# Кодлаб для живого інтерв'ю: пошук товарів

Застосунок: пошук товарів з пагінацією, станами loading / empty / error і екраном деталей.
Стек: layer-first, BLoC, Freezed, get_it, go_router, dio. API: `https://dummyjson.com` (без ключа).

## Як тренуватись

| Коли | Як | Мета |
|---|---|---|
| День 1, перший прохід | читати і набирати руками, не копіювати | зрозуміти кожен рядок |
| День 1, другий прохід | відкривати лише заголовки і "Скажи вголос", код підглядати після своєї спроби | запам'ятати порядок |
| День 2, перший прохід | тільки крок 1 (вимоги), таймер 60 хвилин, код закритий | знайти, де застрягаєте |
| День 2, другий прохід | те саме, все говорити вголос англійською, записати себе | звучати впевнено |

Таймбокс під співбесіду на 60 хвилин: вимоги 4, domain 5, data 10, DI 2, SearchBloc 16,
BlocObserver 1, екран пошуку 10, тести і запуск 6. Разом 54, 6 хвилин у запасі.
Деталі (10 хвилин) робіть лише тоді, коли лишився час. Цифри - ціль, перевірте їх таймером.

Якщо час закінчується, ріжте в такому порядку: екран деталей, тести понад два, retry сторінки.
Debounce зі скасуванням і захист від застарілої сторінки залишайте. Вголос скажіть, що вирізали.

## Крок 0. Підготовка

```sh
mkdir -p ~/practice
d=~/practice/codelab_$(date +%F_%H%M)
git clone -b main ~/Projects/Flutter/interview_starter $d
cd $d
flutter pub get
```

`git clone -b main` бере чистий шаблон, навіть якщо в `interview_starter` зараз відкрита вітка з
готовим кодом.

Весь час тримайте в окремому терміналі, з папки проєкту, цю команду (вона перегенеровує
`*.freezed.dart` і `*.g.dart` після кожного збереження):

```sh
dart run build_runner watch
```

Застосунок запускайте в другому терміналі, теж із папки проєкту:

```sh
flutter run --dart-define=BASE_URL=https://dummyjson.com
```

Відкрийте папку в Android Studio і перевірте, що `blocf` у новому `.dart` файлі пропонує темплейт.

Для release-збірки Android додайте в `android/app/src/main/AndroidManifest.xml` дозвіл
`<uses-permission android:name="android.permission.INTERNET"/>` (debug працює і без цього).

## Крок 1. Вимоги і запитання (4 хв)

Умова:

1. Користувач вводить назву, застосунок шукає з затримкою 300 мс.
2. Результати по 20, наступна сторінка довантажується біля кінця списку.
3. Видно стани: ще нічого не шукали, завантаження, порожньо, помилка з Retry.
4. Тап по товару відкриває деталі. Back повертає той самий запит, список і позицію скролу.

API:

```
GET /products/search?q=phone&limit=20&skip=0   ->  {products: [...], total, skip, limit}
GET /products/{id}                             ->  {id, title, description, price, thumbnail, ...}
```

Спочатку запитайте, потім пишіть:

- Яка пагінація: offset чи cursor? (тут `skip` / `limit` / `total`)
- Що показувати при порожньому запиті?
- Чи потрібен офлайн або кеш?
- Помилка наступної сторінки стирає список чи показується під ним?
- Чи потрібен deep link на деталі?

**Скажи вголос:** "Спершу уточню вимоги, потім піду від domain до UI: так контракт готовий раніше за реалізацію."

**Say aloud:** "Let me clarify the requirements first. Then I will go from the domain layer up to the UI, so the contract exists before the implementation."

## Крок 2. Domain (5 хв)

Domain не знає ні про JSON, ні про Dio, ні про Flutter. Темплейт: `fclass`.
`fclass` підставляє поле `id`, допишіть решту.

### Звідки поля `Product`

Джерело контракту - документація API, https://dummyjson.com/docs/products , і жива відповідь.
На інтерв'ю спершу подивіться на відповідь, потім пишіть клас:

```sh
curl -s 'https://dummyjson.com/products/search?q=phone&limit=1&skip=0'
curl -s 'https://dummyjson.com/products/1'
```

Скорочена відповідь пошуку (перевірено 2026-12-13):

```json
{
  "products": [
    {
      "id": 101,
      "title": "Apple AirPods Max Silver",
      "description": "The Apple AirPods Max in Silver are premium over-ear headphones ...",
      "category": "mobile-accessories",
      "price": 549.99,
      "rating": 3.47,
      "stock": 59,
      "thumbnail": "https://cdn.dummyjson.com/product-images/mobile-accessories/apple-airpods-max-silver/thumbnail.webp"
    }
  ],
  "total": 23,
  "skip": 0,
  "limit": 1
}
```

`GET /products/{id}` повертає такий самий об'єкт товару без обгортки `products`.

API віддає набагато більше полів (`brand`, `sku`, `reviews`, `images` та інші). У `Product` беремо
лише те, що показує застосунок:

| Поле | Тип | Навіщо |
|---|---|---|
| `id` | `int` | перехід на деталі, `fetchById` |
| `title` | `String` | список і деталі |
| `description` | `String` | деталі |
| `price` | `double` | список і деталі |
| `thumbnail` | `String` (URL) | картинка в списку і деталях |

`ProductPage.total` - це `total` з відповіді: за ним видно, чи є наступна сторінка. `skip` і
`limit` у domain не повертаємо, бо клієнт сам їх передав.

**Скажи вголос:** "Поля беру з реальної відповіді API, і лише ті, що потрібні екранам. Решту JSON ігнорую, додати поле потім дешево."

**Say aloud:** "I take the fields from the real API response, and only the ones the screens need. The rest of the JSON is ignored, and adding a field later is cheap."

`lib/domain/entities/product.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String title,
    required String description,
    required double price,
    required String thumbnail,
  }) = _Product;
}
```

`lib/domain/entities/product_page.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import 'product.dart';

part 'product_page.freezed.dart';

@freezed
abstract class ProductPage with _$ProductPage {
  const factory ProductPage({
    required List<Product> items,
    required int total,
  }) = _ProductPage;
}
```

`lib/domain/repositories/product_repository.dart`

```dart
import '../entities/product.dart';
import '../entities/product_page.dart';

abstract interface class ProductRepository {
  Future<ProductPage> search({
    required String query,
    required int skip,
    required int limit,
  });

  Future<Product> fetchById(int id);
}
```

**Скажи вголос:** "Use case тут нічого б не додав, він лише перекидав би виклик у репозиторій, тому BLoC залежить від контракту напряму. Додам, коли з'явиться бізнес-логіка."

**Say aloud:** "A use case would only forward the call here, so the BLoC depends on the repository contract. I would add one when there is real business logic."

## Крок 3. Data (10 хв)

Модель повторює JSON і вміє стати entity. Темплейт: `fdata`.
Datasource тільки робить запит. Репозиторій перетворює відповідь і помилки.

Почніть з контракту моделей.

`lib/data/models/data_model.dart`

```dart
abstract interface class DataModel<E> {
  E toEntity();
}
```

`lib/data/models/product_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/product.dart';
import 'data_model.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
abstract class ProductModel with _$ProductModel implements DataModel<Product> {
  const ProductModel._();

  const factory ProductModel({
    required int id,
    required String title,
    required String description,
    required double price,
    required String thumbnail,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  @override
  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    price: price,
    thumbnail: thumbnail,
  );
}
```

`lib/data/models/product_page_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/product_page.dart';
import 'data_model.dart';
import 'product_model.dart';

part 'product_page_model.freezed.dart';
part 'product_page_model.g.dart';

@freezed
abstract class ProductPageModel with _$ProductPageModel
    implements DataModel<ProductPage> {
  const ProductPageModel._();

  const factory ProductPageModel({
    required List<ProductModel> products,
    required int total,
  }) = _ProductPageModel;

  factory ProductPageModel.fromJson(Map<String, dynamic> json) =>
      _$ProductPageModelFromJson(json);

  @override
  ProductPage toEntity() => ProductPage(
    items: products.map((product) => product.toEntity()).toList(),
    total: total,
  );
}
```

`lib/data/datasources/product_remote_data_source.dart`

```dart
import 'package:dio/dio.dart';

import '../models/product_model.dart';
import '../models/product_page_model.dart';

class ProductRemoteDataSource(final Dio _dio) {
  Future<ProductPageModel> search({
    required String query,
    required int skip,
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products/search',
      queryParameters: {'q': query, 'skip': skip, 'limit': limit},
    );
    return ProductPageModel.fromJson(response.data!);
  }

  Future<ProductModel> fetchById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');
    return ProductModel.fromJson(response.data!);
  }
}
```

`lib/data/repositories/product_repository_impl.dart`

```dart
import 'dart:developer';

import 'package:dio/dio.dart';

import '../../core/error/failure.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/data_model.dart';

class ProductRepositoryImpl(final ProductRemoteDataSource _remote)
    implements ProductRepository {
  @override
  Future<ProductPage> search({
    required String query,
    required int skip,
    required int limit,
  }) => _guard(() => _remote.search(query: query, skip: skip, limit: limit));

  @override
  Future<Product> fetchById(int id) => _guard(() => _remote.fetchById(id));

  Future<E> _guard<E>(Future<DataModel<E>> Function() request) async {
    try {
      final model = await request();
      return model.toEntity();
    } on DioException catch (error, stackTrace) {
      _fail(_failureOf(error), error, stackTrace);
    } catch (error, stackTrace) {
      _fail(const ServerFailure(), error, stackTrace);
    }
  }

  Failure _failureOf(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => const NetworkFailure(),
    _ => const ServerFailure(),
  };

  Never _fail(Failure failure, Object error, StackTrace stackTrace) {
    log(
      '$failure',
      name: 'ProductRepository',
      error: error,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(failure, stackTrace);
  }
}
```

**Скажи вголос:** "Моделі реалізують `DataModel`, тому `toEntity()` викликається в одному місці, в `_guard`. Метод репозиторію не може випадково викликати сам себе: типи не зійдуться."

**Say aloud:** "The models implement DataModel, so toEntity() is called in one place, in the guard. A repository method cannot call itself by mistake, because the types do not match."

**Скажи вголос:** "Другий `catch` ловить зламаний JSON: `fromJson` кидає `TypeError`, а не `DioException`. Оригінальну помилку пишу в лог і зберігаю stack trace."

**Say aloud:** "The second catch handles a broken JSON, because fromJson throws a TypeError, not a DioException. I log the original error and keep the stack trace."

**Скажи вголос:** "Вище репозиторію ніхто не бачить `DioException`. Якщо поміняю HTTP клієнт, BLoC не зміниться."

**Say aloud:** "Nothing above the repository sees a DioException. If I swap the HTTP client, the BLoC stays the same."

Перевірка: `build_runner` створив `*.freezed.dart` і `*.g.dart`, `flutter analyze` чистий.

Пастка: `await request()` всередині `try` обов'язковий. Без `await` помилка пролетить повз `catch`.

Перевірте запобіжник: приберіть `_remote.` перед `search`, і аналізатор покаже помилку типів.

## Крок 4. DI (2 хв)

Реєструємо під типом контракту: `<ProductRepository>`.

`lib/core/di/injector.dart`

```dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

/// Register in layer order: core, data sources, repositories, use cases, BLoCs.
void setupDependencies() {
  getIt
    ..registerLazySingleton<Dio>(createDio)
    ..registerLazySingleton(() => ProductRemoteDataSource(getIt()))
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(getIt()),
    );
}
```

**Скажи вголос:** "Репозиторій це singleton, бо він без стану. BLoC буде factory: новий на кожен екран, і `BlocProvider` його закриє."

**Say aloud:** "The repository is a lazy singleton because it is stateless. BLoCs are factories: a new one per screen, closed by BlocProvider."

## Крок 5. SearchBloc (16 хв)

Найважливіша частина інтерв'ю. Спочатку намалюйте стани:

```
initial -> loading -> loaded | empty | failure
loaded  -> loaded(isLoadingMore) -> loaded(more items | pageError)
failure -> loading (retry)
```

Темплейти: `blocf` у `search_bloc.dart`, `blocev` у `search_event.dart`, `blocst` у `search_state.dart`
(файли в `lib/presentation/blocs/search/`). Потім замініть вміст на цей.

`lib/presentation/blocs/search/search_event.dart`

```dart
part of 'search_bloc.dart';

@freezed
sealed class SearchEvent with _$SearchEvent {
  const factory SearchEvent.queryChanged(String query) = SearchQueryChanged;
  const factory SearchEvent.nextPageRequested() = SearchNextPageRequested;
  const factory SearchEvent.retryRequested() = SearchRetryRequested;
}
```

`lib/presentation/blocs/search/search_state.dart`

```dart
part of 'search_bloc.dart';

@freezed
sealed class SearchState with _$SearchState {
  const factory SearchState.initial() = SearchInitial;
  const factory SearchState.loading() = SearchLoading;
  const factory SearchState.empty() = SearchEmpty;
  const factory SearchState.failure(String message) = SearchError;
  const factory SearchState.loaded({
    required List<Product> items,
    required int total,
    @Default(false) bool isLoadingMore,
    String? pageError,
  }) = SearchLoaded;
}
```

`lib/presentation/blocs/search/search_bloc.dart`

```dart
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/error/failure.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/repositories/product_repository.dart';

part 'search_bloc.freezed.dart';
part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(
    this._repository, {
    this.debounce = const Duration(milliseconds: 300),
    this.pageSize = 20,
  }) : super(const SearchState.initial()) {
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: (events, mapper) => restartable<SearchQueryChanged>()(
        events.distinct((a, b) => a.query.trim() == b.query.trim()),
        mapper,
      ),
    );
    on<SearchNextPageRequested>(_onNextPage, transformer: droppable());
    on<SearchRetryRequested>(_onRetry, transformer: droppable());
  }

  final ProductRepository _repository;
  final Duration debounce;
  final int pageSize;

  String _query = '';

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    _query = event.query.trim();
    if (_query.isEmpty) {
      emit(const SearchState.initial());
      return;
    }
    await Future<void>.delayed(debounce);
    if (emit.isDone) return;
    await _loadFirstPage(emit);
  }

  Future<void> _onRetry(
    SearchRetryRequested event,
    Emitter<SearchState> emit,
  ) async {
    if (state is! SearchError) return;
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<SearchState> emit) async {
    final query = _query;
    emit(const SearchState.loading());
    try {
      final page = await _repository.search(
        query: query,
        skip: 0,
        limit: pageSize,
      );
      if (emit.isDone || query != _query) return;
      emit(
        page.items.isEmpty
            ? const SearchState.empty()
            : SearchState.loaded(items: page.items, total: page.total),
      );
    } on Failure catch (e) {
      if (emit.isDone || query != _query) return;
      emit(SearchState.failure(e.message));
    }
  }

  Future<void> _onNextPage(
    SearchNextPageRequested event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchLoaded || current.items.length >= current.total) {
      return;
    }
    final query = _query;
    emit(current.copyWith(isLoadingMore: true, pageError: null));
    try {
      final page = await _repository.search(
        query: query,
        skip: current.items.length,
        limit: pageSize,
      );
      if (query != _query) return;
      emit(
        SearchState.loaded(
          items: [...current.items, ...page.items],
          total: page.total,
        ),
      );
    } on Failure catch (e) {
      if (query != _query) return;
      emit(current.copyWith(isLoadingMore: false, pageError: e.message));
    }
  }
}
```

`lib/core/di/injector.dart`

```dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../../presentation/blocs/search/search_bloc.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

/// Register in layer order: core, data sources, repositories, use cases, BLoCs.
void setupDependencies() {
  getIt
    ..registerLazySingleton<Dio>(createDio)
    ..registerLazySingleton(() => ProductRemoteDataSource(getIt()))
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(getIt()),
    )
    ..registerFactory(() => SearchBloc(getIt()));
}
```

**Скажи вголос:** "`restartable` для пошуку: новий запит скасовує старий. `droppable` для наступної сторінки: скрол кидає багато подій, а запит має бути один. Окремо перевіряю, що сторінка не від старого запиту."

**Say aloud:** "Search uses restartable, so a new query cancels the old one. Next page uses droppable, because scrolling fires many events. I also drop a page that belongs to an old query."

<details><summary>Чому не switch з трьома окремими станами для пагінації?</summary>

`isLoadingMore` і `pageError` живуть всередині `loaded`, бо список під час довантаження має лишатися на екрані.
</details>

<details><summary>Чому `distinct` перед `restartable`?</summary>

`restartable` скасовує попередній handler на кожну нову подію. Якби дублікат відкидали всередині handler
(`if (query == _query) return`), старий запит уже був би скасований і екран завис би на loading.
</details>

## Крок 5а. BlocObserver (1 хв)

У шаблоні `AppBlocObserver` вже є і підключений у `main.dart`, він логує `onChange` та `onError`.
Додайте лише `onTransition`, щоб у логах була причина зміни стану.

`lib/core/bloc/app_bloc_observer.dart`, всередині класу:

```dart
  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    log('${bloc.runtimeType} ${transition.event}');
  }
```

**Скажи вголос:** "`onChange` показує, що змінилося, а `onTransition` ще й яка подія це спричинила. У `Cubit` подій немає, тому там лише `onChange`."

**Say aloud:** "onChange shows what changed. onTransition also shows which event caused it. A Cubit has no events, so it has only onChange."

## Крок 6. Екран пошуку (10 хв)

Темплейт `blocpage` дає каркас `SearchPage` + `_SearchView`. Переробіть його як нижче.
`HomePage` і тест на неї більше не потрібні: видаліть `home_page.dart` і `test/app_test.dart`.

Імпорт: `package:material_ui/material_ui.dart`.

`lib/presentation/widgets/product_list.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/search/search_bloc.dart';

class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.state});

  final SearchLoaded state;

  @override
  Widget build(BuildContext context) {
    final hasMore = state.items.length < state.total;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300 && state.pageError == null) {
          context.read<SearchBloc>().add(const SearchEvent.nextPageRequested());
        }
        return false;
      },
      child: ListView.builder(
        itemCount: state.items.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.items.length) return _Footer(state.pageError);
          final product = state.items[index];
          return ListTile(
            title: Text(product.title),
            subtitle: Text('\$${product.price}'),
            onTap: () {},
          );
        },
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer(this.error);

  final String? error;

  @override
  Widget build(BuildContext context) {
    final message = error;
    if (message == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ListTile(
      title: Text(message),
      trailing: TextButton(
        onPressed: () => context.read<SearchBloc>().add(
          const SearchEvent.nextPageRequested(),
        ),
        child: const Text('Retry'),
      ),
    );
  }
}
```

`lib/presentation/pages/search_page.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/injector.dart';
import '../blocs/search/search_bloc.dart';
import '../widgets/product_list.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SearchBloc>(),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Search products'),
          onChanged: (query) =>
              context.read<SearchBloc>().add(SearchEvent.queryChanged(query)),
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) => switch (state) {
          SearchInitial() => const Center(child: Text('Type to search')),
          SearchLoading() => const Center(child: CircularProgressIndicator()),
          SearchEmpty() => const Center(child: Text('Nothing found')),
          SearchError(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                TextButton(
                  onPressed: () => context.read<SearchBloc>().add(
                    const SearchEvent.retryRequested(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          SearchLoaded() => ProductList(state: state),
        },
      ),
    );
  }
}
```

`lib/core/router/app_router.dart`

```dart
import 'package:go_router/go_router.dart';

import '../../presentation/pages/search_page.dart';

GoRouter createRouter() => GoRouter(
  routes: [GoRoute(path: '/', builder: (context, state) => const SearchPage())],
);
```

Запустіть: `flutter run --dart-define=BASE_URL=https://dummyjson.com`, наберіть `a` (багато результатів, є пагінація).

Щоб побачити loading, тимчасово додайте в `queryParameters` пару `'delay': 2000`.
Щоб побачити помилку і Retry, увімкніть авіарежим.

**Скажи вголос:** "`switch` по sealed класу: якщо додам новий стан, компілятор покаже всі місця, де його не оброблено."

**Say aloud:** "The switch over a sealed class is exhaustive, so a new state will not compile until the UI handles it."

## Крок 7. Деталі (10 хв, лише якщо лишився час)

Тут вистачає Cubit: одна дія, без подій. Темплейт `cubitf` у
`lib/presentation/blocs/detail/detail_cubit.dart`, але стан зробіть union (`sealed`).

`lib/presentation/blocs/detail/detail_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/error/failure.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/repositories/product_repository.dart';

part 'detail_cubit.freezed.dart';

@freezed
sealed class DetailState with _$DetailState {
  const factory DetailState.loading() = DetailLoading;
  const factory DetailState.loaded(Product product) = DetailLoaded;
  const factory DetailState.failure(String message) = DetailError;
}

class DetailCubit extends Cubit<DetailState> {
  DetailCubit(this._repository, this._id) : super(const DetailState.loading());

  final ProductRepository _repository;
  final int _id;

  Future<void> load() async {
    emit(const DetailState.loading());
    try {
      final product = await _repository.fetchById(_id);
      if (isClosed) return;
      emit(DetailState.loaded(product));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(DetailState.failure(e.message));
    }
  }
}
```

`lib/presentation/pages/detail_page.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/injector.dart';
import '../blocs/detail/detail_cubit.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DetailCubit>(param1: id)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: BlocBuilder<DetailCubit, DetailState>(
          builder: (context, state) => switch (state) {
            DetailLoading() => const Center(child: CircularProgressIndicator()),
            DetailError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message),
                  TextButton(
                    onPressed: () => context.read<DetailCubit>().load(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            DetailLoaded(:final product) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Image.network(
                  product.thumbnail,
                  height: 200,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
                Text(
                  product.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text('\$${product.price}'),
                const SizedBox(height: 8),
                Text(product.description),
              ],
            ),
          },
        ),
      ),
    );
  }
}
```

`lib/core/di/injector.dart`

```dart
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../data/datasources/product_remote_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../../presentation/blocs/detail/detail_cubit.dart';
import '../../presentation/blocs/search/search_bloc.dart';
import '../network/api_client.dart';

final getIt = GetIt.instance;

/// Register in layer order: core, data sources, repositories, use cases, BLoCs.
void setupDependencies() {
  getIt
    ..registerLazySingleton<Dio>(createDio)
    ..registerLazySingleton(() => ProductRemoteDataSource(getIt()))
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(getIt()),
    )
    ..registerFactory(() => SearchBloc(getIt()))
    ..registerFactoryParam<DetailCubit, int, void>(
      (id, _) => DetailCubit(getIt(), id),
    );
}
```

`lib/core/router/app_router.dart`

```dart
import 'package:go_router/go_router.dart';

import '../../presentation/pages/detail_page.dart';
import '../../presentation/pages/search_page.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SearchPage(),
      routes: [
        GoRoute(
          path: 'products/:id',
          builder: (context, state) =>
              DetailPage(id: int.parse(state.pathParameters['id']!)),
        ),
      ],
    ),
  ],
);
```

І останнє в `product_list.dart`: додайте імпорт `package:go_router/go_router.dart` і замініть `onTap`:

```dart
onTap: () => context.push('/products/${product.id}'),
```

Перевірте: прокрутіть список, відкрийте товар, поверніться. Запит, список і позиція на місці.

**Скажи вголос:** "`push` лишає екран пошуку в стеку, тому його BLoC і позиція скролу живуть. У URL тільки id, щоб працював deep link."

**Say aloud:** "Push keeps the search page on the stack, so its BLoC and scroll position survive. Only the id is in the URL, so a deep link works."

## Крок 8. Тести (6 хв)

Мінімум три: успіх, помилка, застаріла сторінка. `debounce: Duration.zero` робить тести швидкими.

`test/search_bloc_test.dart`

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_starter/core/error/failure.dart';
import 'package:interview_starter/domain/entities/product.dart';
import 'package:interview_starter/domain/entities/product_page.dart';
import 'package:interview_starter/domain/repositories/product_repository.dart';
import 'package:interview_starter/presentation/blocs/search/search_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRepository extends Mock implements ProductRepository {}

const phone = Product(
  id: 1,
  title: 'Phone',
  description: 'A phone',
  price: 10,
  thumbnail: '',
);

void main() {
  late MockProductRepository repository;

  setUp(() => repository = MockProductRepository());

  SearchBloc build() => SearchBloc(repository, debounce: Duration.zero);

  void answer(String query, int skip, Future<ProductPage> Function() result) {
    when(() => repository.search(query: query, skip: skip, limit: 20))
        .thenAnswer((_) => result());
  }

  blocTest<SearchBloc, SearchState>(
    'emits loading then loaded',
    setUp: () => answer(
      'phone',
      0,
      () async => const ProductPage(items: [phone], total: 1),
    ),
    build: build,
    act: (bloc) => bloc.add(const SearchEvent.queryChanged('phone')),
    wait: const Duration(milliseconds: 10),
    expect: () => const [
      SearchState.loading(),
      SearchState.loaded(items: [phone], total: 1),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits failure with the message',
    setUp: () => answer('phone', 0, () async => throw const NetworkFailure()),
    build: build,
    act: (bloc) => bloc.add(const SearchEvent.queryChanged('phone')),
    wait: const Duration(milliseconds: 10),
    expect: () => const [
      SearchState.loading(),
      SearchState.failure('No connection'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'drops a next page of the previous query',
    setUp: () {
      answer(
        'phone',
        0,
        () async => const ProductPage(items: [phone], total: 2),
      );
      answer('phone', 1, () async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return const ProductPage(items: [phone], total: 2);
      });
      answer('tv', 0, () async => const ProductPage(items: [], total: 0));
    },
    build: build,
    act: (bloc) async {
      bloc.add(const SearchEvent.queryChanged('phone'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const SearchEvent.nextPageRequested());
      bloc.add(const SearchEvent.queryChanged('tv'));
    },
    wait: const Duration(milliseconds: 100),
    skip: 2,
    expect: () => const [
      SearchState.loaded(items: [phone], total: 2, isLoadingMore: true),
      SearchState.loading(),
      SearchState.empty(),
    ],
  );
}
```

```sh
flutter test
flutter analyze
```

**Скажи вголос:** "Перший тест на щасливий шлях, другий на помилку, третій на гонку, яку руками не відтворити."

**Say aloud:** "The first test covers the happy path, the second the error, the third a race that is hard to reproduce by hand."

## Крок 9. Запитання після коду

Спочатку відповідайте вголос, тоді відкривайте.

<details><summary>Що таке layer-first і коли перейти на feature-first?</summary>

Папки за шарами: `data`, `domain`, `presentation`. Для малого застосунку це просто і наочно.
Коли фіч багато і над ними працюють різні люди, файли однієї фічі розкидані по трьох деревах,
тому переходять на feature-first: всередині кожної фічі ті самі три шари.
</details>

<details><summary>Навіщо Failure, якщо є DioException?</summary>

Щоб верхні шари не залежали від бібліотеки і показували повідомлення, зрозумілі людині.
</details>

<details><summary>Як додати кеш або офлайн?</summary>

Другий datasource (local) і правило в репозиторії: що читати спершу і коли оновлювати.
BLoC і UI не змінюються, поки контракт той самий.
</details>

<details><summary>Чи скасовує restartable сам HTTP запит?</summary>

Ні. Він лише ігнорує результат старого handler. Щоб обірвати запит, передають `CancelToken` у Dio.
</details>

<details><summary>Що ви зробили б далі?</summary>

`CancelToken`, кеш картинок, локалізація рядків, widget тести,
виділення спільного віджета помилки з Retry (зараз він повторений двічі).
</details>

## Теорія по ходу коду

Ці фрази не забирають часу на код: кажіть їх, поки пишете відповідне місце.

1. **SearchBloc, реєстрація подій.** "`add` лише кладе подію в stream, обробник запускається пізніше. А `emit` змінює `state` одразу."
   "add only puts the event into a stream, and the handler runs later. emit changes the state immediately."
2. **Після `await`.** "Поки чекали відповідь, стан міг застаріти, тому перевіряю запит ще раз."
   "While we were waiting, the state could become stale, so I check the query again."
3. **States.** "Bloc ігнорує стан, рівний поточному, тому я копіюю список, а не змінюю його."
   "A bloc ignores a state equal to the current one, so I copy the list and do not mutate it."
4. **Вибір Bloc чи Cubit.** "Для пошуку беру Bloc, бо потрібні `restartable` і `droppable`. Для деталей вистачає Cubit."
   "For search I use a Bloc, because I need restartable and droppable. For details a Cubit is enough."
5. **Що далі.** "Якби треба було зберегти останній запит між запусками, взяв би `hydrated_bloc` або локальну базу."
   "To keep the last query after a restart, I would use hydrated_bloc or a local database."

## Самоперевірка після проходу

- [ ] Вклався в 60 хвилин
- [ ] Поставив запитання до того, як писати
- [ ] Пояснив `restartable`, `droppable` і `distinct`
- [ ] `flutter analyze` чистий, тести зелені
- [ ] Сказав, що вирізав і що зробив би далі
