# SafariRedirect

A tiny macOS background app that acts as your **default browser** and ensures
every URL you click opens in a **new Safari window on the current desktop**,
working around the Safari bug that opens links in random existing windows/tabs.

## What it does

1. Registers itself as the default browser handler for `http` and `https`.
2. When any app opens a link it receives the URL via the standard
   `kAEGetURL` Apple Event.
3. Tells Safari via AppleScript to open a **new window** with the URL on the
   **currently active desktop** (the same space you clicked the link from).
4. Activates Safari to bring the new window to front.

No menu bar item — it runs in the background with a Dock icon.

## Requirements

* macOS 13 Ventura or later
* Xcode Command Line Tools (`xcode-select --install`)

## Build & install

```sh
make install
```

This builds the app, copies it to `~/Applications/SafariRedirect.app`, and launches it.

Then set it as your default browser:

1. Open **System Settings → Desktop & Dock**
2. Scroll to **Default web browser**
3. Select **SafariRedirect**

## First launch & permissions

The first time a URL is opened via AppleScript, macOS will ask:

> "SafariRedirect" wants access to control "Safari". Allow?

Click **OK** — this is the standard TCC prompt for Apple Events.

## Uninstall

```sh
make uninstall
```

This deregisters the app from Launch Services (removes it from the default
browser list), restores Safari as default, and removes the app bundle.

## Notes

### Why "new window" and not a tab?
The AppleScript `make new document` always creates a new window. If Safari
opens a tab instead, go to **Safari → Settings → Tabs** and set
"Open pages in tabs instead of windows" to **Never** or **Automatically**.

### Why the current desktop and not Desktop #1?
Opening on a specific desktop (e.g. Desktop #1) requires moving Safari's
window between Mission Control spaces after creation. macOS does not provide
a public API for this. The private CGS APIs (`CGSAddWindowsToSpaces`,
`SLSMoveWindowsToManagedSpace`) were investigated but only work for windows
owned by the calling process — not for Safari's windows. Moving windows
between spaces from a third-party app requires either SIP disabled (used by
tools like yabai) or injecting code into the Dock process. Neither is
acceptable here.

The practical workaround: keep Safari assigned to **All Desktops** in Mission
Control (right-click Safari in Dock → Options → All Desktops), or simply use
the current-desktop behavior.
