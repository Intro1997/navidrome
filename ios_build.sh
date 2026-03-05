#!/bin/zsh

if [ ! -d taglib_release ]; then
  echo "Error! Cannot find taglib folder! Please read README.md to fix it!"
  exit -1
fi

make setup
make build

export GOOS=ios
export GOARCH=arm64
# enable cgo to use `watch_events_ios.go` instead of `watch_event_darwin.go``
export CGO_ENABLED=1
export CGO_CFLAGS_ALLOW=--define-prefix
export TAGLIB_PATH=./taglib_release
export SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)

export CC=$(xcrun --sdk iphoneos --find clang)
export CXX=$(xcrun --sdk iphoneos --find clang++)

export CGO_CFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0 -I$TAGLIB_PATH/include"
export CGO_CXXFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0"
export CGO_LDFLAGS="-isysroot $SDK_PATH -arch arm64 -miphoneos-version-min=15.0 -L$TAGLIB_PATH/lib -ltag -lstdc++"

# remove `netgo` because go will find `/etc/resolv.conf` file to load DNS config, but in rootless jb, you cannot access
# this path! So we neet remove `netgo`
go build -o navidrome_ios \
-tags="ios,kqueue,osusergo,sqlite_fts5,sqlite_foreign_keys" \
-ldflags="-s -w -X github.com/navidrome_ios/navidrome_ios/consts.gitTag=v0.51.0" \
.

# the default path of iOS Framework and library are located in `/usr/lib/...` or `/System/Library/...` which cannot be accessed in rootless jb environment.
# so we replace them with `/var/jb/usr/lib` and `/var/jb/System/Library/` 
if [ -e navidrome_ios ]; then
  ./locate_with_ios_lib.sh
else
  echo "Error: generate navidrome_ios error!\n"
fi
