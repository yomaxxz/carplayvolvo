# Whose work this is

Android Auto+ (AAProdigy until 0.1.3) is under the GPL 3.0 (`LICENSE`), the licence of OpenAuto Prodigy, which it is made after.

| Part | By | Licence |
|---|---|---|
| Look and colours of the pages (`qml/`), the order and content of the messages in `core/aa.c` | [OpenAuto Prodigy](https://github.com/mrmees/openauto-prodigy) and [open-android-auto](https://github.com/mrmees/open-android-auto) (mrmees). Its C++ and Qt 6 cannot run on this unit, so this is written anew in C for it | GPL 3.0 |
| Also compared with | [aasdk](https://github.com/opencardev/aasdk) and [openauto](https://github.com/opencardev/openauto) (GPL 3.0), [Hyundai-Gen15-AA-Mod](https://github.com/kvonloraque/Hyundai-Gen15-AA-Mod) (GPL 3.0), [open-headunit](https://github.com/andreknieriem/open-headunit) | no code of theirs |
| `core/`, `src/`, `tests/`: the protocol core and everything that deals with the unit | SensusAuto, SensusMirror, RemoteLogger and Homebrew (aaayd); the HMI sequence follows sls13n's [sensus-sdk](https://github.com/sls13n/sensus-sdk) | here GPL 3.0 |
| The app's icon (`tools/icon.*`, and made from it `assets/*.png` but the turns, `qml/icons/app.png`) | after the logo of Android Auto, in other colours and with a plus. Google's logo is its trademark; this app is not Google's | |
| `qml/icons/`, except `app.png` | drawn from Google's [Material Symbols](https://github.com/google/material-design-icons) | Apache 2.0 |
| `src/letters.h` | pictures of letters from Google's [Roboto](https://github.com/googlefonts/roboto-2) Medium, and the signs of `qml/icons/` | Apache 2.0 |
| `assets/default-cert.pem`, `assets/default-key.pem` | the head unit certificate shipped with [aasdk](https://github.com/opencardev/aasdk) (`cert/headunit.crt`, `headunit.key`): a publicly available Android Auto head unit certificate, which aasdk's own notes call "not a secret". Google-issued to JVC Kenwood. The app shows it so a phone will connect; a user can override it with their own | as published by aasdk (GPL 3.0 project) |
| `third_party/bearssl/` | [BearSSL](https://bearssl.org) (Thomas Pornin), unmodified | MIT, see `third_party/bearssl/LICENSE.txt` |
| `third_party/ffmpeg/` | [FFmpeg](https://ffmpeg.org) 7.1.6 (the FFmpeg developers, see `third_party/ffmpeg/CREDITS`): its H.264 decoder, unmodified files. `ihu/h264/`, which puts it into the program, is ours | LGPL 2.1 or later, see `third_party/ffmpeg/COPYING.LGPLv2.1` |
| `ihu/openihu/` | [OpenIHU](https://github.com/x119/OpenIHU) (X119) | MIT, see `ihu/openihu/LICENSE` |

The one bundled certificate is aasdk's public, shared head unit certificate (above), not a secret and not taken from Volvo. No Volvo file or key, and no
private key of the car owner, is in it. "Android Auto" is a trademark of Google.
This project is not affiliated with any of them.
