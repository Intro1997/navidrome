// +build ios

package local

import "github.com/rjeczalik/notify"

// iOS do not have FSEvents, so we remove it!
const WatchEvents = notify.All
