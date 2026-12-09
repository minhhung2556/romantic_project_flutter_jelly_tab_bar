## [2.0.0] - 09/12/2026

### Breaking

* Require Flutter `>=3.47.0` and Dart `^3.13.0`.
* Migrate from the deprecated `package:flutter/material.dart` to `package:material_ui/material_ui.dart`.

### Fixed

* The internally created `TabController` is now disposed.
* Tabs are built by index, so duplicate tab widgets work.
* Rebuilding the parent no longer recreates the internal controller or resets the selected tab; it is recreated only when the controller or the number of tabs changes.
* `iconColor` is now applied to the tab icons.
* Dartdoc of `JellyTabBar` matches the real API.

### Added

* Widget tests for rendering, selection, animation and updates.
* `flutter_lints` and `analysis_options.yaml`.

### Example

* Regenerated Android, iOS and web platforms (Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20) with bundle id `com.romanticdeveloper.example`.
* Updated `example/` to `material_ui` and `flutter_lints`.

### Docs

* Rewrote the README and refreshed `demo.gif`.

## [1.0.0] - 17/05/2022

* First release version.
