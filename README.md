# hyprk

hyprk makes Hyprland look and behave like macOS: menu bar, Dock, Control Center, Spotlight,
Notification Center, Mission Control, a Finder-style file manager and a System Settings app.
It is a personal project. The code is in this repository.

## Apple assets removed

The Apple assets are removed from this repository:

- fonts (`themes/fonts`)
- app and system icons (`themes/icons`)
- cursors (`themes/cursors`)
- wallpapers (`themes/wallpapers`)
- sounds (`sounds`)

The shell still runs without them and uses these fallbacks:

| Asset | Fallback |
|---|---|
| Fonts | Inter, then Cantarell or DejaVu from your system |
| App icons | Your installed icon theme (Adwaita or other) |
| Cursors | Adwaita |
| Wallpaper | A plain gradient drawn at install |
| Sounds | Silent |

## Run

Needs Hyprland 0.57+, Quickshell 0.3+, Qt 6.8+, CMake and Ninja.

```sh
cmake -S plugin -B plugin/build -G Ninja && cmake --build plugin/build
./run.sh                 # start hyprk from this checkout
dist/try-nested.sh       # try hyprk in a window on your current desktop
```

`dist/README.md` has the keys, the login session installer and known limits.
`packaging/install.sh` installs hyprk for your user or as a system package.

## Layout

| Folder | Content |
|---|---|
| `shell/` | Quickshell shell: menu bar, Dock, Control Center, Spotlight, notifications |
| `settings/` | System Settings app |
| `finder/` | Finder-style file manager |
| `plugin/` | liquidglass Hyprland plugin (C++/GLSL), the glass material |
| `plugin-motion/` | Window open, close and minimize motion |
| `config/` | Hyprland config |
| `themes/` | GTK, Qt, icon and cursor theme files |
| `dist/` | Try-in-a-window script and session installer |
| `packaging/` | Installer, PKGBUILD, RPM spec and Nix flake |
| `ui/` | Shared QML controls |
| `lockscreen/` | Lock screen |

## Tests

```sh
node shell/tests/run.mjs
node --test settings/tests/*.test.js
QT_QPA_PLATFORM=offscreen qmltestrunner -import ui -input ui/tests
ctest --test-dir plugin/build
```
