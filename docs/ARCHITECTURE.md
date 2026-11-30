# Pond architecture

Pond is a Hacker News reader plus a stress lab. Its purpose is to exercise the
**ripple** state-management package against network, database, shared
preferences and caching.

## Layout

```
lib/
  core/                     app-wide infrastructure, no feature knowledge
    config/  network/  storage/  cache/  errors/  utils/
  features/
    <feature>/
      platform/             the "model" side of MVVM
        datasource/
          api/              remote calls
          persistence/      database, shared prefs
        models/             DTOs and entities
        repositories/       what viewmodels talk to; hide where data comes from
        services/           supporting logic used by repositories
        utils/
      ux/                   the view + viewmodel side of MVVM
        screens/            one folder per screen: the screen and its own
                            ViewModel live together
        widgets/  resources/   (strings.dart, dimens.dart, ...)
    shared/                 same platform/ + ux/ split, used by 2+ features
test/                       mirrors lib/
```

## Features (placeholders, nothing built)

| Feature    | Intent                                                          |
|------------|-----------------------------------------------------------------|
| feed       | Hacker News stories: paginated, cached, searchable              |
| saved      | Read-later items stored locally with notes and tags             |
| settings   | Theme, sort order and other preferences                         |
| stress_lab | Rapid-update lists, bulk operations, rebuild counters           |

## Rules

1. Views never talk to repositories, services or datasources. They read
   ViewModel state only.
2. ViewModels never import Flutter widgets, and each lives beside its screen.
3. Repositories are the only layer that combines api, persistence and cache.
   Exact responsibilities of repositories versus services: to be settled.
4. A feature may depend on `core` and `shared`, never on another feature.
5. Dependencies are passed through constructors (no locator, no DI package).

## Open decisions

Tracked in the conversation; record each one here when settled.
