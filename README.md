# Grit (Flutter)

A todo list and habit tracker. This is a Flutter rewrite of the original
[**Grit**](https://github.com/shub39/Grit) app by
[**Shubham Gorai (shub39)**](https://github.com/shub39).

Built from a single codebase for all six Flutter platforms: iOS, Android,
web, macOS, Windows and Linux.

## Features

- Todo list with categories
- Daily habit tracking
- Analytics: current/best streak, consistency, weekly comparison, weekday
  breakdown and a completion heat map
- Material You theming: 9 palette styles, AMOLED mode, font selection, custom
  seed color, and an "OS colors" (dynamic color) toggle
- Multilingual: English, French and Spanish (extensible)

## Credits & attribution

This project is a derivative work based on **Grit** by **Shubham Gorai**
(<https://github.com/shub39/Grit>). The data model, habit analytics logic
(streaks, consistency, heat map), UX and user-facing strings are ported from
the original Kotlin Multiplatform / Compose Multiplatform application.

The original Grit draws inspiration from
[Loop Habit Tracker](https://github.com/iSoron/uhabits).

### Built with

- [Flutter](https://flutter.dev)
- [Riverpod](https://riverpod.dev) for state management
- [Drift](https://drift.simonbinder.eu) for SQLite persistence
- [fl_chart](https://github.com/imaNNeo/fl_chart) for charts
- [dynamic_color](https://pub.dev/packages/dynamic_color) and
  [material_color_utilities](https://pub.dev/packages/material_color_utilities)
  for Material You theming
- [google_fonts](https://pub.dev/packages/google_fonts) for fonts
- [go_router](https://pub.dev/packages/go_router) for navigation

## License

This program is free software, licensed under the
**GNU General Public License v3.0** (GPL-3.0), the same license as the original
Grit. You can redistribute it and/or modify it under the terms of the GPL as
published by the Free Software Foundation, either version 3 of the License, or
(at your option) any later version. See the [LICENSE](LICENSE) file for the
full text.

```
Copyright (C) 2026 Grit Flutter contributors (Flutter port)
Copyright (C) 2026 Shubham Gorai (original Grit)

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
```
