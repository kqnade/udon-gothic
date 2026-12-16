# Udon Gothic

Udon Gothic is a programming font. Latin, Greek, Cyrillic, and the shared symbols come from [OpenMono](https://github.com/anomalyco/openmono). Japanese comes from [BIZ UD Gothic](https://github.com/googlefonts/morisawa-biz-ud-gothic).

The build is [UDEV Gothic](https://github.com/yuru7/udev-gothic) by yuru7, with OpenMono in the place of JetBrains Mono. Thank you to yuru7 for the FontForge and fontTools pipeline, the width rules, the visible ideographic space, and `make.ps1`. UDEV Gothic does not ship a GitHub Actions workflow. `make.ps1` is the release driver, and this repo keeps that script: the same option list, the same FontForge-then-fontTools steps, and the same `release_files/` layout.

This cut vendors Regular only. The commands below write `build/UdonGothic-Regular.ttf`. `release/UdonGothic-Regular.ttf` is the checked-in Regular, and those commands do not replace it. Bold, italic, ligatures, the 3:5 width, JPDOC, and Nerd Fonts stay in `make.ps1` and are not built here.

## Thanks

- [yuru7/udev-gothic](https://github.com/yuru7/udev-gothic) — the build and release automation this project is based on. SIL Open Font License 1.1.
- [anomalyco/openmono](https://github.com/anomalyco/openmono) — Latin and the other non-Japanese letters. SIL Open Font License 1.1. [OFL.txt](https://github.com/anomalyco/openmono/blob/main/OFL.txt). Copyright (c) 2015–2026 Renzhi Li (Belleve Invis), Copyright (c) 2025 Ahmed Hatem, Copyright (c) 2026 Anomaly.
- [BIZ UD Gothic](https://github.com/googlefonts/morisawa-biz-ud-gothic) — Japanese, from Morisawa and the BIZ UDGothic project, also on [Google Fonts](https://fonts.google.com/specimen/BIZ+UDGothic). SIL Open Font License 1.1. The upstream license header still names `googlefonts/morisawa-biz-ud-mincho`; that file is kept as published.

## Build

FontForge `20230101`, Python `>= 3.12`.

```sh
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
fontforge -lang=py -script fontforge_script.py --debug
.venv/bin/python fonttools_script.py
```

`--debug` stops after Regular, which is the style this tree can build. On Windows, `make.ps1` is the full driver from UDEV Gothic. It calls `ffpython` and then `fonttools_script.py` for each variant, then moves the TTFs into `release_files/`. Those other variants need source files that are not in this cut.

[`.github/workflows/build.yml`](.github/workflows/build.yml) runs that same FontForge-then-fontTools pair on Ubuntu, for the default 1:2 Regular build, and uploads the TTF.

`source/BIZUDGothic-Regular.ttf` is BIZ UDGothic v1.051. `source/OpenMono-Regular.ttf` is OpenMono Normal, not Condensed, Nerd, or Kinky.

## License

SIL Open Font License 1.1. See [LICENSE](LICENSE), [source/OFL-OpenMono.txt](source/OFL-OpenMono.txt), and [source/OFL-BIZUDGothic.txt](source/OFL-BIZUDGothic.txt). You can use, study, modify, and redistribute the font. Do not sell the font by itself. The family name is Udon Gothic.
