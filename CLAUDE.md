# StoreMe

Intro

## Project structure

```
Sources/StoreMe/              # Library source code
Tests/StoreMeTests/         # Unit tests
Example/StoreMeApp/         # Demo app (Xcode project via project.yml)
```

## Stack

- Swift 6, strict concurrency (`actor`, `Sendable`)
- SPM (swift-tools-version: 6.2)
- Minimum deployment: iOS 17
- Testing framework: Swift Testing (`import Testing`)
- Approachable concurrency: YES
- Default actor isolation: MainActor
- Strict concurrency checking: Complete
- SwiftLint via SPM build tool plugin

## Architecture

Facade pattern with `StoreMe<Key>` as the single public entry point.

```
StoreMe<Key: StorageKey>  (public actor — facade)
  ├── JSONEncoder / JSONDecoder (encode/decode)
  ├── Routes to backend via key.storageDestination
  ├── UserDefaultsBackend  (internal struct — raw Data)
  └── KeychainBackend      (internal struct — raw Data)
```

- `StoreMe` is the only actor — backends are `Sendable` structs (UserDefaults and Security are thread-safe)
- Encode/decode happens in the facade; backends handle raw `Data` only
- Generic keys: `StoreMe<Key>` constrains which keys are usable
- Only the facade API is `public`, everything else is `internal`

### Files

| File | Role |
|---|---|
| `StorageKey.swift` | `StorageKey` protocol + `StorageDestination` enum |
| `StorageError.swift` | `StorageError` enum |
| `StoreMe.swift` | Public facade actor |
| `UserDefaultsBackend.swift` | Internal UserDefaults backend (raw Data) |
| `KeychainBackend.swift` | Internal Keychain backend (raw Data) |

### Access Control Convention

- `public` only on types/members that the consumer module needs

## Code Style

- **4-space indentation**
- **PascalCase** for types, **camelCase** for properties/methods
- **@Observable** classes (only use Combine when @Observable is not enough)
- **Swift concurrency** (async/await) over Combine
- **Swift Testing** for unit tests (not XCTest)
- No force unwrapping
- Prefer `let` over `var`
- `public` only where necessary for cross-module access
- ViewModifiers exposed via View extensions (ViewModifier is private)
- MARK: comments to organize file sections
- Doc comments (`///`) on public API
