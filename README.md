# Base Converter

A Flutter app that converts numbers between **Binary, Octal, Decimal and Hexadecimal**, updating as you type.

## Features
- Choose the input base: BIN, OCT, DEC or HEX
- Instant conversion to the other three bases
- Custom keypad that disables digits not valid in the selected base
- Keeps the same value when you switch bases
- Copy any result to the clipboard
- Delete and Clear buttons
- Large numbers supported (`BigInt`)
- Light and dark themes that follow the system setting

## Example
| DEC | BIN | OCT | HEX |
|-----|-----|-----|-----|
| 255 | 11111111 | 377 | FF |

## Run it
Requires Flutter 3.27 or newer.

```bash
git clone <your-repository-url>
cd <repository-folder>
flutter create . --project-name base_converter   # generates platform folders if missing
flutter pub get
flutter run
```

## Project structure
```
lib/main.dart   # the whole app: theme, state, conversion logic and UI
pubspec.yaml    # project settings and dependencies
```
