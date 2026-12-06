# Red District — a Fluxer theme

**v0.1 Alpha.** Early release: expect rough edges after Fluxer updates.

A see-through, red-on-black HUD theme for [Fluxer](https://fluxer.app), styled after the **ARGUS** home-lab dashboard: frosted glass, red hairline frames with a 3px rail, tiny uppercase labels, outline buttons and Consolas everywhere.

![Red District main view](screenshots/main.png)

| Chat (blurred for privacy) | Settings |
| --- | --- |
| ![Chat](screenshots/chat.png) | ![Settings](screenshots/settings.png) |

## What's in here

| File | What it does |
| --- | --- |
| `red-district.css` | The theme itself. This is all you need on web or any OS. |
| `acrylic/fluxer-acrylic.ps1` | Windows only. Gives the Fluxer window real Windows acrylic frost behind the theme. |
| `acrylic/fluxer-acrylic-watch.ps1` | Re-applies the acrylic every time Fluxer starts. |
| `acrylic/install-fluxer-acrylic-autostart.ps1` | Puts the watcher in your Startup folder so you never think about it again. |

## Install

### 1. The CSS

**Fluxer (stable):** User Settings → Look & Feel → Custom Theme Tokens → paste the whole of `red-district.css` into **Custom CSS Overrides**.

**Fluxer Canary:** User Settings → Look & Feel → Open Theme Studio → Quick CSS → **Import CSS** → pick `red-district.css`.

### 2. Turn on transparency (desktop app)

The theme is built to be see-through. In the Fluxer desktop app turn on **Allow Transparency** and restart Fluxer. Keep it on if you use the acrylic script below: with Allow Transparency off, the acrylic script turns the window flat and opaque instead of frosted.

### 3. Acrylic frost (Windows 10/11, optional but recommended)

Transparency alone shows your desktop sharp behind the chat. The acrylic script blurs it like a frosted pane. You also need Windows **Settings → Personalization → Colors → Transparency effects** on.

One-off (lasts until Fluxer restarts):

```powershell
powershell -ExecutionPolicy Bypass -File .\acrylic\fluxer-acrylic.ps1
```

Automatic at every logon:

```powershell
powershell -ExecutionPolicy Bypass -File .\acrylic\install-fluxer-acrylic-autostart.ps1
```

Lighter frost: add `-Light -Tint 40` (0 = clear, 255 = dark) to either command.
Remove autostart: run the installer with `-Uninstall`. Undo the acrylic: restart Fluxer.

Window went flat grey/black instead of frosted? Allow Transparency is off. Turn it on, restart Fluxer, and the script (or the autostart watcher) frosts it again.

Frost sometimes comes up flat grey even with transparency on? Windows 11's own acrylic can do that on some Fluxer starts. Switch to the legacy blur, which is what the theme's current tints are tuned for:

```powershell
powershell -ExecutionPolicy Bypass -File .\acrylic\install-fluxer-acrylic-autostart.ps1 -Light -Tint 0
```

The scripts only call public Windows DWM APIs on Fluxer's own window. Nothing is injected into Fluxer and nothing is downloaded. Read them, they're short.

## Turning it off

Clear the Custom CSS field, or use your Fluxer keybind that disables custom CSS.

## Known quirks

- After closing Settings, the panel area can stay blank for about a second. That's the compositor in a transparent window, not the CSS, and it can't be fixed from a theme.
- Fluxer's CSS class names come from its build. A Fluxer update can rename some of them and break bits of the theme. Open an issue with a screenshot if something looks off.
- Holiday skins Fluxer turns on for some dates may restyle the title bar.

## Palette

| Role | Colour |
| --- | --- |
| Primary / active | `#FF003C` |
| OK / numbers | `#FF2A6D` |
| Text | `#F0CDD3` |
| Warning | `#FCEE0C` |
| Failure | `#9D00FF` |
| Online | `#6DFF8C` |
| Void | `#050608` |

## License

MIT. See [LICENSE](LICENSE).
