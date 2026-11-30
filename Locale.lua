-- Razers of Azeroth by DinX: translations. Code uses English strings as keys: L["Text"].
local _, ns = ...
local NoA = ns.NoA

local NL = {}
NoA.translations = { nlNL = NL }

-- looked up at use time: "auto" follows Casters of Azeroth, else the game
NoA.L = setmetatable({}, {
	__index = function(_, key)
		local lang = NoA.db and NoA.db.language or "auto"
		if lang == "auto" then
			local c = NoA.Casters and NoA:Casters()
			lang = (c and c.db and c.db.language ~= "auto" and c.db.language) or (GetLocale and GetLocale() == "nlNL" and "nlNL") or "enUS"
		end
		local t = NoA.translations[lang]
		return t and t[key] or key
	end,
})

for k, v in pairs({
	-- layers
	["Plain"] = "Gewoon",
	["UI scale (all Addons of Azeroth)"] = "UI-schaal (alle Addons of Azeroth)",
	["Like ElvUI's UI scale: every window and bar of our add-ons follows it."] = "Zoals de UI-schaal van ElvUI: elk venster en elke balk van onze add-ons volgt ze.",
	["Set in Casters of Azeroth (General)"] = "In te stellen in Casters of Azeroth (Algemeen)",
	["Shift"] = "Shift",
	["Ctrl"] = "Ctrl",
	["Alt"] = "Alt",
	-- plates
	["None"] = "Geen",
	["12 buttons (3 wide, 4 high)"] = "12 knoppen (3 breed, 4 hoog)",
	["6 buttons (2 wide, 3 high)"] = "6 knoppen (2 breed, 3 hoog)",
	["2 buttons (mouse 4 above 5)"] = "2 knoppen (muis 4 boven 5)",
	-- keysets
	["Keys"] = "Toetsen",
	["Standard (1 to =)"] = "Standaard (1 tot =)",
	["Numpad (Num1 to Num+)"] = "Numeriek klavier (Num1 tot Num+)",
	["Learned"] = "Aangeleerd",
	["Shift page"] = "Shift-pagina",
	["Off by default with numpad keys: with NumLock on, Windows turns Shift + a numpad key into another key, so WoW never sees it."] = "Standaard uit met numerieke toetsen: met NumLock aan maakt Windows van Shift + een numerieke toets een andere toets, dus WoW ziet hem nooit.",
	["Numpad keys: NumLock turns Shift + Num into other keys, so the Shift page is off. Use Ctrl and Alt in Hypershift."] = "Numerieke toetsen: NumLock maakt van Shift + Num andere toetsen, dus de Shift-pagina staat uit. Gebruik Ctrl en Alt in Hypershift.",
	-- learn mode
	["Learn my buttons"] = "Leer mijn knoppen",
	["Stop learning"] = "Stoppen met leren",
	["Skip"] = "Overslaan",
	["Learn mode: press each Razer button when it is asked for, without Shift, Ctrl or Alt. Keys stop here: nothing reaches your bars and nothing is cast. Click mouse buttons 4 and 5 over this window. Skip leaves a button empty, Esc cancels."] = "Leermodus: druk elke Razer-knop in als erom gevraagd wordt, zonder Shift, Ctrl of Alt. Toetsen stoppen hier: niets bereikt je balken en er wordt niets gecast. Klik muisknoppen 4 en 5 boven dit venster. Overslaan laat een knop leeg, Esc annuleert.",
	["Press button %d of %d."] = "Druk knop %d van %d in.",
	["press it now"] = "druk hem nu in",
	["skipped"] = "overgeslagen",
	["no key (skipped)"] = "geen toets (overgeslagen)",
	["Skip leaves a button empty. Esc cancels."] = "Overslaan laat een knop leeg. Esc annuleert.",
	["%s already arrived for button %d: press another key, or Skip."] = "%s kwam al aan voor knop %d: druk een andere toets in, of Overslaan.",
	["Nothing learned: your keys stay as they were."] = "Niets aangeleerd: je toetsen blijven zoals ze waren.",
	["Learned: %s."] = "Aangeleerd: %s.",
	-- settings
	["Pick the side plate on your Naga (the Tartarus has its own bar below). The bar, its key bindings and the pages follow at once (after combat when you are fighting)."] = "Kies de zijplaat op je Naga (de Tartarus heeft zijn eigen balk hieronder). De balk, zijn sneltoetsen en de pagina's volgen meteen (na het gevecht als je aan het vechten bent).",
	["Razer bar"] = "Razer-balk",
	["Naga side plate"] = "Naga-zijplaat",
	-- Razer Tartarus
	["Tartarus bar"] = "Tartarus-balk",
	-- Corsair G-keys
	["Corsair G-key bar"] = "Corsair G-toetsenbalk",
	["G%d-G%d: modifier"] = "G%d-G%d: modifier",
	["A bar shaped like the G-keys (G1-G18, three wide), in three series of six. Each series sends 1 to 6 with its own modifier. Drag spells, items or macros on it; Shift-drag takes them off."] = "Een balk in de vorm van de G-toetsen (G1-G18, drie breed), in drie reeksen van zes. Elke reeks stuurt 1 tot 6 met een eigen modifier. Sleep er spells, items of macro's op; Shift-slepen haalt ze eraf.",
	["Set these keys in iCUE: G1-G6 the first modifier + 1 to 6, G7-G12 the second + 1 to 6, G13-G18 the third + 1 to 6. The test screen (/razer test) shows what arrives."] = "Stel deze toetsen in iCUE in: G1-G6 de eerste modifier + 1 tot 6, G7-G12 de tweede + 1 tot 6, G13-G18 de derde + 1 tot 6. Het testscherm (/razer test) toont wat er aankomt.",
	["The same keys as the Tartarus? Then use one of the two bars: a key goes to one bar only."] = "Dezelfde toetsen als de Tartarus? Gebruik dan een van de twee balken: een toets gaat maar naar een balk.",
	["Not on the Naga plate (Tartarus, Corsair and other keys):"] = "Niet op de Naga-plaat (Tartarus, Corsair en andere toetsen):",
	["Ctrl+Shift + key"] = "Ctrl+Shift + toets",
	["Alt+Ctrl+Shift + key (Hypershift, key 20)"] = "Alt+Ctrl+Shift + toets (Hypershift, toets 20)",
	["Hypershift block (the thumb modifier, key 20)"] = "Hypershift-blok (de duimmodifier, toets 20)",
	["A second block in the same shape for the Hypershift layer."] = "Een tweede blok in dezelfde vorm voor de Hypershift-laag.",
	["Its own bar shaped like the keypad (5, 5, 5 and 4 keys) with its own keys, so it works next to a Naga. Drag spells, items or macros on it; Shift-drag takes them off."] = "Een eigen balk in de vorm van het toetsenblok (5, 5, 5 en 4 toetsen) met eigen toetsen, zodat hij naast een Naga werkt. Sleep er spreuken, voorwerpen of macro's op; Shift-slepen haalt ze eraf.",
	["Set these keys in Synapse: 01-05 Ctrl+Shift+1 to 5, 06-10 Ctrl+Shift+Q W E R T, 11-15 Ctrl+Shift+A S D F G, 16-19 Ctrl+Shift+Z X C V. Key 20: Hypershift, and in that layer the same keys with Alt+Ctrl+Shift. WoW uses none of these."] = "Stel deze toetsen in Synapse in: 01-05 Ctrl+Shift+1 tot 5, 06-10 Ctrl+Shift+Q W E R T, 11-15 Ctrl+Shift+A S D F G, 16-19 Ctrl+Shift+Z X C V. Toets 20: Hypershift, en in die laag dezelfde toetsen met Alt+Ctrl+Shift. WoW gebruikt er geen enkele van.",
	["Empty"] = "Leeg",
	["Tartarus %02d"] = "Tartarus %02d",
	["Drag a spell, item or macro here. Shift-drag: take it off."] = "Sleep hier een spreuk, voorwerp of macro op. Shift-slepen: eraf halen.",
	["Hyper"] = "Hyper",
	["A bar laid out like the plate: drag spells on it. The plate's keys press its buttons; a Blizzard binding of the same key waits while the Razer bar is on."] = "Een balk met dezelfde indeling als de plaat: sleep er spreuken op. De toetsen van de plaat drukken zijn knoppen in; een Blizzard-sneltoets op dezelfde toets wacht zolang de Razer-balk aan staat.",
	["Shift, Ctrl and Alt: extra pages"] = "Shift, Ctrl en Alt: extra pagina's",
	["Set Synapse's Hypershift to send Shift, Ctrl or Alt with the same key: each gives the bar another page of spells."] = "Laat Hypershift in Synapse Shift, Ctrl of Alt met dezelfde toets sturen: elk geeft de balk een andere pagina spreuken.",
	["Razer key in the rotation hint"] = "Razer-toets in de rotatiehint",
	["Casters of Azeroth: when the suggested spell is on the Razer bar, its key shows big under the hint (e.g. 7 or Shift 7) and that button glows."] = "Casters of Azeroth: staat de voorgestelde spreuk op de Razer-balk, dan staat zijn toets groot onder de hint (bv. 7 of Shift 7) en licht die knop op.",
	["Block bar-page switching on plate keys"] = "Wisselen van balkpagina blokkeren op plaattoetsen",
	["Blizzard binds Shift + 1 to 6 to its action bar pages. On the plate keys those go to the Razer bar's own pages, or do nothing; the rest of your keyboard keeps them."] = "Blizzard koppelt Shift + 1 tot 6 aan zijn actiebalkpagina's. Op de plaattoetsen gaan die naar de eigen pagina's van de Razer-balk, of doen ze niets; de rest van je toetsenbord houdt ze.",
	["The Razer bar uses action slots 37-48 (Blizzard's Right Bar 2) and, for Shift, Ctrl and Alt, the slots of Blizzard's bars 5, 6 and 7. /razer unlock to drag it."] = "De Razer-balk gebruikt actievakjes 37-48 (Blizzards Right Bar 2) en, voor Shift, Ctrl en Alt, de vakjes van Blizzards balken 5, 6 en 7. /razer unlock om hem te verslepen.",
	["Healers of Azeroth's hover keys (mouse over a frame + a plate key) follow its own plate. Set here, saved in Healers of Azeroth."] = "De hover-toetsen van Healers of Azeroth (muis op een frame + een plaattoets) volgen zijn eigen plaat. Hier ingesteld, bewaard in Healers of Azeroth.",
	["Same plate and keys for Healers"] = "Dezelfde plaat en toetsen voor Healers",
	["Your plate and keys here also set Healers of Azeroth's hover plate and keys (learned keys too), and the other way round."] = "Je plaat en toetsen hier zetten ook de hover-plaat en -toetsen van Healers of Azeroth (ook aangeleerde toetsen), en omgekeerd.",
	["Healers hover plate"] = "Hover-plaat van Healers",
	["Healers: also Shift, Ctrl and Alt + each plate key"] = "Healers: ook Shift, Ctrl en Alt + elke plaattoets",
	["Healers of Azeroth is not loaded. With it, the plate keys also cast heals while your mouse is on a group frame."] = "Healers of Azeroth is niet geladen. Daarmee casten de plaattoetsen ook heals zolang je muis op een groepsframe staat.",
	["Not in combat: try again after the fight."] = "Niet in een gevecht: probeer opnieuw na het gevecht.",
	["Razer map"] = "Razer-kaart",
	["Test screen"] = "Testscherm",
	["Also /razer map and /razer test. The map shows every key per layer; the test screen shows which key arrives."] = "Ook /razer map en /razer test. De kaart toont elke toets per laag; het testscherm toont welke toets aankomt.",
	["The Razer settings have their own panel now: Esc > Options > AddOns > Razer, or /razer."] = "De Razer-instellingen hebben nu een eigen paneel: Esc > Opties > AddOns > Razer, of /razer.",
	["Open the Razer panel"] = "Razer-paneel openen",
	-- slash
	["Frames locked."] = "Kaders vergrendeld.",
	["Frames unlocked: drag the Razer bar, type /razer lock when done."] = "Kaders ontgrendeld: versleep de Razer-balk, typ /razer lock als je klaar bent.",
	["/razer: settings. /razer map: the key map. /razer test: the test screen. /razer unlock: move the bar."] = "/razer: instellingen. /razer map: de Razer-kaart. /razer test: het testscherm. /razer unlock: de balk verplaatsen.",
	-- conflicts and paging
	["Razer: %d keys also have a Blizzard key binding; the Razer bar wins while it is on. /razer test shows which."] = "Razer: %d toetsen hebben ook een Blizzard-sneltoets; de Razer-balk wint zolang hij aan staat. /razer test toont welke.",
	["Razer: %s switch your action bar page. Turn on \"Block bar-page switching on plate keys\" (/razer)."] = "Razer: %s wisselen je actiebalkpagina. Zet \"Wisselen van balkpagina blokkeren op plaattoetsen\" aan (/razer).",
	["%s switches your action bar page"] = "%s wisselt je actiebalkpagina",
	["(blocked on the plate)"] = "(geblokkeerd op de plaat)",
	["nothing (bar paging blocked)"] = "niets (balkpagina geblokkeerd)",
	-- test screen
	["Razer test"] = "Razer-test",
	["Press your Razer buttons (with Shift, Ctrl or Alt for the other pages). Keys keep working while this is open; nothing is cast from here. Click mouse buttons 4 and 5 over this window. Red = bound twice. Esc closes."] = "Druk je Razer-knoppen in (met Shift, Ctrl of Alt voor de andere pagina's). Toetsen blijven gewoon werken zolang dit open staat; van hieruit wordt niets gecast. Klik muisknoppen 4 en 5 boven dit venster. Rood = dubbel gebonden. Esc sluit.",
	["Arrived: %s"] = "Aangekomen: %s",
	["Press a Razer button."] = "Druk een Razer-knop in.",
	["No device chosen: pick one in the Razer settings (/razer)."] = "Geen toestel gekozen: kies er een in de Razer-instellingen (/razer).",
	["Not on the Naga plate (Tartarus and other keys):"] = "Niet op de Naga-plaat (Tartarus en andere toetsen):",
	["empty slot"] = "leeg vakje",
	["nothing"] = "niets",
	["click %s"] = "klik %s",
	["also %s (the Razer bar wins while it is on)"] = "ook %s (de Razer-balk wint zolang hij aan staat)",
	["also %s"] = "ook %s",
	["The Razer test screen opens out of combat."] = "Het Razer-testscherm opent buiten een gevecht.",
	-- hub
	["Click: Razer map"] = "Klik: Razer-kaart",
	["Right-click: settings"] = "Rechtsklik: instellingen",
	["Shift-click: test screen"] = "Shift-klik: testscherm",
	-- map
	["Blue: Razer bar. Green: Healers hover key (mouse over a frame). Grey: Blizzard key binding. Red: clash."] = "Blauw: Razer-balk. Groen: hover-toets van Healers (muis op een frame). Grijs: Blizzard-sneltoets. Rood: botsing.",
	["Healers of Azeroth is not loaded: only the Razer bar and Blizzard's bindings show."] = "Healers of Azeroth is niet geladen: alleen de Razer-balk en Blizzards sneltoetsen staan erop.",
	["Healers of Azeroth's hover keys are off."] = "De hover-toetsen van Healers of Azeroth staan uit.",
}) do NL[k] = v end
