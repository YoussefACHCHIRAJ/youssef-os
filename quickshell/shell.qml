//@ pragma UseQApplication
import QtQuick
import Quickshell
import "bar"
import "panels"

// Entry point: a bar on every monitor, plus the panel overlay
// (popovers, control center) that opens on one monitor at a time.
ShellRoot {
    Variants {
        model: Quickshell.screens
        Bar {}
    }
    Variants {
        model: Quickshell.screens
        Overlay {}
    }
    Toasts {}
}
