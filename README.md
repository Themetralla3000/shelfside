<div align="center">

<img src="linux/shelfside.png" width="128" alt="">

# Shelfside

**A CD player for ripped CDs**

<a href="../../releases/latest"><img src="https://img.shields.io/badge/Linux-2f8a8c?style=flat-square&logo=linux&logoColor=white" alt="Linux"></a>
<a href="../../releases/latest"><img src="https://img.shields.io/badge/Windows-2f8a8c?style=flat-square" alt="Windows"></a>
<a href="../../releases/latest"><img src="https://img.shields.io/badge/Android-2f8a8c?style=flat-square&logo=android&logoColor=white" alt="Android"></a>
<a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50-ef6a1f?style=flat-square&logo=flutter&logoColor=white" alt="Made with Flutter"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-ef6a1f?style=flat-square" alt="GPL-3.0 license"></a>

[Website](https://shelfside.arnauencina.com) · [Download](../../releases/latest) · [Features](#features) · [Install](#install) · [Build](#build)

<img src="site/public/img/home.webp" width="900" alt="The library, with an album playing">

</div>

It plays the music you have in folders and keeps the rest of the CD too: the
cover, the back, the booklet and the disc, which spins while it plays. If you
don't have the pictures, it downloads them.

<table>
  <tr>
    <td width="33%"><img src="site/public/img/album.webp" alt="An album and its disc"></td>
    <td width="33%"><img src="site/public/img/player-1.webp" alt="The full player"></td>
    <td width="33%"><img src="site/public/img/edit.webp" alt="Editing an album"></td>
  </tr>
  <tr>
    <td align="center">Covers, backs and booklets</td>
    <td align="center">Full screen player</td>
    <td align="center">Downloads the artwork</td>
  </tr>
</table>

<p align="center">
  <img src="site/public/img/phone-1.webp" width="24%" alt="The library on a phone">
  <img src="site/public/img/phone-2.webp" width="24%" alt="An album on a phone">
  <img src="site/public/img/phone-3.webp" width="24%" alt="The player on a phone">
  <img src="site/public/img/phone-4.webp" width="24%" alt="The queue on a phone">
</p>

<p align="center"><sub>The covers come from Wikimedia Commons, where they are listed as public domain. The discs are drawn for the pictures.</sub></p>

## Features

- Downloads the cover, the back, the booklet and the disc of your albums
- Reads a folder of music: FLAC, MP3, M4A, Ogg, Opus, WAV, AIFF and APE
- Turns an album over to see its back, and leafs through the scanned booklet
- Three styles for the full player: the disc, the open case or a still cover
- Playlists saved as `.m3u8`, a queue you can reorder, and a radio button that
  shuffles everything
- Controls from the system and media keys, on Linux and Android
- Remembers the queue and the position between starts

## Artwork

Press **Add album**, or **Find artwork** on an album that has something missing.
The app looks for it on [MusicBrainz](https://musicbrainz.org) and shows the
editions it finds, with the pictures each one has in the [Cover Art Archive](https://coverartarchive.org).
Choose yours and it downloads the cover, the back and the booklet, and cuts the
disc out of its photo so it can spin.

It depends on somebody having scanned that CD. If nobody has, you can add your
own pictures.

## Install

Download it from the [latest release](../../releases/latest):

- **Linux**: extract the archive and run `shelfside`, or `install.sh` to add it
  to your applications menu. It needs GTK 3 and libmpv.
- **Windows**: extract the archive and run `shelfside.exe`. The app is not signed,
  so Windows warns about it the first time.
- **Android**: install the APK. It asks for access to all files, because it
  reads the covers and saves the playlists next to the music. SD cards are not
  supported yet.

## The library

Any layout of folders works, and one folder per album is best:

```
Music/
  Artist - Album (1999)/
    01 - Track.flac
    cover.jpg
    back.jpg
    disc.webp            the disc, cut out with a transparent background
    scans/01-Booklet.jpg
    album.json           written by the editor
  playlists/
```

Only the tracks are required. The player never changes the audio files: what
you edit goes to `album.json`.

## Build

It needs Flutter 3.50 or newer.

```
flutter pub get
flutter run -d linux
```

On Linux install `clang`, `cmake`, `ninja`, `pkg-config` and the development
packages of GTK 3 and libmpv. Android needs JDK 17 and its SDK.

Pushing a tag like `v1.0.0` builds every version into a draft release.

## The code

| Folder | What it has |
| --- | --- |
| `lib/src/domain` | Tracks, albums, playlists and releases |
| `lib/src/application` | Scanning the library, finding releases, writing albums |
| `lib/src/service` | The player, the session, the library and the system controls |
| `lib/src/ui` | The pages, over a small set of own widgets in `ui/kit` |
| `site` | The website |

The sound comes from [media_kit](https://github.com/media-kit/media-kit) and
libmpv. The interface uses no Material widgets.

## License

[GPL-3.0](LICENSE). The Archivo font has its own
[license](assets/fonts/OFL.txt).
