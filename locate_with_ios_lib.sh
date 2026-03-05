#!/bin/zsh
install_name_tool -change ./taglib/release/lib/libtag.2.dylib /var/jb/usr/lib/libtag.2.dylib ./navidrome_ios
install_name_tool -change /usr/lib/libc++.1.dylib /var/jb/usr/lib/libc++.1.dylib ./navidrome_ios
install_name_tool -change /usr/lib/libz.1.dylib /var/jb/usr/lib/libz.1.dylib ./navidrome_ios
install_name_tool -change /usr/lib/libresolv.9.dylib /var/jb/usr/lib/libresolv.9.dylib ./navidrome_ios
install_name_tool -change /usr/lib/libSystem.B.dylib /var/jb/usr/lib/libSystem.B.dylib ./navidrome_ios
install_name_tool -change /System/Library/Frameworks/CoreFoundation.framework/CoreFoundation /var/jb/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation ./navidrome_ios
install_name_tool -change /System/Library/Frameworks/Security.framework/Security /var/jb/System/Library/Frameworks/Security.framework/Security ./navidrome_ios
