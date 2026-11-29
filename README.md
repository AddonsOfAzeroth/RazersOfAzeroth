# Razers of Azeroth

Razer support for WoW Forever, by DinX: the Razer Naga side plates and the Razer Tartarus. Formerly **Nagas of Azeroth**. Works on its own, and fits the other "of Azeroth" add-ons (the rotation hint of Casters of Azeroth, the hover keys of Healers of Azeroth).

## What it does

- **Device**: none, a Naga side plate (12 buttons 3 wide and 4 high, 6 buttons 2 wide and 3 high, 2 buttons), or the **Razer Tartarus (19 keys)**, 5 wide and 4 high (01-05 / 06-10 / 11-15 / 16-19). The layouts follow Synapse's button numbers.
- **Keys**: standard (1 to =), numpad (Num1 to Num+, recommended for the Naga), or learned. For the Tartarus: **Numpad and F13 to F16**, or learned.
- **The Razer bar**: laid out like your device, with the device's keys bound to it. Shift, Ctrl and Alt pages on a Naga (the Shift page is off with numpad keys: NumLock turns Shift + Num into another key). Two layers on the Tartarus: plain and Ctrl (its thumb key, Synapse's Hypershift).
- **Block bar-page switching** on plate keys (Shift + 1 to 6).
- **Test screen** (`/razer test`): which key arrives and what it does, with Synapse's button numbers, and **Learn my buttons** to record your own keys.
- **The Razer map** (`/razer map`): what every key does per layer: the Razer bar, Healers of Azeroth's hover heal, or Blizzard's binding; clashes in red.
- **With Casters of Azeroth**: the rotation hint shows the Razer key of the suggested spell, and that button glows.
- **With Healers of Azeroth**: the hover keys follow the same device and keys.

## Razer Tartarus in Synapse

| Keys | What to set in Synapse |
|---|---|
| 01-10 | Num1 ... Num9, Num0 |
| 11-15 | Num-, Num+, Num*, Num/, Num. |
| 16-19 | F13, F14, F15, F16 |
| Modifier key | Hypershift; in the Hypershift layer the same 19 keys, each with Ctrl |

Why not Shift or Ctrl+Shift+letters: with NumLock on, Windows turns Shift + Num into End and the arrow keys, so WoW never sees it; and keys with a built-in modifier make the bar and Healers think a modifier layer is pressed. So: 19 keys WoW sees without a modifier, plus one Ctrl layer. Action slots on the Tartarus: plain 37-48 and 145-151, Ctrl 152-170; a Naga plate keeps its old pages.

Not tested in game yet: check with `/razer test` whether WoW Forever sees F13 to F16. If not, use the learn mode with other keys.

One press is one cast: never use Synapse macros that send more than one key per press. The add-on itself never casts anything. Details: `RAZER.md`.

## Coming from Nagas of Azeroth

A script copies the folder and the saved settings (`NagasOfAzeroth.lua` becomes `RazersOfAzeroth.lua`) and turns the add-on on for every character that had Nagas of Azeroth on. Run it with WoW closed.

## Commands

- `/razer` (or `/razers`; `/naga` and `/noa` still work): settings (the "Razer" panel)
- `/razer map`: the Razer map
- `/razer test`: the test screen
- `/razer unlock` / `/razer lock`: move the bar

---

# Razers of Azeroth (Nederlands)

Razer-ondersteuning voor de Razer Naga (zijplaten met 12, 6 of 2 knoppen) en de Razer Tartarus (19 toetsen, 5 breed en 4 hoog). Vroeger heette dit **Nagas of Azeroth**. Een Razer-balk met de indeling van je toestel, lagen voor Shift, Ctrl en Alt (op de Tartarus: gewoon en Ctrl), een testscherm met "Leer mijn knoppen" en de Razer-kaart. Voor de Tartarus zet je in Synapse 01–10 op Num1 … Num0, 11–15 op Num−, Num+, Num*, Num/ en Num., 16–19 op F13 tot F16, en de duimtoets op Hypershift met dezelfde toetsen plus Ctrl. Nog niet in het spel getest: kijk met `/razer test` of F13 tot F16 aankomen.

Commando's: `/razer` (of `/razers`; `/naga` en `/noa` werken nog), `/razer map`, `/razer test`, `/razer unlock` / `/razer lock`.

---
Font: Roboto (Apache License 2.0, see `media/LICENSE-Roboto.txt`).
