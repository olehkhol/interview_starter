# interview_starter

Layer-first Flutter base: BLoC, Freezed, get_it, go_router, dio.

```
lib/
  core/          DI, router, theme, errors, network, BlocObserver
  data/          datasources, models, repositories (implementations)
  domain/        entities, repositories (contracts), usecases
  presentation/  blocs, pages, widgets
```

```
flutter pub get
dart run build_runner watch
flutter run --dart-define=BASE_URL=https://example.com
```

## Live Templates (Android Studio)

`python3 tool/live_templates.py --install`, then restart the IDE.

| Abbreviation | File | What it writes |
|---|---|---|
| `blocf` | `user_bloc.dart` | Bloc with part directives |
| `blocev` | `user_event.dart` | Freezed events |
| `blocst` | `user_state.dart` | Freezed state |
| `cubitf` | `user_cubit.dart` | Cubit with state |
| `blocpage` | `user_page.dart` | BlocProvider and view |
| `blocon` | | event handler |
| `blocb` `blocl` `blocc` `blocsel` | | BlocBuilder, Listener, Consumer, Selector |
| `blocadd` | | `context.read().add()` |
| `bloctestf` | | `blocTest` |
| `fdata` | any | Freezed model with JSON |
| `fclass` | any | Freezed class without JSON |
| `funion` | any | sealed union |
| `fpart` | any | part directives |

`blocpage` needs the BLoC registered in `core/di/injector.dart`, and its imports
added with Alt+Enter. Import `package:material_ui/material_ui.dart`, not
`package:flutter/material.dart`, which is deprecated.

## Docs (in Ukrainian)

- `docs/bloc_flow.md`, `docs/cubit_flow.md` - Mermaid sequence diagrams of the Bloc and Cubit flows.
- `docs/codelab_product_search.md` - a step-by-step codelab: product search with pagination, loading/empty/error states and a details screen, on this stack.
- `practice/feature_flags` - a small standalone Dart project for typing practice (primary constructors, Dart 3.13+). It is excluded from the app analysis.
