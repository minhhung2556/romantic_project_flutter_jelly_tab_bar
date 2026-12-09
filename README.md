# Romantic Project - Flutter Jelly Tab Bar

A bottom tab bar whose background bounces like jelly when the selected tab changes.

## Demo

![Demo](./demo.gif)

## Features

- Jelly-style bounce animation of the bar background and the selected tab.
- Works with any icon or image widgets as tabs.
- Optional external `TabController`; otherwise the bar creates and disposes its own.
- Customizable colors, size, margin, padding, corner radius and animation duration.
- Pure Dart/Flutter, runs on every platform Flutter supports.

## Platform setup

No platform setup is required.

## Usage samples

Drive the bar with your own `TabController`, for example to switch a `TabBarView`:

```dart
class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final TabController _controller =
      TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          TabBarView(
            controller: _controller,
            children: const [Text('One'), Text('Two'), Text('Three')],
          ),
          JellyTabBar(
            controller: _controller,
            margin: const EdgeInsets.all(16),
            tabs: const [Icon(Icons.home), Icon(Icons.search), Icon(Icons.person)],
          ),
        ],
      ),
    );
  }
}
```

A controller you pass in is never disposed by the bar. Without one, the bar owns a controller with one tab per item of `tabs`.

## Customization

### JellyTabBar

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `tabs` | `List<Widget>` | required | Icon or image widgets, one per tab. They should not handle taps. |
| `duration` | `Duration` | `1600 ms` | Duration of the jelly animation. |
| `backgroundColor` | `Color` | `0xff070606` | Background color of the bar. |
| `activeColor` | `Color` | `0xff83181D` | Background color of the selected tab. |
| `iconColor` | `Color` | `Colors.white` | Color of the tab icons. |
| `height` | `double` | `72.0` | Height of the bar. |
| `margin` | `EdgeInsets` | `EdgeInsets.zero` | Margin around the bar. |
| `padding` | `EdgeInsets` | `EdgeInsets.all(12)` | Padding of the bar background. |
| `borderRadius` | `double` | `36` | Corner radius of the bar background. |
| `tabItemPadding` | `EdgeInsets` | `EdgeInsets.all(8)` | Padding of the icon inside each tab. |
| `controller` | `TabController?` | `null` | Selection and animation state. Created internally when null. |

## Development environment

Developed and tested with Flutter 3.50.1 (Dart 3.14.0). Requires Flutter `>=3.47.0` and Dart `^3.13.0`; UI imports use `package:material_ui/material_ui.dart`.
