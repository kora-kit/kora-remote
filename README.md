# Kora Remote

A free, open-source remote for your own TVs and streaming devices, over the local network and by infrared. No account and no cloud: it talks to your devices directly.

**Status:** beta, not yet in the app stores.

## How it is built

The screens are Flutter (`apps/kora_remote`). Everything that touches data runs in Rust (`crates/`), reached through `flutter_rust_bridge`. Every change of state is a typed command on the shared command bus from [kora-core](https://github.com/kora-kit/kora-core), and app data lives in one SQLCipher-encrypted database whose key stays in the phone's keystore. See [`AGENTS.md`](AGENTS.md) for the rules every change follows.

## Building

This repository depends on its siblings by path, so clone them next to each other:

```sh
mkdir kora && cd kora
git clone https://github.com/kora-kit/kora-core.git
git clone https://github.com/kora-kit/kora-ui.git
git clone https://github.com/kora-kit/kora-remote.git
```

You need Rust from [rustup](https://rustup.rs) (the version is pinned in `rust-toolchain.toml`) and Flutter stable. Building for Android needs the Android SDK and NDK; building for iOS needs Xcode on a Mac.

Then, from `apps/kora_remote`:

```sh
flutter pub get
flutter run
```

## Checks

Every change must pass these, from the repository root:

```sh
cargo fmt --all --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
cargo deny check
```

and from `apps/kora_remote`:

```sh
dart format --set-exit-if-changed lib test test_bridge
flutter analyze --fatal-infos
flutter test
flutter test test_bridge
```

## The Kora suite

Kora is a set of free, open-source, offline-first phone apps that share one Rust engine and one Flutter design system. Each part lives in its own repository:

| Repository | What it is |
| --- | --- |
| [kora-core](https://github.com/kora-kit/kora-core) | Shared Rust engine: typed command bus and encrypted SQLite storage |
| [kora-ui](https://github.com/kora-kit/kora-ui) | Shared Flutter design system: tokens, theme and components |
| [kora-scan](https://github.com/kora-kit/kora-scan) | Kora Scan, an offline document scanner |
| [kora-clean](https://github.com/kora-kit/kora-clean) | Kora Clean, a photo and video library cleaner |
| [kora-remote](https://github.com/kora-kit/kora-remote) | Kora Remote, a remote for your own TVs and streaming devices |

Website: [kora-kit.github.io](https://kora-kit.github.io)

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT License ([LICENSE-MIT](LICENSE-MIT))

at your option. Third-party material and its licences are listed in [ATTRIBUTION.md](ATTRIBUTION.md) and [NOTICE](NOTICE).

Unless you state otherwise, any contribution you submit for inclusion in this repository is dual licensed as above, without any additional terms or conditions.
