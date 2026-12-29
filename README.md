<div align="center">

# ✦ arafetch ✦

### ديوان العرب في طرفيّتك

**Classical Arabic poetry in your terminal, properly shaped and beautifully framed.**

![PowerShell 7](https://img.shields.io/badge/PowerShell-7-5391FE?logo=powershell&logoColor=white)
![Windows Terminal 1.22+](https://img.shields.io/badge/Windows_Terminal-1.22+-4D4D4D?logo=windowsterminal&logoColor=white)
![Rendering: Sixel](https://img.shields.io/badge/Rendering-Sixel-B8862F)
![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f)

<img src="assets/demo.png" alt="arafetch in Windows Terminal" width="800">

</div>

## ✨ Why arafetch

- **Real Arabic.** Joined letters and right-to-left order, drawn in [Amiri](https://github.com/google/fonts/tree/main/ofl/amiri).
- **459 verses**, from the Jahili poets to modern ones, filtered by poet or era.
- **Classical design.** Side-by-side half-lines, eight-pointed stars and the poet's era.
- **Yours to shape.** Themes, any color, frames, alignment, animation.
- **Keeps what you love.** Favorites, your own verses, PNG export.

## 🚀 Install

**From PowerShell Gallery**

```powershell
Install-Module arafetch -Scope CurrentUser
arafetch
```

**From source**

```powershell
git clone https://github.com/Rayan-Esseghir/arafetch.git
cd arafetch
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
arafetch
```

Needs **PowerShell 7** and **Windows Terminal 1.22 or newer**.

## 🛠 Commands

| Command | What it does |
| --- | --- |
| `arafetch` or `af` | Show a verse |
| `arafetch settings` | Change settings with the arrow keys |
| `arafetch ocean` | Use a theme once |
| `arafetch abbasid` | A verse from one era |
| `arafetch daily` | Today's verse |
| `arafetch explain` | Arabic meaning of the last verse (some verses) |
| `arafetch copy` | Copy the last verse |
| `arafetch save [file.png]` | Save the last verse as a picture |
| `arafetch fav` / `favs` | Keep a verse / show a favorite |
| `arafetch add` / `mine` / `remove 2` | Add, list or delete your verses |
| `arafetch config` | See your settings |
| `arafetch help` | All commands |

## 🎯 Options

```powershell
arafetch -Era abbasid          # jahili, islamic, umayyad, abbasid, andalusi, mamluk, modern
arafetch -Poet <Tab>           # pick a poet
arafetch -Translate            # English under the verse (some verses)
arafetch -Animate              # reveal from right to left
arafetch -Text                 # plain text, for piping
arafetch -Frame rounded -Color '#88ccff' -Bold -Align left
```

Also: `-Theme`, `-Size`, `-Font`, `-Padding`, `-CardColumns`, `-NoPoet`, `-Seed`, `-Collection`, `-File`.

## ⚙️ Settings

Save a choice with `arafetch config <name> <value>`.

| Name | Values | Default |
| --- | --- | --- |
| `theme` | gold, emerald, rose, ocean, random, auto | gold |
| `color` | `'#rrggbb'` or none (overrides the theme) | none |
| `size` | 14 to 96 | 32 |
| `frame` | on, off, rounded | on |
| `align` | center, left, right | center |
| `padding` | 0 to 5 blank lines | 1 |
| `width` | 0 (window width) or 40 and up, in columns | 0 |
| `bold`, `animate`, `translate` | on, off | off |
| `poet` | on, off | on |
| `daily` | on, off | off |

## 🎨 Themes

| Gold (default) | Emerald |
| :---: | :---: |
| ![gold](assets/gold.png) | ![emerald](assets/emerald.png) |
| **Rose** | **Ocean** |
| ![rose](assets/rose.png) | ![ocean](assets/ocean.png) |

`auto` changes the theme with the time of day.

## 📜 Your own poetry

For one verse, run `arafetch add`. For a whole set, save a UTF-8 file as `%LOCALAPPDATA%\arafetch\collections\<name>.json`:

```json
[
  { "poet": "المتنبي", "lines": ["الشطر الأول", "الشطر الثاني"] }
]
```

Collections join the normal pool. `arafetch -Collection <name>` shows only that one.

## 🌅 Greet me on startup

From source, the installer asks. From the Gallery, add a line containing `arafetch` to your `$PROFILE`.

## 🔍 How it works

Terminals often mangle Arabic, so arafetch lets Windows draw the verse as an image, colors it, and sends it to the terminal as [Sixel](https://en.wikipedia.org/wiki/Sixel) graphics.

## 🩺 Troubleshooting

| Problem | Fix |
| --- | --- |
| `arafetch` is not recognized | Open a new tab, or run `. $PROFILE` |
| Scripts are disabled | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Nothing appears | Use Windows Terminal 1.22 or newer |
| Command broke after moving the folder | Run `.\install.ps1` again |
| You need the text, not the picture | `arafetch copy` |

To remove a source install, run `.\install.ps1 -Uninstall`.

## 🤝 Contributing

Corrections to wording, tashkeel or attribution are very welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [changelog](CHANGELOG.md).

## 📄 License

The code is under the [MIT License](LICENSE). Poems remain the work of their poets and are not covered by it.
