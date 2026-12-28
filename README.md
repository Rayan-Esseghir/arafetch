<div align="center">

# ✦ arafetch ✦

### ديوان العرب في طرفيّتك

A random Arabic verse in your terminal, in a gradient inside an ornamental frame.

![PowerShell 7](https://img.shields.io/badge/PowerShell-7-5391FE?logo=powershell&logoColor=white)
![Windows Terminal 1.22+](https://img.shields.io/badge/Windows_Terminal-1.22+-4D4D4D?logo=windowsterminal&logoColor=white)
![Rendering: Sixel](https://img.shields.io/badge/Rendering-Sixel-B8862F)

<img src="assets/demo.png" alt="arafetch in Windows Terminal" width="800">

</div>

## ✨ Features

- **Real Arabic.** Joined letters, right-to-left order and full tashkeel.
- **A library of verses**, from the Jahili poets to modern ones.
- **Four themes:** gold, emerald, rose and ocean.
- **Calligraphic type** with the [Amiri](https://github.com/google/fonts/tree/main/ofl/amiri) font.
- **One script to install**, with an optional poem every time `pwsh` opens.

## 🚀 Quick start

```powershell
git clone https://github.com/Rayan-Esseghir/arafetch.git
cd arafetch
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
arafetch
```

## 🎨 Themes

| Gold (default) | Emerald |
| :---: | :---: |
| ![gold](assets/gold.png) | ![emerald](assets/emerald.png) |
| **Rose** | **Ocean** |
| ![rose](assets/rose.png) | ![ocean](assets/ocean.png) |

## 🛠 Usage

```text
  arafetch                     show a verse
  arafetch copy                copy the last verse
  arafetch save [file.png]     save the last verse as a picture
  arafetch fav                 keep the last verse
  arafetch favs                show one of your favorites
  arafetch daily               today's verse
  arafetch explain            meaning of the last verse (some verses)
  arafetch -Era <Tab>         choose an era
  arafetch add                add your own verse
  arafetch -Poet <Tab>         choose a poet
  arafetch config theme ocean  gold, emerald, rose, ocean, random, auto
  arafetch config size 40      text size (14 to 96)
  arafetch config daily on     plain "arafetch" shows today's verse
```

Tab completes actions, themes and poet names.

## 🌅 Greet me on startup

The installer asks. Run `.\install.ps1` again to change your answer, or `.\install.ps1 -Uninstall` to remove the command.

## 📜 Add your own poems

Edit `poems.json` (UTF-8):

```json
[
  { "poet": "المتنبي", "lines": ["الشطر الأول", "الشطر الثاني"] }
]
```

## ⚙️ How it works

Terminals often mangle Arabic, so arafetch lets Windows draw the verse as an image, colors it, and sends it to the terminal as [Sixel](https://en.wikipedia.org/wiki/Sixel) graphics.

## 🩺 Troubleshooting

| Problem | Fix |
| --- | --- |
| `arafetch` is not recognized | Run `. $PROFILE` or open a new tab |
| Scripts are disabled | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Nothing appears | Use Windows Terminal 1.22 or newer |
| Command broke after moving the folder | Run `.\install.ps1` again |

The verse is an image. Use `arafetch copy` to get its text.

## 🤝 Contributing

Corrections to wording, tashkeel or attribution are very welcome, as are new verses.

## 📄 License

The code is under the [MIT License](LICENSE). Poems remain the work of their poets and are not covered by it.
