<div align="center">

# ✦ arafetch ✦

### ديوان العرب في طرفيّتك

**Classical Arabic poetry in your terminal, properly shaped and beautifully framed.**

![Version: 2.1.0](https://img.shields.io/badge/Version-2.1.0-B8862F)
![PowerShell 7](https://img.shields.io/badge/PowerShell-7-5391FE?logo=powershell&logoColor=white)
![Windows Terminal 1.22+](https://img.shields.io/badge/Windows_Terminal-1.22+-4D4D4D?logo=windowsterminal&logoColor=white)
![Rendering: Sixel](https://img.shields.io/badge/Rendering-Sixel-B8862F)
![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f)

<img src="assets/demo.png" alt="arafetch in Windows Terminal" width="800">

</div>

## ✨ Why arafetch

- **Real Arabic.** Joined letters and right-to-left order, drawn in [Amiri](https://github.com/google/fonts/tree/main/ofl/amiri) and three other optional fonts.
- **459 verses**, from the Jahili poets to modern ones, filtered by poet or era.
- **Classical design.** Side-by-side half-lines, eight-pointed stars and the poet's era.
- **Ten styles.** Old parchment, night sky, desert sunset and more. Tick your favorites and cycle between them.
- **Yours to shape.** Themes, any color, frames, backgrounds, animations and your own styles.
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
| `arafetch settings` | Change settings with the arrow keys, with preview |
| `arafetch styles` | Tick favorite styles and choose how they cycle |
| `arafetch paper` | Use a style once |
| `arafetch styles new <name>` | Create your own style file |
| `arafetch fonts` | Download the extra fonts |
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
arafetch -Animate              # animate the card
arafetch -Look night           # any style, including your own
arafetch -Background transparent
arafetch -Text                 # plain text, for piping
arafetch -Frame double -Color '#88ccff' -Bold -Align left
```

Also: `-Preview` (does not change history or cycling), `-Theme`, `-Size`, `-Font`, `-Padding`, `-CardColumns`, `-NoPoet`, `-Seed`, `-Collection`, `-File`.

## ⚙️ Settings

Save a choice with `arafetch config <name> <value>`.

| Name | Values | Default |
| --- | --- | --- |
| `look` | a style name | classic |
| `rotate` | off, order, random, time, era | off |
| `background` | auto, solid, transparent | auto |
| `frame` | auto, off, corners, rounded, double, stars, kufic, arch | auto |
| `ornament` | on, off | on |
| `divider` | auto, star, line, dots, brush, off | auto |
| `font` | auto, amiri, ruqaa, kufi, scheherazade | auto |
| `theme` | gold, emerald, rose, ocean, random, auto | gold |
| `color` | `'#rrggbb'` or none (overrides the style and theme) | none |
| `size` | 14 to 96 | 32 |
| `align` | center, left, right | center |
| `padding` | 0 to 5 blank lines | 1 |
| `width` | 0 (window width) or 40 and up, in columns | 0 |
| `animate` | off, wipe, unroll, fade, shimmer | off |
| `bold`, `translate` | on, off | off |
| `poet` | on, off | on |
| `daily` | on, off | off |

`auto` means the current style decides. Your ticked styles are chosen with `arafetch styles`.

## 🖼 Styles

| `classic` (default) | `paper` |
| :---: | :---: |
| ![classic](assets/styles/style-classic.png) | ![paper](assets/styles/style-paper.png) |
| **`manuscript`** | **`andalus`** |
| ![manuscript](assets/styles/style-manuscript.png) | ![andalus](assets/styles/style-andalus.png) |
| **`kufic`** | **`night`** |
| ![kufic](assets/styles/style-kufic.png) | ![night](assets/styles/style-night.png) |
| **`desert`** | **`marble`** |
| ![desert](assets/styles/style-desert.png) | ![marble](assets/styles/style-marble.png) |
| **`ink`** | **`mihrab`** |
| ![ink](assets/styles/style-ink.png) | ![mihrab](assets/styles/style-mihrab.png) |

### Cycling

Tick styles in `arafetch styles`, then choose a mode: `order`, `random`, `time` (by time of day) or `era` (by the poet's era). `off` always uses one style.

`paper`, `manuscript` and `marble` are always solid, so their dark ink stays readable.

### Your own style

`arafetch styles new mystyle` creates `%LOCALAPPDATA%\arafetch\looks\mystyle.json`. Edit its colors, frame, ornament, divider and font, then run `arafetch -Look mystyle`.

## 🎨 Themes

| Gold (default) | Emerald |
| :---: | :---: |
| ![gold](assets/gold.png) | ![emerald](assets/emerald.png) |
| **Rose** | **Ocean** |
| ![rose](assets/rose.png) | ![ocean](assets/ocean.png) |

Themes recolor `classic`, `kufic` and `ink`. Other styles keep their own colors unless you ask for a theme on that run, such as `arafetch paper -Theme ocean`.

The `auto` theme changes with the time of day.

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
| A style's font looks like Amiri | Run `arafetch fonts` |
| Command broke after moving the folder | Run `.\install.ps1` again |
| You need the text, not the picture | `arafetch copy` |

To remove a source install, run `.\install.ps1 -Uninstall`.

## 🤝 Contributing

Corrections to wording, tashkeel or attribution are very welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [changelog](CHANGELOG.md).

## 📄 License

The code is under the [MIT License](LICENSE). Poems remain the work of their poets and are not covered by it.
