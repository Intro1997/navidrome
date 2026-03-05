# Build for JailBreak iOS Device

## Environment

1. iOS Devices:

- ldid: set permission to navidrome.
- wget/curl: download navidrome built in macOS.
- ssh (optional): operation your iOS devices on your macOS terminal.

2. macOS:

- xcode toolchain: You have to use it compile iOS version navidrome.
- [DyldExtractor](https://github.com/arandomdev/DyldExtractor): extract ios system library from `dyld_shared_cache_arm64e`.

NOTE: Default cmake compile options in `ios_build.sh` file are used for **iPhone iOS15.x**:

```bash
export SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)
# ...
export CGO_CFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0 -I$TAGLIB_PATH/include"
export CGO_CXXFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0"
export CGO_LDFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0 -L$TAGLIB_PATH/lib -ltag -lstdc++"
```

## Build

Please mind whether these options about device and system info are applicable to your device.

If you have checked your device and cmake compile options, you can continue to following steps:

1. A jailbreak iOS device and a devices running macOS.
2. On your iOS devices, go to `/System/Library/Caches/com.apple.dyld`, dump `dyld_shared_cache_arm64e` to your macOS.
3. Use [DyldExtractor](https://github.com/arandomdev/DyldExtractor) to get iOS dylib and Framework file. For example `dyldex_all /path/to/dyld_shared_cache_arm64e`
4. Copy needed libraries and frameworks to following location:

```
/var/jb/usr/lib/libc++.1.dylib
/var/jb/usr/lib/libz.1.dylib
/var/jb/usr/lib/libresolv.9.dylib
/var/jb/usr/lib/libSystem.B.dylib
/var/jb/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation
/var/jb/System/Library/Frameworks/Security.framework/Security
```

5. Clone `https://github.com/Intro1997/taglib` and change branch to `for_jb_ios`, build taglib according to README. After that, put taglib product in to `taglib_release` folder.
6. Run `ios_build.sh` shell, then you can get `navidrome_ios`, push it to your iOS devices!
7. To config priorities of `navidrome_ios`, you need saving following code to `p.xml`:

```xml
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.network.client</key>
    <true/>
    <key>com.apple.security.network.server</key>
    <true/>
    <key>com.apple.private.security.no-container</key>
    <true/>
    <key>com.apple.private.security.storage.AppDataContainers</key>
    <true/>
    <key>platform-application</key>
    <true/>
    <key>com.apple.private.security.no-sandbox</key>
    <true/>
</dict>
</plist>
```

then run `ldid -Sp.xml navidrome_ios`.

8. Finally, you can try to config your `navidrome.toml` then run the server!

## Daemon

Navidrome server is always suspended when terminal app moved to the backend. It's better to create daemon to make navidrome server running in backend!

Use `navidrome` app directly will start server failed, so we use shell script to start server. Create `start_navidrome.sh` in the same folder as `navidrome` app, and fill with following code:

> NOTE: replace `/var/jb/var/mobile/Software/navidrome/data` and `/var/mobile/Containers/Shared/AppGroup/DC07C158-61D0-4CB1-80F1-EA06D2526467/File Provider Storage/music` with your own path!

```bash
#!/var/jb/bin/zsh
/var/jb/var/mobile/Software/navidrome/navidrome_ios --datafolder /var/jb/var/mobile/Software/navidrome/data --musicfolder '/var/mobile/Containers/Shared/AppGroup/DC07C158-61D0-4CB1-80F1-EA06D2526467/File Provider Storage/music'
```

create `/var/jb/Library/LaunchDaemons/com.navidrome.server.plist` file, fill with following code:

> NOTE: you should replace `/var/jb/var/mobile/Software/navidrome/start_navidrome.sh`, `/var/jb/var/mobile/Software/navidrome/daemon_out.log` and `/var/jb/var/mobile/Software/navidrome/daemon_err.log` with your real shell script path!

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.navidrome.server</string>

    <key>ProgramArguments</key>
    <array>
        <string>/var/jb/bin/sh</string>
        <string>/var/jb/var/mobile/Software/navidrome/start_navidrome.sh</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>UserName</key>
    <string>root</string>

    <key>WorkingDirectory</key>
    <string>/var/jb/var/mobile/Software/navidrome</string>

    <key>EnvironmentVariables</key>
    <dict>
        <key>DYLD_LIBRARY_PATH</key>
        <string>/var/jb/usr/lib:/usr/lib</string>
        <key>PATH</key>
        <string>/var/jb/usr/bin:/var/jb/bin:/usr/bin:/bin</string>
    </dict>

    <key>POSIXSpawnType</key>
    <string>Interactive</string>

    <key>StandardOutPath</key>
    <string>/var/jb/var/mobile/Software/navidrome/daemon_out.log</string>
    <key>StandardErrorPath</key>
    <string>/var/jb/var/mobile/Software/navidrome/daemon_err.log</string>
</dict>
</plist>
```

Use following code to start/check/stop server:

```bash
# start server
$ sudo launchctl load /var/jb/Library/LaunchDaemons/com.navidrome.server.plist
# check server
$ launchctl list | grep navidrome
# stop server
$ sudo launchctl unload /var/jb/Library/LaunchDaemons/com.navidrome.server.plist
```

> NOTE: if the check result has negative number at second column of output info, you can check `StandardErrorPath` that you specified in plist. You can also find report in iOS Settings -> Privacy & Security -> Analytics & Improvements -> Analytics Data. Then you can grep with `navidrome`.

<a href="https://www.navidrome.org"><img src="resources/logo-192x192.png" alt="Navidrome logo" title="navidrome" align="right" height="60px" /></a>

# Navidrome Music Server &nbsp;[![Tweet](https://img.shields.io/twitter/url/http/shields.io.svg?style=social)](https://twitter.com/intent/tweet?text=Tired%20of%20paying%20for%20music%20subscriptions%2C%20and%20not%20finding%20what%20you%20really%20like%3F%20Roll%20your%20own%20streaming%20service%21&url=https://navidrome.org&via=navidrome)

[![Last Release](https://img.shields.io/github/v/release/navidrome/navidrome?logo=github&label=latest&style=flat-square)](https://github.com/navidrome/navidrome/releases)
[![Build](https://img.shields.io/github/actions/workflow/status/navidrome/navidrome/pipeline.yml?branch=master&logo=github&style=flat-square)](https://nightly.link/navidrome/navidrome/workflows/pipeline/master)
[![Downloads](https://img.shields.io/github/downloads/navidrome/navidrome/total?logo=github&style=flat-square)](https://github.com/navidrome/navidrome/releases/latest)
[![Docker Pulls](https://img.shields.io/docker/pulls/deluan/navidrome?logo=docker&label=pulls&style=flat-square)](https://hub.docker.com/r/deluan/navidrome)
[![Dev Chat](https://img.shields.io/discord/671335427726114836?logo=discord&label=discord&style=flat-square)](https://discord.gg/xh7j7yF)
[![Subreddit](https://img.shields.io/reddit/subreddit-subscribers/navidrome?logo=reddit&label=/r/navidrome&style=flat-square)](https://www.reddit.com/r/navidrome/)
[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-v2.0-ff69b4.svg?style=flat-square)](CODE_OF_CONDUCT.md)
[![Gurubase](https://img.shields.io/badge/Gurubase-Ask%20Navidrome%20Guru-006BFF?style=flat-square)](https://gurubase.io/g/navidrome)

Navidrome is an open source web-based music collection server and streamer. It gives you freedom to listen to your
music collection from any browser or mobile device. It's like your personal Spotify!

**Note**: The `master` branch may be in an unstable or even broken state during development.
Please use [releases](https://github.com/navidrome/navidrome/releases) instead of
the `master` branch in order to get a stable set of binaries.

## [Check out our Live Demo!](https://www.navidrome.org/demo/)

**Any feedback is welcome!** If you need/want a new feature, find a bug or think of any way to improve Navidrome,
please file a [GitHub issue](https://github.com/navidrome/navidrome/issues) or join the discussion in our
[Subreddit](https://www.reddit.com/r/navidrome/). If you want to contribute to the project in any other way
([ui/backend dev](https://www.navidrome.org/docs/developers/),
[translations](https://www.navidrome.org/docs/developers/translations/),
[themes](https://www.navidrome.org/docs/developers/creating-themes)), please join the chat in our
[Discord server](https://discord.gg/xh7j7yF).

## Installation

See instructions on the [project's website](https://www.navidrome.org/docs/installation/)

## Cloud Hosting

[PikaPods](https://www.pikapods.com) has partnered with us to offer you an
[officially supported, cloud-hosted solution](https://www.navidrome.org/docs/installation/managed/#pikapods).
A share of the revenue helps fund the development of Navidrome at no additional cost for you.

[![PikaPods](https://www.pikapods.com/static/run-button.svg)](https://www.pikapods.com/pods?run=navidrome)

## Features

- Handles very **large music collections**
- Streams virtually **any audio format** available
- Reads and uses all your beautifully curated **metadata**
- Great support for **compilations** (Various Artists albums) and **box sets** (multi-disc albums)
- **Multi-user**, each user has their own play counts, playlists, favourites, etc...
- Very **low resource usage**
- **Multi-platform**, runs on macOS, Linux and Windows. **Docker** images are also provided
- Ready to use binaries for all major platforms, including **Raspberry Pi**
- Automatically **monitors your library** for changes, importing new files and reloading new metadata
- **Themeable**, modern and responsive **Web interface** based on [Material UI](https://material-ui.com)
- **Compatible** with all Subsonic/Madsonic/Airsonic [clients](https://www.navidrome.org/docs/overview/#apps)
- **Transcoding** on the fly. Can be set per user/player. **Opus encoding is supported**
- Translated to **various languages**

## Translations

Navidrome uses [POEditor](https://poeditor.com/) for translations, and we are always looking
for [more contributors](https://www.navidrome.org/docs/developers/translations/)

<a href="https://poeditor.com/"> 
<img height="32" src="https://github.com/user-attachments/assets/c19b1d2b-01e1-4682-a007-12356c42147c">
</a>

## Documentation

All documentation can be found in the project's website: https://www.navidrome.org/docs.
Here are some useful direct links:

- [Overview](https://www.navidrome.org/docs/overview/)
- [Installation](https://www.navidrome.org/docs/installation/)
  - [Docker](https://www.navidrome.org/docs/installation/docker/)
  - [Binaries](https://www.navidrome.org/docs/installation/pre-built-binaries/)
  - [Build from source](https://www.navidrome.org/docs/installation/build-from-source/)
- [Development](https://www.navidrome.org/docs/developers/)
- [Subsonic API Compatibility](https://www.navidrome.org/docs/developers/subsonic-api/)

## Screenshots

<p align="left">
    <img height="550" src="https://raw.githubusercontent.com/navidrome/navidrome/master/.github/screenshots/ss-mobile-login.png">
    <img height="550" src="https://raw.githubusercontent.com/navidrome/navidrome/master/.github/screenshots/ss-mobile-player.png">
    <img height="550" src="https://raw.githubusercontent.com/navidrome/navidrome/master/.github/screenshots/ss-mobile-album-view.png">
    <img width="550" src="https://raw.githubusercontent.com/navidrome/navidrome/master/.github/screenshots/ss-desktop-player.png">
</p>
