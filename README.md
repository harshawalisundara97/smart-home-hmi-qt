# Smart Home HMI — Qt 6 / QML / C++

A 1280×800 touchscreen HMI for a smart home system. Dark industrial-modern
aesthetic, teal/cyan accents, amber alerts. Six screens: Dashboard, Lighting,
Climate, Security, Energy, Scenes/Settings.

## Requirements

- Qt **6.5+** (uses `qt_add_qml_module`, `Shape`, `PathAngleArc`)
- CMake 3.21+
- C++17 compiler

## Build

```bash
mkdir build && cd build
cmake -DCMAKE_PREFIX_PATH=/path/to/Qt/6.5.x/gcc_64 ..
cmake --build .
./SmartHomeHMI
```

## Fonts

Drop these TTFs into `assets/fonts/` before building:

- `Rajdhani-Regular.ttf`, `Rajdhani-SemiBold.ttf`, `Rajdhani-Bold.ttf` — display
- `SourceSans3-Regular.ttf`, `SourceSans3-SemiBold.ttf` — body
- `JetBrainsMono-Regular.ttf` — telemetry / monospace

All three are open-source on Google Fonts. The app falls back to system sans-serif
if files are missing.

## Project layout

```
SmartHomeHMI/
├── CMakeLists.txt
├── src/                      # C++ backend controllers (QML_ELEMENT singletons)
│   ├── main.cpp
│   ├── ClimateController.*   # current/target temp, mode, polled simulation
│   ├── LightingController.*  # per-room brightness/color-temp/on
│   ├── SecurityController.*  # arm/disarm, PIN, sensor model
│   ├── EnergyMonitor.*       # live kW, history, top consumers
│   ├── SceneManager.*        # active scene + scene list
│   └── DeviceModel.*         # QAbstractListModel for device feeds
├── qml/
│   ├── Main.qml              # ApplicationWindow + Sidebar + StackView
│   ├── Theme.qml             # singleton — colors, fonts, sizes
│   ├── components/           # reusable widgets
│   ├── chrome/               # Sidebar + StatusBar
│   └── screens/              # 6 top-level screens
└── assets/fonts/
```

## Architecture notes

- **State** lives in C++ singletons exposed to QML via `QML_ELEMENT` /
  `QML_SINGLETON`. QML binds directly to properties; user input writes back
  through setters that emit `*Changed` signals.
- **Models** (sensor list, motion log, top consumers) are
  `QAbstractListModel` subclasses exposed as QML model roles.
- **Touch targets** are 44 px minimum (see `Theme.touchMin`).
- **Animations** use `Behavior on <prop>` for state changes and
  `SequentialAnimation` loops for pulse/glow indicators.
- **Glow effects**: each glowing element uses `layer.enabled: true` with a
  `MultiEffect` for the bloom; cheap on a GPU-backed RHI scenegraph.
- **Charts** (sparkline, power chart) are drawn with `Shape` + `PathSvg` for
  GPU rasterization rather than `Canvas`.
- The thermostat dial is a draggable `Shape` with a `PathAngleArc`; angles map
  to temperature linearly (50–90 °F over 270°).

## Running on embedded

For boot-to-Qt / EGLFS targets:

```bash
./SmartHomeHMI -platform eglfs
```

Set `QT_QPA_EGLFS_HIDECURSOR=1` for kiosk mode.
