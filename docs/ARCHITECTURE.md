# Pond architecture

Pond is a Hacker News reader plus a stress lab. Its purpose is to exercise the
**ripple** state-management package against network, database, shared
preferences and caching.

## Layout

```
lib/
  main.dart                 tiny: builds the boot signal and runs BootGate
  app/                      composition root
    bootstrap, AppDependencies, BootGate, routes, shell
  core/                     app-wide infrastructure, no feature knowledge
    config/   AppConfig (API base URLs, timeouts, database name, cache limits)
    errors/   AppFailure
    result/   Result<T> (Success / Failure)
    network/  ApiClient, ApiConfig, RetryPolicy
    storage/  KeyValueStore, AppDatabase, Migration, ripple Store adapter
    cache/    layered memory LRU + sqlite cache
    utils/
  features/
    <feature>/
      platform/             the "model" side of MVVM
        datasource/
          api/              remote calls
          persistence/      database, shared prefs
        models/             DTOs and entities
        repositories/       what ViewModels talk to; hide where data comes from
        services/           supporting logic that is not data access
        utils/
      ux/                   the view + ViewModel side of MVVM
        screens/            one folder per screen: the screen and its own
                            ViewModel live together
        widgets/  resources/   (strings.dart, dimens.dart, ...)
    shared/                 same platform/ + ux/ split, used by 2+ features
test/                       mirrors lib/
```

## Features

| Feature    | Intent                                                    |
|------------|-----------------------------------------------------------|
| feed       | Hacker News stories: paginated, cached, searchable        |
| saved      | Read-later items stored locally with notes and tags       |
| settings   | Screen for editing preferences (theme, sort order, ...)   |
| stress_lab | Rapid-update lists, bulk operations, rebuild counters     |
| shared     | Story entity, AppSettings (the PersistedSignals)          |

## Rules

1. Views never talk to repositories, services or datasources. They observe
   ViewModel state only.
2. ViewModels never import widgets, and each lives beside its screen.
3. Repositories are the only layer that combines api, persistence and cache.
   Services hold logic that is not data access (for example, cache policy
   helpers or the stress-lab tick generator).
4. A feature may depend on `core` and `shared`, never on another feature.
5. Dependencies are passed through constructors. `lib/app` is the only place
   that builds the object graph: `bootstrap` creates `AppDependencies`, and
   the route table builds each screen's ViewModel.
6. Failures are values. The data layer returns `Result<T>` carrying an
   `AppFailure`; exceptions do not escape it. The one deliberate throw is the
   boot adapter, which hands a failure to ripple's `AsyncSignal`.

## Decisions

| Area        | Decision                                                            |
|-------------|---------------------------------------------------------------------|
| Errors      | Sealed `Result<T>`; five failure categories (network, server,       |
|             | parse, storage, unknown)                                            |
| HTTP        | `http` package behind `ApiClient`; one client per API; GET retries  |
|             | up to 2 times with backoff, other verbs never retry                 |
| Preferences | `SharedPreferencesWithCache` behind `KeyValueStore`; synchronous    |
|             | reads, `Result` writes; exposed to ripple through a `Store` adapter |
| Database    | One sqflite database; features contribute migrations; the cache     |
|             | owns version 1, feature migrations start at 2                       |
| Cache       | Memory LRU in front of sqlite, written through; `expiresAt` set at  |
|             | write time; stale entries are returned and repositories refresh;    |
|             | oldest rows pruned at startup                                       |
| Settings    | `AppSettings` in `features/shared` holds the `PersistedSignal`s;    |
|             | `SettingsViewModel` edits them                                      |
| Navigation  | Plain Navigator with `onGenerateRoute`; bottom bar with             |
|             | `IndexedStack` shell                                                |
| Startup     | `BootGate` driven by a ripple `AsyncSignal`; failure screen with    |
|             | retry                                                               |
| Ripple      | Tracked on the `dev` branch                                         |
