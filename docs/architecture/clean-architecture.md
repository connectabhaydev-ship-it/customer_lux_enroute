# Clean Architecture + BLoC

## Data flow

```
Screen ──event──▶ Bloc ──▶ UseCase ──▶ Repository (abstract)
                                         │
                                         ▼
                                  RepositoryImpl ──▶ RemoteDataSource ──▶ ApiService (Dio)
                                         │                 │
                    Either<Exception,Entity> ◀── Model.fromJson(json)
Screen ◀──state── Bloc (result.fold → emit)
```

## Layer rules

- **domain/** is pure Dart: no Flutter, Dio or JSON imports. Repositories are abstract and return `Either<Exception, T>` (`dartz`).
- **data/** response models `extend` their entity and add `fromJson`. Request models `extend` their param and add `toJson()` + `fromEntity()`.
- Remote data sources: an abstract class + `…Impl`. They call only `ApiService` methods. Every endpoint is a `static const` in `AppUrls`.
- Repository impls catch `Exception` and return `Left(e)`.
- Use cases: one class per feature, one method per action.
- Blocs: one folder per bloc; `_event`/`_state` are `part of` the bloc. State has `ApiStatus apiStatus`, `errorMessage` and the data fields, plus `copyWith` (with `clearX` flags for nullable fields).
- DI: `inject_<feature>.dart` registers Bloc (factory), Repository / UseCase / DataSource (lazy singletons). Call it from `ServiceLocator.setup()`.
- Screens: `static const String routeName`; get the bloc via `BlocProvider(create: (_) => getIt<XBloc>())`; register the route in `router.dart` with `appRoute(...)`.

## Naming

| Item | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `login_screen.dart` |
| Feature DI | `inject_<feature>.dart` → `inject<Feature>()` | `injectBooking()` |
| Remote DS | `<Feature>RemoteDataSource` + `…Impl` | |
| Repository | `<Feature>Repository` / `<Feature>RepositoryImpl` | |
| Use case | `<Feature>UseCase` | |
| Entity / Param | `<Thing>Entity`, `<Thing>Params` | |
| Model | `<Thing>Model`, `<Thing>RequestModel` | |
| Bloc folder | `bloc/<flow>/` | `bloc/login/` |
| Screen | `<Name>Screen` + `static routeName` | |
| Abstract service | `Base<Name>Service` | `BaseAlertService` |
| Enums | one per file in `core/enums/` | |

## New feature checklist

1. Write `docs/plans/<feature>_plan.md` (template in `docs/templates/`); implement after it's approved.
2. Create `lib/features/<feature>/` with `data/`, `domain/` and `presentation/`.
3. Endpoints in `AppUrls`.
4. Domain: entities/params, abstract repository, use case.
5. Data: request/response models, remote data source (abstract + Impl), repository impl.
6. Presentation: bloc/event/state, screens (`routeName`), widgets.
7. `inject_<feature>.dart` → call from `ServiceLocator.setup()`.
8. Routes in `router.dart`.
9. Strings in every `.arb` file.
10. Update the KB (folder-structure feature list, any new conventions).
