# Razers of Azeroth

Razer support for WoW Forever, by DinX: the Razer Naga side plates, and a bar of its own for the Razer Tartarus. Formerly **Nagas of Azeroth**. Works on its own, and fits the other "of Azeroth" add-ons (the rotation hint of Casters of Azeroth, the hover keys of Healers of Azeroth).

## What it does

- **Naga side plate**: none, 12 buttons (3 wide, 4 high), 6 buttons (2 wide, 3 high) or 2 buttons. The layouts follow Synapse's button numbers.
- **Keys** for the Naga: standard (1 to =), numpad (Num1 to Num+, recommended) or learned.
- **The Razer bar** (Naga): laid out like your plate, with Shift, Ctrl and Alt pages (the Shift page is off with numpad keys: NumLock turns Shift + Num into another key).
- **The Tartarus bar**: the Razer Tartarus has its own bar, so a Naga and a Tartarus work at the same time. Shaped like the keypad (5, 5, 5 and 4 keys, the left column a little lower), plus a second block for the Hypershift layer (key 20). Its own keys: Ctrl+Shift+1-5 / Q W E R T / A S D F G / Z X C V, and Alt+Ctrl+Shift+ the same keys for Hypershift: 38 spells, and WoW binds none of these keys.
- **The Corsair G-key bar**: G1-G18 of a Corsair keyboard in three series of six (blocks of 3 wide and 2 rows). Each series sends 1 to 6 with its own modifier, set by you in iCUE: by default G1-G6 Ctrl+Shift, G7-G12 Alt+Ctrl+Shift, G13-G18 Alt+Shift (other choices: Alt+Ctrl, Ctrl, Alt, Shift). Drag spells, items or macros on it; Shift-drag takes one off; not in combat. The rotation hint of Casters shows "G13" and that button glows. The test screen and the key map include it. Settings: page Razer, "Corsair G-keys": "Corsair G-key bar" (off by default) and one modifier choice per series.
- **Action bar layouts** (`/razer bars`, also `/razer balken`): a suggested layout for the main bar and the three extra bars you see (48 slots), for the spec you play. Rotation spells first (from Casters of Azeroth, else a built-in table per class and spec), then groups: shocks, heals, cooldowns, totems per element, weapon buffs and shields, utility and CC, items, out of combat. Easiest keys first: main bar 1-6, then the Naga plate keys, then main bar 7-12, then the other bars. The preview shows changes with a blue border; drag or click two slots to swap them, right-click locks a slot (it keeps what is there). Nothing changes until you click Apply, out of combat; each apply first saves your bars as "Before HH:MM" (the 5 newest are kept), and "Undo last apply" or `/razer bars undo` puts them back. Saved layouts per character with a spec tag: save, rename, load into the preview (higher ranks you learned since are used), delete with a second click. A new spell (not a new rank) gets a small note with a free slot: Place it / Not now / Layouts; setting "Suggest a place for new spells" (on). The Tartarus and Corsair bars are not touched.
- **Block bar-page switching** on plate keys (Shift + 1 to 6).
- **Test screen** (`/razer test`): which key arrives and what it does, with Synapse's button numbers, and **Learn my buttons** to record your own keys.
- **The Razer map** (`/razer map`): what every key does per layer: the Razer bar, Healers of Azeroth's hover heal, or Blizzard's binding; clashes in red.
- **With Casters of Azeroth**: the rotation hint shows the Razer key of the suggested spell, and that button glows.
- **With Healers of Azeroth**: the hover keys follow the same Naga plate and keys.
- **UI scale**: follows the one UI scale of all Addons of Azeroth, like ElvUI's: the slider "UI scale (all Addons of Azeroth)" in Casters of Azeroth (General, 60%-150%); without Casters, the same choice on this add-on's own settings page. Windows stay where they are when the scale changes. Frames you cast from rescale only after combat.

## Razer Tartarus in Synapse

| Tartarus | Key | Hypershift layer |
|---|---|---|
| 01-05 | Ctrl+Shift+1 ... 5 | Alt+Ctrl+Shift+1 ... 5 |
| 06-10 | Ctrl+Shift+Q W E R T | Alt+Ctrl+Shift+Q W E R T |
| 11-15 | Ctrl+Shift+A S D F G | Alt+Ctrl+Shift+A S D F G |
| 16-19 | Ctrl+Shift+Z X C V | Alt+Ctrl+Shift+Z X C V |

Key 20 is Hypershift. Drag spells, items or macros onto the buttons; Shift-drag takes one off; a click with something on the cursor places it (not in combat). Saved per character. Settings: page Razer, section "Razer Tartarus": "Tartarus bar" (off by default) and "Hypershift block" (on). With Casters of Azeroth the rotation hint also finds spells on the Tartarus bar ("Q" or "Hyper Q").

Not yet: the test screen and the Razer map do not show the Tartarus, and Healers of Azeroth's hover keys do not use it (that may come later). Not tested in game yet.

One press is one cast: never use Synapse macros that send more than one key per press. The add-on itself never casts anything. Details: `RAZER.md`.

## Corsair G-keys

The Corsair keys may be the same as the Tartarus keys (Ctrl+Shift+1 and so on). Then use only one of the two bars: a key goes to one bar only. The test screen marks such a key as a conflict, and the settings say so too.

Keyboard behind a KVM switch? iCUE often doesn't see it there, because the KVM pretends to be a plain keyboard. Plug it into the KVM's USB hub port instead of its keyboard port, or connect it directly once, set G1-G18 in iCUE and save them to the keyboard's onboard (hardware) profile, if your model has one.

## Coming from Nagas of Azeroth

A script copies the folder and the saved settings (`NagasOfAzeroth.lua` becomes `RazersOfAzeroth.lua`) and turns the add-on on for every character that had Nagas of Azeroth on. Run it with WoW closed.

## Commands

- `/razer` (or `/razers`; `/naga` and `/noa` still work): settings (the "Razer" panel)
- `/razer map`: the Razer map
- `/razer test`: the test screen
- `/razer unlock` / `/razer lock`: move the bar
- `/azeroth unlock` / `/azeroth lock`: without Casters of Azeroth, unlock or lock the frames of all Addons of Azeroth at once (the unlock above does the same then). Not in combat, not saved: after `/reload` everything is locked again. With Casters loaded, Casters' own lock applies, and `/azeroth unlock` unlocks that one.
- `/razer bars` (or `/razer balken`): action bar layouts; `/razer bars undo`: undo the last apply (out of combat)

---

# Razers of Azeroth (Nederlands)

Razer-ondersteuning voor de Razer Naga (zijplaten met 12, 6 of 2 knoppen) en de Razer Tartarus. Vroeger heette dit **Nagas of Azeroth**. Een Razer-balk met de indeling van je zijplaat, pagina's voor Shift, Ctrl en Alt, een testscherm met "Leer mijn knoppen" en de Razer-kaart. De Tartarus krijgt een **eigen balk** (5, 5, 5 en 4 toetsen, plus een blok voor de Hypershift-laag), zodat Naga en Tartarus tegelijk werken. Zet in Synapse 01–05 op Ctrl+Shift+1 tot 5, 06–10 op Ctrl+Shift+Q W E R T, 11–15 op Ctrl+Shift+A S D F G en 16–19 op Ctrl+Shift+Z X C V; toets 20 is Hypershift, met dezelfde toetsen plus Alt. Het testscherm en de Razer-kaart tonen de Tartarus nog niet; nog niet in het spel getest. Ook de G-toetsen van een Corsair-toetsenbord (G1-G18, drie reeksen van zes, elk 1-6 met een eigen modifier die je in iCUE instelt) krijgen een eigen balk; gebruik niet dezelfde toetsen als de Tartarus. Nieuw: **actiebalkindelingen** (`/razer bars` of `/razer balken`): een voorstel voor je hoofdbalk en drie extra balken, met je rotatie op de makkelijkste toetsen (hoofdbalk 1-6, dan de Naga-toetsen). Je ziet het eerst; Toepassen werkt alleen buiten een gevecht en bewaart je balken eerst als "Voor HH:MM" (`/razer bars undo` zet ze terug). Indelingen bewaren, hernoemen, laden en verwijderen per karakter; een nieuwe spreuk krijgt een briefje met een vrij vakje. De Tartarus- en Corsair-balk blijven zoals ze zijn.

Commando's: `/razer` (of `/razers`; `/naga` en `/noa` werken nog), `/razer map`, `/razer test`, `/razer unlock` / `/razer lock`, `/azeroth unlock` / `/azeroth lock` (zonder Casters: alle Addons of Azeroth tegelijk), `/razer bars` / `/razer bars undo`.

---
Font: Roboto (Apache License 2.0, see `media/LICENSE-Roboto.txt`).
