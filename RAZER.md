# Razer Naga V2 Pro and Razer Tartarus with Razers of Azeroth

Source text for the manual. Razers of Azeroth (formerly Nagas of Azeroth) by DinX.

Razers of Azeroth works on its own. Casters of Azeroth (rotation hint) and
Healers of Azeroth (hover keys) are optional: when they are loaded, Razers works with them.

## 1. Pick the plate

`/razer` (or Esc > Options > AddOns > **Razer**) > **Naga side plate**: None, 12 buttons, 6 buttons or 2 buttons. The Tartarus has its own bar (section 13).
The Razer bar, its keys and its pages change at once (after combat if you are fighting).
Type `/razer unlock` to drag the bar, `/razer lock` when done. Drag spells onto it like any action bar.

The panel shows a small picture of the plate with its keys. Commands: `/razer` or `/razers`
(settings; `/naga` and `/noa` still work), `/razer map` (the Razer map), `/razer test` (the test screen). `/coa naga` in
Casters of Azeroth still opens the test screen.

## 2. Synapse: the buttons and the keys they send

Synapse numbers the buttons of each side plate 1 to N. As your thumb sees the plate:

| Plate | Row 1 | Row 2 | Row 3 | Row 4 |
|---|---|---|---|---|
| 12 buttons (3 wide, 4 high) | 1 2 3 | 4 5 6 | 7 8 9 | 10 11 12 |
| 6 buttons (2 wide, 3 high) | 6 1 | 5 2 | 4 3 | |
| 2 buttons | 1 (mouse button 4) | 2 (mouse button 5) | | |

So on the 6-button plate the left column is 6 5 4 and the right column 1 2 3 (top to bottom).
Healers of Azeroth's click editor uses the same shapes and order.

In the panel, **Keys** says which key each button sends:

| Keys | Buttons 1 to 9 | 10 | 11 | 12 | 2-button plate |
|---|---|---|---|---|---|
| Standard (Synapse's default) | 1 to 9 | 0 | - | = | Mouse 4, Mouse 5 |
| Numpad | Num1 to Num9 | Num0 | Num- | Num+ | Mouse 4, Mouse 5 |
| Learned | what the learn mode recorded (section 8) | | | | |

**Numpad is recommended.** In Synapse, map button 1 to Num1, button 2 to Num2, and so on
(button 10 = Num0, 11 = Num-, 12 = Num+). Then the keyboard keys 1 to = stay your main
action bar, and Blizzard's bar paging (Shift + 1 to 6) never gets in the way.
Keep NumLock on.

With the standard keys, the keyboard keys 1 to = and the Naga send the same keys. While the
Razer bar is on, those keys press the Razer bar, not your main action bar. The add-on tells you
in chat which keys it takes over; turn the Razer bar off and they go back.

Each button sends exactly one key. Do not map a button to a macro or a key sequence.

The panel shows a small picture of the plate with the real key labels (Num1 style for numpad keys).

## 3. Hypershift: Shift, Ctrl and Alt pages

In Synapse, set a Hypershift layer where each button sends **Ctrl + the same key**
(for example Ctrl + Num7), and one with **Alt +** the same key if you want.

**Use Ctrl and Alt rather than Shift.** With NumLock on, Windows turns Shift + a numpad key into
another key (Shift + Num1 becomes End), so WoW never sees "Shift + Num1". That is why the
**Shift page** is off by default with numpad keys (or learned keys that are numpad keys); the
panel then shows a short note. With the standard keys Shift works, but Blizzard uses Shift + 1 to 6
for its bar pages (see below). You can still turn the Shift page on in the panel.

In the panel, **Shift, Ctrl and Alt: extra pages** must be on. Then:

- no modifier = page 1
- Shift = page 2 (when the Shift page is on)
- Ctrl = page 3
- Alt = page 4

The labels on the Razer bar show the page you are on (S7, C7, A7; with numpad keys N7, CN7, AN7).

### Blizzard's bar paging

Blizzard binds **Shift + 1 to 6** to its action bar pages (and Shift + mouse wheel to the
next/previous page). Pressed on the Naga, Shift + a side button would then switch your
main bar to another page. **Block bar-page switching on plate keys** (on by default) stops that
on the keys of your plate:

- Razer bar on with pages: Shift + key presses the Razer bar's Shift page.
- Pages off, or the Razer bar off: Shift + key does nothing.
- Keys that are not on your plate keep Blizzard's paging. Plate "None" or the option off: everything is as before.
- This only matters for the standard keys: numpad keys do not page.

The test screen and the Razer map show such keys in red: "Shift+1 switches your action bar page".

## 4. Healers of Azeroth: hover keys

With Healers of Azeroth loaded, the panel also shows its hover plate and its
**Shift, Ctrl and Alt** check. They are saved in Healers of Azeroth itself.
**Same plate and keys for Healers** (on by default) keeps both the same: plate, keys (learned keys
too) and the Shift page. Change one and the other follows. Healers of Azeroth also has its own
**Razer Razer keys** choice (standard or numpad) for people without Razers of Azeroth.

Healers keeps its hover spells per Synapse button number, so when you change the keys, what
button 3 did stays on button 3, whatever key it sends now.

## 5. Let Synapse switch to the WoW profile by itself

In Synapse, open the profile for WoW and link it to the game:
**Linked program: Wow.exe** (the WoW Forever client's executable).
Synapse then switches to this profile when the game window is active and back when you leave it.

## 6. Turn off repeat and turbo

For every button in the WoW profile: **Turbo off**, and no key repeat.
One press must send one key, once.

## 7. Never use multi-key macros

Do **not** use Synapse macros that send more than one key per press,
and no timed sequences. One press = one action. Anything else can count as
automation and put your account at risk of a ban. Razers of Azeroth itself
never casts anything for you: it only shows which key to press.

## 8. Check the setup with /razer test

Type `/razer test` (or **Test screen** in the panel or on the Razer map). You see the grid of your plate.

- Press each Naga button: its cell lights up and shows the key that arrived (with Shift, Ctrl or Alt)
  and what it does now (the spell on the Razer bar, a Blizzard key binding, or "nothing").
- Mouse buttons 4 and 5: click them over the test window.
- A **red** cell: that key also has a Blizzard key binding (the Razer bar wins while it is on),
  or Shift/Ctrl/Alt + that key switches Blizzard's action bar page.
- **Not on the plate**: a key arrived that does not belong to your plate. Check Synapse's mapping for that button.
- Your keys keep working while the screen is open; it never casts anything. Esc or X closes it.
- The test screen opens out of combat only.
- Each cell shows Synapse's button number in its corner.

### Learn my buttons

Not sure what Synapse sends? Click **Learn my buttons** (in the test screen or the panel).

- It asks "Press button 1 of 6", "Press button 2 of 6", ... in Synapse's order; the cell of that
  button lights up.
- Press that Naga button, without Shift, Ctrl or Alt. Mouse buttons 4 and 5: click them over the window.
- **Skip** leaves a button empty (it gets no key). **Esc** cancels; nothing is saved.
- If the same key arrives twice, it warns you and asks again for the same button.
- While learning, the keys stop at the window: nothing reaches your bars and nothing is cast.
- At the end the keys are saved for that plate and **Keys** switches to **Learned**.

## 9. The Razer map

Type `/razer map` (or **Razer map** in the panel or the test screen). It shows your plate as a grid,
with a tab per layer: Plain, Shift, Ctrl, Alt. Each cell shows the key, an icon and what the key does:

- **blue**: the Razer bar slot (spell, item or macro);
- **green**: the Healers of Azeroth hover spell (while your mouse is on a group frame);
- **grey**: Blizzard's own key binding, when neither of the above applies;
- **red** edge: a clash (a Blizzard binding under a Razer bar key, or bar paging).

The map only shows; it never casts and can be opened at any time, also in combat.
Without Healers of Azeroth it shows the Razer bar and Blizzard's bindings only.

## 10. The rotation hint (Casters of Azeroth)

When the spell Casters' rotation helper suggests is on the Razer bar, the hint shows its Razer key big
under the icon (for example `7` or `Shift 7`) and that Naga button glows.
Turn it off with **Razer key in the rotation hint**.

## 11. Export for the website and printing

The same map is saved per character, so the Windows uploader can read it after `/reload` or logout:
`WTF\Account\<account>\<realm>\<character>\SavedVariables\RazersOfAzeroth.lua`, variable
`NagasOfAzerothCharDB.map`. It is refreshed out of combat when the bar, the bindings or the plate
change, and at logout.

```lua
NagasOfAzerothCharDB.map = {
  plate = "12",              -- "none", "12", "6" or "2"
  keyset = "numpad",         -- "standard", "numpad" or "learned"
  buttons = {                -- Synapse button number -> WoW key (a skipped button is left out)
    [1] = "NUMPAD1", [2] = "NUMPAD2", ..., [10] = "NUMPAD0", [11] = "NUMPADMINUS", [12] = "NUMPADPLUS",
  },
  updated = 1763820000,      -- time() of the last refresh
  class = "SHAMAN",          -- class token
  layers = {                 -- [""] = plain, shift, ctrl, alt; only layers with cells
    [""] = {
      ["NUMPAD1"] = {        -- the WoW key: "1".."=", "NUMPAD1".."NUMPADPLUS", "BUTTON4", ...
        bar = "Healing Wave", barIcon = 136052,             -- Razer bar slot
        hover = "Lesser Healing Wave", hoverIcon = 136043,  -- Healers of Azeroth hover key
        bind = "ACTIONBUTTON1",                             -- Blizzard's own binding
        clash = true,                                       -- only with a clash
        note = "Shift+1 switches your action bar page",     -- only with a paging clash
      },
    },
    shift = { ... }, ctrl = { ... }, alt = { ... },
  },
}
```

All cell fields are optional; empty cells and empty layers are left out; icons are fileIDs.
The cells keep WoW key names. To place a cell on the plate, find its key in `buttons` (that gives
the Synapse button number) and the number in the plate's grid (section 2).

## 12. Coming from Casters of Azeroth

The Razer bar used to be part of Casters of Azeroth. Turn on **Razers of Azeroth** in the AddOns list;
on its first start for a character it takes over the plate, the bar settings and the bar position
from Casters. Spells stay where they were (the same action slots).

## 13. Razer Tartarus

The Tartarus is not a plate: it has **its own bar**, next to the Naga bar, so a Naga and a Tartarus work at the same time.
Turn it on with **Tartarus bar** (page Razer, section "Razer Tartarus"; off by default).

- Shape: like the keypad, 5, 5, 5 and 4 keys, the left column (01, 06, 11, 16) a little lower, as on the device.
- A second block in the same shape for the **Hypershift layer** (key 20, the thumb modifier), titled "Hypershift (key 20)".
  **Hypershift block (the thumb modifier, key 20)** hides or shows it (on by default).
- Labels: "1", "Q" and so on; the Hypershift block shows "H1", "HQ".
- Each key has its own button, with no page switching, so a key with Ctrl+Shift never lands on another layer.

Set these keys in Synapse (WoW binds none of them, and they never clash with a Naga, standard or numpad):

| Tartarus | Key | Hypershift layer |
|---|---|---|
| 01-05 | Ctrl+Shift+1 ... 5 | Alt+Ctrl+Shift+1 ... 5 |
| 06-10 | Ctrl+Shift+Q W E R T | Alt+Ctrl+Shift+Q W E R T |
| 11-15 | Ctrl+Shift+A S D F G | Alt+Ctrl+Shift+A S D F G |
| 16-19 | Ctrl+Shift+Z X C V | Alt+Ctrl+Shift+Z X C V |

Key 20 is Hypershift. That gives 38 spells.

Filling it: drag spells, items or macros onto the buttons; Shift-drag takes one off; a click while something is on the
cursor places it. No drops in combat. Saved per character. Move it with `/razer unlock` (frame "Tartarus bar").

With Casters of Azeroth the rotation hint also finds spells on the Tartarus bar ("Q" or "Hyper Q") and that button glows.

Not yet: the test screen and the Razer map do not show the Tartarus. Not tested in game yet.
Healers of Azeroth's hover keys do not use the Tartarus (that may come later).

## 14. Coming from Nagas of Azeroth

A script copies the folder and the saved settings (`NagasOfAzeroth.lua` becomes `RazersOfAzeroth.lua`)
and turns the add-on on for every character that had Nagas of Azeroth on. Run it with WoW closed.

## 15. Corsair G-keys

A bar for G1-G18 of a Corsair keyboard, in three series of six (blocks of 3 wide and 2 rows, titled "G1-G6: Ctrl+Shift + 1-6").
Each series sends 1 to 6 with its own modifier, which you set in iCUE: G1-G6 Ctrl+Shift, G7-G12 Alt+Ctrl+Shift, G13-G18 Alt+Shift
by default; other choices are Alt+Ctrl, Ctrl, Alt and Shift. Settings: page Razer, "Corsair G-keys": "Corsair G-key bar" (off by
default) and "G1-G6 / G7-G12 / G13-G18: modifier". Buttons show G1..G18; drag spells, items or macros on them, Shift-drag takes
one off, nothing can be dropped in combat. The rotation hint shows "G13" and that button glows. The test screen shows
"Corsair G13: <spell>"; the key map export includes it (map.corsair).

The keys may be the same as the Tartarus keys: then use only one of the two bars, a key goes to one bar only. The test screen
marks such a key as a conflict.

Keyboard behind a KVM switch: iCUE often doesn't see it there. Use the KVM's USB hub port instead of its keyboard port, or connect
it directly once, set G1-G18 and save them to the keyboard's onboard (hardware) profile, if it has one.

## 16. Action bar layouts

`/razer bars` (also `/razer balken`, or the button "Bar layouts" on the Razer panel, header "Action bar layouts") opens a
suggested layout for Blizzard's action bars: the main bar plus the three extra bars you see, 48 slots in all. It is written to
the action slots, so it works whatever draws them (Blizzard, ElvUI, Bartender4), and the Naga bar (slots 37-48) gets its share.

How it ranks: rotation spells first (Casters of Azeroth's rotation when it is loaded, else a built-in table per class and spec),
then groups: shocks, heals, cooldowns, fire/earth/water/air totems, weapon buffs and shields, utility and CC, other, items,
out of combat. The easiest keys come first: main bar 1-6, then the Naga plate keys, then main bar 7-12, then the other bars.

The preview: a blue border marks a slot that changes (a small icon shows what is there now), "N" marks a Naga plate key,
a yellow border with "L" a locked slot (right-click: it keeps what is there). Drag or click two slots to swap them.
"Suggest" makes a new proposal, "Apply" puts it on your bars, "Undo last apply" (or `/razer bars undo`) puts them back.
Apply and Undo work only out of combat; if a fight starts halfway, it stops and Undo restores the bars. Each apply first saves
your bars as "Before HH:MM"; the 5 newest of those are kept.

Saved layouts are per character and carry a spec tag ("Raid [Enhancement]"): save my bars, rename, load (into the preview;
higher ranks learned since are used), delete ("Sure? Click again"). A new spell (not a new rank) gets a small note with a
free slot: "Place it", "Not now", "Layouts". Setting: "Suggest a place for new spells" (on).

The Tartarus bar and the Corsair G-key bar are not touched. Nothing is cast; actions change only on your click.
