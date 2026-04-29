# Flutter Result Celebration Demo


https://github.com/user-attachments/assets/6b1aceeb-8694-4dfa-aa7a-0e848b8333dc


A production-style Flutter demo that simulates a realistic result flow:

- Idle state (`Check Your Result`)
- Shimmer loading state (`Processing your result...`)
- Smooth success reveal with icon animations
- Full-screen confetti celebration with multiple animation modes

Built with [`flutter_confetti`](https://pub.dev/packages/flutter_confetti).

## Features

- Clean 3-state flow: `idle -> loading -> success`
- Short, smooth shimmer loading before reveal
- Premium success card with glow + pulse micro interaction
- Full-screen confetti layer (not hidden behind UI card)
- Multiple celebration styles:
  - Burst
  - Stars
  - Fireworks
  - School Pride (left/right cannon style)
- "Try Again" to replay the full journey

## Tech Stack

- Flutter (Material 3)
- Dart
- `flutter_confetti`
- `ValueNotifier`-based state handling

## Project Structure

```text
lib/
  main.dart   # Full app flow + states + confetti style logic
```

## Getting Started

### 1) Clone and install

```bash
git clone <your-repo-url>
cd flutter_confetti_demo
flutter pub get
```

### 2) Run

```bash
flutter run
```

## Dependencies

From `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_confetti: ^0.5.1
```

## App Flow

1. User taps **Show Result**
2. App enters **loading** with shimmer placeholders
3. Success UI appears with fade/scale transition
4. Confetti triggers after reveal delay
5. User can test different confetti styles from on-screen buttons

## License

MIT (or your preferred license).
