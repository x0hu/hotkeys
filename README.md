# hotkeys

Clipboard-to-URL shortcuts kept consistent between the Windows PC (AutoHotkey v1) and the Mac (Hammerspoon).

| File | Machine | Runs from |
|---|---|---|
| `windows/main.ahk` | Windows PC | `%USERPROFILE%\hotkeys\windows\main.ahk` |
| `init.lua` | Mac | `~/.hammerspoon/init.lua` (this repo is `~/.hammerspoon`) |

**`windows/main.ahk` is the reference.** `init.lua` mirrors its shortcuts by hand.
Not mirrored on purpose: the AHK hotstrings (`ethad`, `[[`, `ark`, `twit`, `blockscan`) stay Windows-only.
Mac-only: Option+V (dextools tron).

## Setup

### Windows

Nothing to configure for Caps Lock. `main.ahk` turns its toggle off (`SetCapsLockState, AlwaysOff`) and uses it as a modifier.
Needs AutoHotkey v1.

### Mac: Caps Lock needs Karabiner-Elements (required)

Hammerspoon can't use Caps Lock as a modifier on its own. Karabiner-Elements turns Caps Lock into
**Control+Option+Shift**, and every Caps Lock shortcut in `init.lua` is bound to that combination.
Without this rule, the Caps Lock and Caps Lock+Cmd keyboard maps (dexscreener, elysium, gmgn) do nothing. All other shortcuts still work.

1. Install Hammerspoon and Karabiner-Elements:
   `brew install --cask hammerspoon karabiner-elements`
2. Open Karabiner-Elements and allow what macOS asks for: the driver extension, plus Input Monitoring and Accessibility.
3. Add this rule. Either paste it into the `"rules"` list under `complex_modifications` in `~/.config/karabiner/karabiner.json`,
   or save it as a file in `~/.config/karabiner/assets/complex_modifications/` and enable it under **Complex Modifications → Add rule**.

```json
{
  "description": "Caps Lock → Control+Option+Shift (for Hammerspoon hotkeys)",
  "manipulators": [
    {
      "type": "basic",
      "from": { "key_code": "caps_lock", "modifiers": { "optional": ["any"] } },
      "to": [{ "key_code": "left_shift", "modifiers": ["left_control", "left_option"] }]
    }
  ]
}
```

Once this rule is on, Caps Lock no longer turns capitals on and off, the same as on Windows.
Hold it like a modifier: Caps Lock+1 sends Control+Option+Shift+1.
Pressing Option as well changes nothing, because Option is already included. That is why Windows Caps Lock+Alt+E is Caps Lock+E on the Mac.

4. Open Hammerspoon, allow Accessibility when asked, and make sure `~/.hammerspoon` is this repo.

## Keyboard map

Every shortcut opens the site with the clipboard contents. Blue keys match `main.ahk`. Amber dashed keys are Mac-only.
The images are drawn from `init.lua`. After changing it, run `python3 tools/keyboard.py` to redraw them.

![Option / Alt](docs/keys-option.svg)
![Cmd+Shift / Alt+Shift letters](docs/keys-cmd-shift.svg)
![Option+Shift / Alt+Shift numbers](docs/keys-option-shift.svg)
![Caps Lock](docs/keys-capslock.svg)
![Caps Lock+Cmd / Ctrl+Alt](docs/keys-capslock-cmd.svg)

## Key mapping (AHK → Mac)

On the Mac, Karabiner-Elements turns Caps Lock into Control+Option+Shift.

| AHK (Windows) | Mac | Hammerspoon modifiers | Used for |
|---|---|---|---|
| `+!letter` Shift+Alt+letter | Cmd+Shift+letter | `{"cmd","shift"}` | explorers |
| `!letter` Alt+letter | Option+letter | `{"alt"}` | solscan, x, farcaster… |
| `!1`–`!4` Alt+number | Option+number | `{"alt"}` | gmgn / basedbot |
| `^!1`–`^!5` Ctrl+Alt+number | Caps Lock+Cmd+number | `{"cmd","shift","alt","ctrl"}` | gmgn |
| `+!1`–`+!5` Shift+Alt+number | Option+Shift+number | `{"alt","shift"}` | defined.fi (Cmd+Shift+3/4/5 are macOS screenshots) |
| `CapsLock & 1`–`5` | Caps Lock+number | `{"alt","shift","ctrl"}` | dexscreener |
| `#If GetKeyState("CapsLock","P")` + `!e` | Caps Lock(+Option)+E | `{"alt","shift","ctrl"}` | elysium |
| `!a` KeyWait double-tap | Option+A, 0.35 s | 5th table field | single: arc.etherscan · double: snowscan |

Caps Lock already includes Option on the Mac, so Caps Lock+X and Caps Lock+Option+X are the same shortcut there.
Never give AHK both `CapsLock & x` and Caps Lock+Alt+x with different targets.

## Updating

**Changed on Windows:** edit `windows\main.ahk`, reload AHK, then
`git commit -am "describe change"` and `git push`.
On the Mac: `git pull`, mirror the change into `init.lua` (it reloads itself), run `python3 tools/keyboard.py`, commit, push.

**Changed on the Mac:** edit `init.lua` (Hammerspoon reloads automatically), run `python3 tools/keyboard.py`, commit, push.
If Windows should have it too, edit `windows/main.ahk` in the same commit; on the PC run `git pull` and reload AHK.

Each machine runs its local copy, so shortcuts work offline. Git is only needed to sync.
