# Manual calculator key setup

The application does not register a global key or alter desktop settings.
Before assigning a key, inspect existing bindings, record any binding you choose
to replace, and restore it when undoing your change. Some keyboards, firmware,
drivers or desktop services intercept the calculator key; it may be named
`XF86Calculator` or report a different key. A normal unused key combination is
an alternative. Repeated presses currently open multiple windows.

## Hyprland

Practical evidence on Hyprland 0.57.2: native Wayland app ID is
`io.github.Franek2009.OpenCalculator`; XWayland class is `OpenCalculator`.
The Lua rule below was verified in an isolated Hyprland 0.57.2 session on a virtual
1920×1080 monitor at scale 1: the refreshed 480×560 floating window was centered.
The minimum is 420×480. On a smaller logical monitor or with the scientific
shelf open, the window may need more space; verify the result on your setup.
The physical binding with the earlier executable name was previously tested by the project user on Hyprland
0.57.2; it was not retested during this change.

Inspect `hyprctl binds` for `XF86Calculator` and `hyprctl clients` for your
window class. If the key is free, add this to your Lua configuration:

```lua
hl.bind("XF86Calculator", hl.dsp.exec_cmd("open-calculator"))
hl.window_rule({
    match = { class = "^(io[.]github[.]Franek2009[.]OpenCalculator|OpenCalculator)$" },
    float = true, center = true, size = { 480, 560 },
})
```

Reload the configuration and test on each monitor; existing rules may override
these. To undo, remove the entries you added, restore any prior binding and
reload. Older hyprlang configurations use different syntax; consult the wiki
for the installed version. [Binds](https://wiki.hypr.land/0.57.0/configuring/core/binds/),
[window rules](https://wiki.hypr.land/0.57.0/configuring/core/rules/window-rules/).

## KDE Plasma

Documentation-based; not tested in this change. In System Settings → Keyboard →
Shortcuts, add the installed Open Calculator application if needed, select its launch
action, then choose a custom shortcut and press the key. Plasma versions differ
in labels and the location of the application-add button. Review any conflict
before accepting it. Remove the custom shortcut in the same panel and restore
any previous assignment. [KDE shortcuts](https://docs.kde.org/stable_kf6/en/plasma-desktop/plasma-desktop/shortcuts.html).

## GNOME

Documentation-based; not tested in this change. In Settings → Keyboard → View
and Customize Shortcuts → Custom Shortcuts, add a shortcut named Open Calculator with
command `open-calculator`, then press the desired key. Names differ by GNOME
version. If a conflict is shown, choose whether to replace it only after recording
it. Remove the custom shortcut and restore the previous assignment to undo.
[GNOME keyboard shortcuts](https://help.gnome.org/gnome-help/keyboard-shortcuts-set).

## Xfce

Documentation-based; not tested in this change. Open Settings → Keyboard →
Application Shortcuts, choose Add, enter `open-calculator`, and press the key.
Inspect existing entries first; confirm any conflict only if you intend to replace
it. Remove the new entry and restore the previous one to undo. Labels vary by
version. [Xfce keyboard settings](https://docs.xfce.org/xfce/xfce4-settings/keyboard).

## Windows

Documentation-based; not tested with a physical calculator key. In PowerToys →
Keyboard Manager → Remap a shortcut, add an input using the detected key and
select **Run program** with the installed path
`%LOCALAPPDATA%\Programs\OpenCalculator\bin\OpenCalculator.exe` (expand it or
browse to the executable if the editor does not expand variables). Check existing
mappings and system/vendor bindings first. If the key cannot be detected or run
program is unavailable in your PowerToys version, use another shortcut or the
keyboard vendor's tool. Remove the mapping to undo and restore any previous one.
PowerToys must be running with Keyboard Manager enabled; it is optional and not
installed or started by Open Calculator. [Microsoft PowerToys](https://learn.microsoft.com/en-us/windows/powertoys/keyboard-manager).
