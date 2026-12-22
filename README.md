# Udon Gothic

Udon Gothic is a programming font. Latin, Greek, Cyrillic, and the shared symbols come from [OpenMono](https://github.com/anomalyco/openmono). Japanese comes from [BIZ UD Gothic](https://github.com/googlefonts/morisawa-biz-ud-gothic).

The build is [UDEV Gothic](https://github.com/yuru7/udev-gothic) by yuru7, with OpenMono in the place of JetBrains Mono. Thank you to yuru7 for the FontForge and fontTools pipeline, the width rules, the visible ideographic space, and `make.ps1`. UDEV Gothic does not ship a GitHub Actions workflow. This repo keeps the FontForge-then-fontTools steps. `make.ps1` and GitHub Actions build the sixteen cuts below.

BIZ UD Gothic publishes two weights, Regular (400) and Bold (700). Those are the only weights built. OpenMono also has Thin, ExtraLight, Light, Medium, SemiBold, ExtraBold, Black, and italics. BIZ UD Gothic has no face for those, so they are not built. Italic and Bold Italic are not synthesized from Regular or Bold.

`35` is UDEV Gothic's 3:5 width (`--35`), not a font weight. `LG` keeps OpenMono's `calt` ligatures (`--liga`). `NF` adds [Nerd Fonts](https://www.nerdfonts.com/) glyphs (`--nerd-font`). The release is these sixteen files:

| Width | Ligatures | Nerd Fonts | Regular (400) | Bold (700) |
| --- | --- | --- | --- | --- |
| 1:2 | off | off | `UdonGothic-Regular.ttf` | `UdonGothic-Bold.ttf` |
| 1:2 | on (LG) | off | `UdonGothicLG-Regular.ttf` | `UdonGothicLG-Bold.ttf` |
| 3:5 | off | off | `UdonGothic35-Regular.ttf` | `UdonGothic35-Bold.ttf` |
| 3:5 | on (LG) | off | `UdonGothic35LG-Regular.ttf` | `UdonGothic35LG-Bold.ttf` |
| 1:2 | off | on (NF) | `UdonGothicNF-Regular.ttf` | `UdonGothicNF-Bold.ttf` |
| 1:2 | on (LG) | on (NF) | `UdonGothicNFLG-Regular.ttf` | `UdonGothicNFLG-Bold.ttf` |
| 3:5 | off | on (NF) | `UdonGothic35NF-Regular.ttf` | `UdonGothic35NF-Bold.ttf` |
| 3:5 | on (LG) | on (NF) | `UdonGothic35NFLG-Regular.ttf` | `UdonGothic35NFLG-Bold.ttf` |

`release/UdonGothic-Regular.ttf` is a checked-in sample. The commands below write the sixteen files under `build/` and do not replace that sample. A push to `main` builds them again and publishes them on the GitHub Release named by `VERSION` in `build.ini` (currently `v0.1.0`). A later push of the same version replaces that release when that commit is still the tip of `main`. A run for an older commit leaves the release alone. If the version tag points at another commit, the job deletes that tag before creating the release. Pull requests build the fonts and upload them as workflow artifacts, and do not publish a release.

## Thanks

- [yuru7/udev-gothic](https://github.com/yuru7/udev-gothic) — the build and release automation this project is based on. SIL Open Font License 1.1.
- [anomalyco/openmono](https://github.com/anomalyco/openmono) — Latin and the other non-Japanese letters. SIL Open Font License 1.1. [OFL.txt](https://github.com/anomalyco/openmono/blob/main/OFL.txt). Copyright (c) 2015–2026 Renzhi Li (Belleve Invis), Copyright (c) 2025 Ahmed Hatem, Copyright (c) 2026 Anomaly.
- [BIZ UD Gothic](https://github.com/googlefonts/morisawa-biz-ud-gothic) — Japanese, from Morisawa and the BIZ UDGothic project, also on [Google Fonts](https://fonts.google.com/specimen/BIZ+UDGothic). SIL Open Font License 1.1. The upstream license header still names `googlefonts/morisawa-biz-ud-mincho`; that file is kept as published.
- [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) — `SymbolsNerdFont-Regular.ttf` from the Symbols Only package, release `v3.5.1`. The NF cuts merge those glyphs. See [source/LICENSE-NerdFonts.txt](source/LICENSE-NerdFonts.txt).

## Build

FontForge `20230101`, Python `>= 3.12`.

```sh
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
fontforge -lang=py -script fontforge_script.py
fontforge -lang=py -script fontforge_script.py --liga --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --35 --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --35 --liga --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --nerd-font --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --nerd-font --liga --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --35 --nerd-font --do-not-delete-build-dir
fontforge -lang=py -script fontforge_script.py --35 --nerd-font --liga --do-not-delete-build-dir
.venv/bin/python fonttools_script.py -
.venv/bin/python fonttools_script.py LG-
.venv/bin/python fonttools_script.py 35-
.venv/bin/python fonttools_script.py 35LG-
.venv/bin/python fonttools_script.py NF-
.venv/bin/python fonttools_script.py NFLG-
.venv/bin/python fonttools_script.py 35NF-
.venv/bin/python fonttools_script.py 35NFLG-
```

`--debug` still stops after Regular, which is what the VS Code launch uses. On Windows, `make.ps1` runs the same eight option sets, then moves the TTFs into `release_files/`.

[`.github/workflows/build.yml`](.github/workflows/build.yml) runs that pair on Ubuntu. On a push to `main` it creates or replaces the GitHub Release for `VERSION` and uploads the sixteen TTFs and `LICENSE`, and only when that commit is still the tip of `main`.

`source/BIZUDGothic-Regular.ttf` and `source/BIZUDGothic-Bold.ttf` are BIZ UDGothic v1.051. `source/OpenMono-Regular.ttf` and `source/OpenMono-Bold.ttf` are OpenMono Normal at commit `6a91729`, not Condensed, Nerd, or Kinky. `source/SymbolsNerdFont-Regular.ttf` is Nerd Fonts Symbols Only `v3.5.1`.

## License

SIL Open Font License 1.1. See [LICENSE](LICENSE), [source/OFL-OpenMono.txt](source/OFL-OpenMono.txt), [source/OFL-BIZUDGothic.txt](source/OFL-BIZUDGothic.txt), and [source/LICENSE-NerdFonts.txt](source/LICENSE-NerdFonts.txt). You can use, study, modify, and redistribute the font. Do not sell the font by itself. The family name is Udon Gothic.
