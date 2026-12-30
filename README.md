# Farol

[Português](README.pt-BR.md) | **English**

**Farol** (Portuguese for *lighthouse*) is a **free and open-source**, unofficial addon for WoW Forever: a small, draggable on-screen panel showing
**FPS · latency · memory · coordinates · zone · speed · Hearthstone · durability · bags · junk value · ammo & reagents · gold · session gold · gold/hour · XP · XP/hour ·
reputation · professions · gold/level goals · farm goals (items) · quest log · completed quests · clock · daily/weekly resets · tasks · notes · kept items · session time · current dungeon run · friends · guild** — you pick what shows (31 items).
Hover the panel for a detailed tooltip. It also has **clock alarms**, a **recent loot window** and **warnings**
(durability, bags, unspent talents, lower-rank spells).

## You decide: almost everything starts off

Farol respects your choice: **only what you turn on runs**, and **every new feature arrives turned off** — updating the
add-on never turns anything on by itself (an automated test checks this).

| On the first time | Everything else starts off |
|---|---|
| The bar with the basics: FPS, latency, coordinates, zone, Hearthstone, durability and gold (7 of 31 items) | The other 24 bar items and bars 2 and 3 |
| Warnings for durability, bags, unspent talents, lower-rank spells and professions (with sound) | Ammo, reagents, break, water, tasks, goals, quests, rested XP of your characters |
| Session summary at login and when leaving a dungeon — only in **your** chat | Full tooltip, server time, gold of all characters, hide in combat |
| Minimap button | Per-character profiles, alarms, tasks, goals |

- **To turn things on or off:** right-click the bar (or `/farol menu`) — hover each item to see what it shows.
  Everything that starts on can be turned off too.
- **After an update**, Farol says once how many new things there are: a strip on Home opens the **What's new** page, where
  you can turn each one on (`/farol news` opens it again; with separate windows, the chat shows the 5 latest). If you already use the add-on, it keeps exactly what you chose.

## Installation

> **Upgrading from "WoW Forever Info"?** The addon was renamed. Delete the old
> `Interface/AddOns/WoWForeverInfo` folder before installing `Farol`. Your old settings are not carried
> over (just re-tick your items in the menu), and the chat command is now `/farol`.

1. Install it from **[CurseForge](https://www.curseforge.com/wow/addons/farol)**, or download this repository (**Code → Download ZIP**).
2. Copy the `Farol` folder into `World of Warcraft/_forever_/Interface/AddOns/`
   (the result must be `_forever_/Interface/AddOns/Farol/Core.lua`).
   Other clients use their own folder, e.g. `_retail_` or `_classic_era_`.
3. On the character select screen, click **AddOns** and enable **Farol**.
   If it shows as "out of date", tick **Load out of date AddOns**.

## Commands

| Command             | What it does |
|---------------------|--------------------------------------------------------|
| `/farol`            | Show/hide the panel |
| `/farol menu`       | Open the options menu (or right-click the panel) |
| `/farol loot`       | Open the recent loot window |
| `/farol loot clear` | Clear this character's loot history |
| `/farol session reset`| Restart session gold, gold/h, XP/h, rep/h and time |
| `/farol news`       | What's new in Farol: opens the page (`/farol news all`: the full list in the chat) |
| `/farol lockouts`   | Saved instances (raid lockouts) of this and your other characters |
| `/farol summary`    | Summary of the current session (gold, XP, reputation, loot, warnings) |
| `/farol gold`       | Gold of all your characters on this realm |
| `/farol gold total on` / `off` | Show / hide the realm total next to your gold on the bar |
| `/farol gold forget Name` | Forget a character you deleted or no longer play (`/farol gold undo` brings it back) |
| `/farol summary on` / `off` | Show / don't show the last session's summary at login |
| `/farol warn`       | Open the menu on the Warnings tab (durability, bags, talents, spell ranks, break, water) |
| `/farol warn status`| Show what Farol can read on your client (talents, reputation, resets) |
| `/farol history`    | Last 10 warnings (also the note button next to the bar, or a key binding) |
| `/farol appearance` | Open the appearance window (scale, background, layout, hide in combat) |
| `/farol order`      | Choose the order of the items on the bar |
| `/farol goal`       | Gold and level goals with a time estimate (`/farol goal gold 500`, `/farol goal level 40`) |
| `/farol preset`     | Turns on a preset of items: `basic` (back to the basics), `leveling`, `farm`, `dungeons`; `undo` |
| `/farol goal item`  | Farm goals: `/farol goal item [link] 40` (shift-click the item) or by name; `remove`, `clear` |
| `/farol minimap`    | Show/hide or lock the minimap button (`on`, `off`, `lock`, `unlock`) |
| `/farol dungeon`    | Your last 10 dungeons and raids: time, XP, gold, loot, deaths (`/farol run`) |
| `/farol combat`     | Combat log: your last 50 fights, abilities, what hit you, participants (`on`/`off`/`clear`) |
| `/farol timeline`   | Timeline: account gold, where it came from, levels and dungeons day by day, up to 90 days (`on`/`off`/`clear`, `30`/`60`/`90`) |
| `/farol shopping`   | Shopping list: every material your craft plans and farm goals need, what you have and what is missing (`goals` creates farm goals) |
| `/farol week`       | Your week: the last 7 days in chat; `on`/`off` shows the card on the hub's Home |
| `/farol who`        | Who to play next: which character has the most waiting (mail about to expire, full rest, a ready craft); `on`/`off` shows the card on the hub's Home |
| `/farol checklist`  | Weekly checklist: every character's daily and weekly tasks in one grid (done / to do / not used); `on`/`off`, `clear` deletes the copies (asks twice) |
| `/farol professions` | Account professions: every character's professions, who needs to train and up to 5 profession goals; `on`/`off`, `goal <profession> [level]`, `remove <n>`, `clear` (asks twice) |
| `/farol spending`   | Where the gold goes: your spending by kind (repairs, purchases, training, flights, mail, auction house, other) for the session, today, 7 and 30 days — an estimate; `on`/`off`, `clear` (asks twice) |
| `/farol export`     | Copy settings: your bars, warnings, alarms and options as a text code to copy (`/farol import` opens the box to paste a code, with a preview and Undo) |
| `/farol records`    | Personal records: your best day, session, level, dungeon and fight; `on`/`off` shows the card on the hub's Home, `warn on`/`warn off` tells you when you beat one, `clear` deletes them (asks twice) |
| `/farol search`     | Hub search: search everything in Farol and go straight there (`/farol search wool`; `on`/`off`) |
| `/farol where`      | Where is the item: search an item in the bags, bank and equipped gear of all your characters (`/farol where wool`; `tooltip`/`clear`) |
| `/farol reputations` | Reputations: every faction, today's and this week's gains and days to the next standing (`/farol reputations guard`; `on`/`off`/`notice`/`tooltip`/`clear`) |
| `/farol mail`       | Mail: letters with items or gold of all your characters and when they expire (`list`/`on`/`off`/`notice`/`clear`) |
| `/farol recipes`    | Recipes: the learned recipes of all your characters; with text, who can make it (`/farol recipes bandage`; `list`/`on`/`off`/`tooltip`/`clear`) |
| `/farol completed`  | Completed quests of each character (list with search and total); `record on\|off` |
| `/farol chat Name`  | Which chat window Farol writes to (e.g. a tab named "Farol"); `/farol chat main` goes back |
| `/farol source on\|off` | Show where the session's XP and gold come from (quests, monsters, loot, merchant) |
| `/farol diag`       | Shows in your own chat how the game answered (character, realm, gold, last logout, events); read-only |
| `/farol hub`        | Farol hub: every window in one panel with a side bar; `off` = separate windows; `features` (or `start`) = Features; `sidebar all|compact` = full or compact side bar; `size 70-130` = hub size; `visual on/off` = modern / classic hub |
| `/farol keep`       | Items kept for later: reason, when they become useful, reminders (`[item]: reason`, `list`, `remove N`, `undo`) |
| `/farol notes`      | Account notepad: up to 10 notes with a done checkbox (`new Title`, `list`, `undo`) |
| `/farol task`       | Daily and weekly task list (resets on its own; `/farol task add Name`) |
| `/farol profile`    | Account profile or this character only; copy from another (`/farol profile copy Name`) |
| `/farol bar 2 show` | Turn on bar 2 (or 3) and pick it for the menu, Appearance and Order (`/farol bar` lists the bars) |
| `/farol alarm`      | Open the alarms window |
| `/farol alarm add 07:30`| Create an alarm (see below) |
| `/farol snooze`     | Snooze the ringing alarm (configured time, default 5 min) |
| `/farol stop`       | Stop the ringing alarm |
| `/farol lock`       | Lock/unlock the panel (drag with left mouse button) |
| `/farol reset`      | Move the panel back to its default position |
| `/farol show <item>`| Show an item on the bar |
| `/farol hide <item>`| Hide an item from the bar |
| `/farol items`      | List items and which are visible |
| `/farol help`       | The main commands; `/farol help <subject>` (bar, characters, progress, items, day, general), `/farol help all` for the full list or `/farol help <command>` for one |
| `/farol version`    | Show the client version and **Interface** number |
| `/farol lang en`    | English interface |
| `/farol focus gold` | Turns on the features for your way of playing (`level`, `gold`, `characters`, `dungeons`, `basic`; `undo` goes back) |
| `/farol lang pt`    | Portuguese interface |
| `/farol lang auto`  | Follow the client language (default) |

## Options menu

Tick or untick each item — no commands needed. Open it in any of these ways:

- **Click the Farol button on the minimap** (or in the game's addon list next to the minimap, on modern clients)
- **Right-click** the panel
- Type `/farol menu`
- **Esc → Options → AddOns → Farol**

The menu has **four tabs**:

- **Bar** — what belongs to the chosen bar: **Editing: Bar 1 / 2 / 3** (only picks which bar you are editing; it
  changes nothing), **Show** and **Lock**; in a box of its own, **Apply preset:** with the **presets** (**Basic**
  goes back to the basics; **Leveling**, **Gold & farm** and **Dungeons** turn on a set of items that go together;
  after applying one, the menu says what changed and an **Undo** button appears — also `/farol preset leveling` /
  `/farol preset undo`); the items in groups (Performance,
  Location, Gear and bags, Gold, Progress, Time and social), with a **gear** next to the ones that have settings (it
  opens that item's window or warning); a **strip at the bottom explains the hovered item**; and the
  **Appearance...** and **Order...** buttons of this bar.
- **Warnings** — every warning in groups: Gear and bags, Character, Quests and travel, Breaks, How to warn (sound,
  "Remind in", test, history). At the top, **Recommended only** and **Turn all off** (`/farol warn recommended` /
  `/farol warn none`); at the bottom, the explanation of the hovered warning. `/farol warn` opens the menu on this
  tab.
- **Tools** (separate windows only; in the hub, use the side bar) — one button per window, with what it does: Alarms, Tasks, Goals, Dungeons, **Completed quests**, Loot, History and **Summary now**.
- **General** — what applies to all your characters, in sections: **Language** (Auto / Português / English);
  **Chat and messages** (which chat tab, session summary at login, where XP and gold come from); **Bar and clock**
  (server time, gold of all characters, and an **Appearance...** button for the full tooltip, quick buttons, size and
  background); **Minimap and accessibility** (minimap button show / lock, colorblind-friendly colors); **Profiles
  (advanced)**: the same bars on every character or just this one, and **Copy from...**; and, set apart in red,
  **Restore and delete**: bar position, reset session and **forget characters** (asks for a second click).

**Minimap button:** click = menu, **right-click = hide/show every bar at once** (this session only — handy for
screenshots; `/farol` also brings them back), Shift-click = Warnings tab. Drag it around the minimap (unless locked).
`/farol minimap on|off|lock|unlock`. It is Farol's own button — no other addon or library is needed.

Press **Esc** to close it. If you hide the bar, use `/farol menu` to bring it back.

### Up to 3 bars

At the top of the menu, **Editing: [Bar 1] [Bar 2] [Bar 3]** chooses which bar the menu, **Appearance...** and
**Order...** change. Pick **Bar 2**, tick **Show** and the items you want: each bar has its **own items,
position, appearance (scale, background, text, layout, hide in combat) and order**. Right-clicking a bar opens the
menu with that bar already chosen. Bars 2 and 3 start off (and below bar 1); `/farol bar 2 show` / `/farol bar 2 hide`
also work. Alarms, loot, warnings, language and the quick buttons (📝 👜, next to bar 1) are shared.

### Profiles: account or this character only

**Profile: [Account ▾]** in the menu: by default every character uses the **account** profile (the same bars).
Choose **This character only** to give the current character its own bars (it starts as a copy of the account
profile; the account profile is kept). **Copy from... ▾** copies the 3 bars of the account or of another of your
characters into the profile in use — `/farol profile undo` puts it back (until you log out). Commands:
`/farol profile`, `/farol profile account`, `/farol profile character`, `/farol profile copy Name` (or `account`).
Profiles of your own characters only; forgetting a character (`/farol gold forget Name`) also forgets its profile.

## Clock alarms

Create up to **10 alarms**, each using **local time** or **server (game) time**, with an optional name.

- Open the window with **Alarms...** in the options menu, or type `/farol alarm`.
- Type the hour and minutes, click **Local/Server** to choose the clock, give it a name if you like, and click **Add**.
- Tick or untick an alarm to enable/disable it; **X** deletes it. **Test sound** plays the alarm sound.
- **Snooze time:** type 1–60 minutes and press **Enter** (default 5). The Snooze button shows the current time.

When an alarm goes off it plays a sound and posts a message **only in your own chat window** — nothing is
sent to the server or other players — and a small window appears with **Snooze** and **Stop**.
It **repeats every 30 seconds** until you snooze or stop it. An enabled alarm rings again the next day.
Alarms work even when the panel is hidden, and the Clock item shows a watch icon while any alarm is on.

Chat commands:

| Command                                        | What it does                                  |
|------------------------------------------------|-----------------------------------------------|
| `/farol alarm add 07:30`                       | Alarm at 07:30 (local time)                   |
| `/farol alarm add 22:15 server Raid`           | Alarm at 22:15 server time named "Raid"       |
| `/farol alarm list`                            | List alarms with their numbers                |
| `/farol alarm on 2` / `/farol alarm off 2`     | Enable / disable alarm number 2               |
| `/farol alarm remove 2`                        | Delete alarm number 2                         |
| `/farol alarm snooze 10`                       | Set the snooze time to 10 minutes (1–60)      |
| `/farol snooze`                                | Snooze using the configured time              |
| `/farol snooze 15`                             | Snooze just this once for 15 minutes          |
| `/farol stop`                                  | Stop the ringing alarm                        |

Alarms only ring while the game is open. An alarm is not triggered in the same minute it is created or
after a `/reload` inside that minute (this avoids false alarms).

## Appearance

Open **Appearance...** in the options menu (or `/farol appearance`). In the Modern hub (3.82) the same options come in four
cards: Size, Layout, Buttons and tooltip, Hide the bar.

- **Scale** 50%–200% and **background opacity** 0%–100% (0% = only the text floats on screen), with [-]/[+] buttons.
- **Text size** 8–24 and **icon size** 10–32, separately (scale enlarges everything together). The bar and the
  quick buttons next to it adjust automatically.
- **Flexible layout**: drag the **grip at the bottom-right corner of the bar** (bar unlocked) to choose its width.
  Items rearrange into **left-aligned columns** that fit: wide = one line, narrow = one item per line, anything in
  between = 2, 3, 4… columns. The height adjusts automatically. Shortcuts: **One line** / **One column**. Locking the
  bar (`/farol lock`) hides the grip.
- **Show border** on/off, **show icons on the bar** (one per item) and **show the warning history button**, **show the loot button**, **show the notes button** (off by default) and **full tooltip** (all information on every item).
- **Hide in combat** (comes back when the fight ends) and **hide in dungeons, raids, arenas and battlegrounds**.
  Alarms and warnings keep working while the bar is hidden.
- **Restore defaults** puts everything back.

Commands: `/farol appearance scale 120`, `/farol appearance bg 40`, `/farol appearance text 14`, `/farol appearance icons 20`, `/farol appearance row`, `/farol appearance column`, `/farol appearance width 400`,
`/farol appearance border`, `/farol appearance combat`, `/farol appearance instance`, `/farol appearance icons` (on/off),
`/farol appearance button` (warning history button), `/farol appearance lootbutton`, `/farol appearance tooltip`,
`/farol appearance default`.

## Durability and bag warnings

Farol warns you **once** when your most damaged item drops below **20%** durability, and when only **2 or
fewer** bag slots are free (with a separate "Bags full!" warning). The warning appears **in the middle of
your screen and in your own chat** (nothing is sent to anyone), with the game's ready-check sound.
When there is junk to sell, the bag warning says so: "… 3 slot(s) hold junk (3g 26s) you can sell."

- It warns again only after things improve (you repaired / freed slots), and at most once every 5 minutes,
  so it won't keep repeating while you loot or sell.
- Open the **Warnings** tab of the menu (or `/farol warn`) to turn each warning on/off, change the limits
  (durability 5–50%, bags 0–10 slots), turn the sound off or test it.
- Commands: `/farol warn durab 25`, `/farol warn bags 4`, `/farol warn durab off`, `/farol warn sound off`.

### Talents and spell ranks

- **Unspent talent points:** "You have 2 unspent talent point(s)." Warns at login and for each new point.
- **Lower-rank spells on your action bars:** "Fireball (Rank 3) — you already know Rank 5". Farol reads your
  spellbook and bars and warns once per spell until you replace it. It **never** changes your bars for you
  (that would be automation): you drag the new rank yourself.
- These two never warn in the middle of a fight; they wait until combat ends.
- `/farol warn status` shows what Farol can read on your client: the unspent points, the result of **each**
  talent source (the game function name changed between WoW versions, so Farol asks all of them and uses the
  highest value, plus a level-based estimate: level − 9 minus points spent), and lower-rank spells found. Turn them off with `/farol warn talents off` / `/farol warn ranks off`.

### Ammo and reagents

The **Ammo & reagents** bar item (off by default) counts what your class uses: hunter ammo, warlock Soul Shards,
mage Arcane Powder and runes, priest candles, paladin symbols, druid seeds and Gift reagents, shaman Ankhs, rogue
powders. **You choose the warning and critical limits** in the Warnings tab (defaults: ammo 400 / 200,
reagents 10 / 5; critical must be lower than warning, 0 in warning = no warning level; on the bar, warning = yellow and
critical = red, or orange with the colorblind-friendly colors), or with `/farol warn ammo 400 200` and
`/farol warn reagents 10 5`. Optional warnings (off by default) fire once below red, wait for combat to end, and come
back after you restock: "Ammo: 150 running low — restock before leaving town." A reagent is only tracked after the
character has had at least one (a level 10 mage is not warned about Arcane Powder). Farol only **counts** — it never
buys, uses or moves items. `/farol warn status` shows what was found.

### Professions: find a trainer

In the classic style, professions stop leveling at each training limit (75, 150, 225, 300). When one reaches its
limit, Farol warns once: "Mining 150/150 at the training limit — find a trainer to keep leveling." It warns again at
the next limit after you train, never at the last one (300/300). Several at once are listed in one warning. It waits
for combat to end, has Silence / Remind like the others, and turns off with `/farol warn professions off` or in the
Warnings tab. `/farol warn status` shows the professions read and which game function answered.

### Break and drink-water reminders

Two optional reminders, **both off by default**, turned on in the Warnings tab:

- **Break reminder**: "You've been playing for 2h 00m — time for a break?"
- **Drink water reminder**: "Time to drink some water!"
- You choose the interval of each one (**15 to 240 minutes**; defaults 120 and 45). The count starts at login
  (or when you turn it on / change the interval) and repeats.
- **Also during fights, raids and dungeons** (off by default): when off, a reminder that comes due during a fight
  or inside a dungeon, raid, arena or battleground **waits** and shows as soon as you are out.
- **Silence** turns that reminder off until the end of the session (it is back at the next login).
- Commands: `/farol warn break 90`, `/farol warn water 30`, `/farol warn break on` / `off`,
  `/farol warn water fights on` / `off`.

### Silence or remind me later

Every warning opens a small window with two choices:

- **Silence**: the warning stays quiet and only comes back if the situation changes (e.g. you repair and the
  durability drops again, or you gain a new talent point).
- **Remind in [30 min ▾]**: choose **2, 5, 10, 15 or 30 minutes** in the dropdown; if the problem is still there
  then, the warning shows up again. The time that comes selected is set in the Warnings tab (default 30).

- **Several warnings at once appear together** in one window, one line each (with its own Silence / Remind),
  plus **Silence all** and **Remind all in [N min ▾]**.
- One reminder per warning type: reminding again replaces the previous time. A reminder whose problem is
  already solved (you repaired, spent the points…) is dropped. Reminders end with `/reload` or logout.
- Chat: `/farol warn silence` and `/farol warn remind [minutes]` (all open warnings), `/farol warn default 10`.
- **Nothing is cut (since 3.21):** a long warning wraps onto up to 3 lines and the window grows taller; hover a
  warning to see the whole text, what it is about and where to adjust it. Drag the **◢ grip** in the corner to make
  the window wider or narrower (saved; right-click the grip or **Reset position** goes back to the default width).

### Warning history

The **last 10 warnings** (with date and time) are kept per character. Open them by:

- clicking the **note button next to the bar**: a red number shows how many new warnings you haven't seen;
- a **key binding** of your choice: Esc → Options → Keybindings → AddOns → Farol (uses the game's official
  `Bindings.xml`; it only opens the window);
- `/farol history`, or **History...** in the Warnings tab.

## Gold and level goals

Pick a goal — **gold** (e.g. 500 gold) and/or a **level** (e.g. 40) — with `/farol goal`, **Goals...** in the Tools tab
of the menu, or `/farol goal gold 500` / `/farol goal level 40`. The bar item **Goals** (off by default) shows how much
of each goal you have and an **estimate** of the time left from this session's pace (gold per hour, XP per hour):
`Goal 500g 44% ~27m · Lv 40 36% ~6h 10m` (yellow while in progress, green "reached"). The tooltip shows what you have,
the estimate ("around 22:41") and the pace. The level estimate assumes each remaining level costs as much XP as the
current one, so treat it as a rough guide. Optional warning (off by default): **"Goal reached: 500g!"**, once per goal.
Goals are per character. `/farol goal clear [gold|level]` removes them.

### Farm goals (items)

For gathering profession, quest or reputation materials: `/farol goal item [link] 40` (type the command and
**shift-click** the item to insert its link) or by name, `/farol goal item Silk Cloth 40` (the item must be in your bags
or in the loot history). You can also click **+ Goal** on a row of the loot window 👜 (a goal of 20, which you can change
later). The bar item **Farm** (off by default) shows the item and its progress (`Silk Cloth 27/40`: red at first,
yellow, green when done) or, with several goals, how many are done (`Farm 2/5`). The tooltip lists each item with how
many you got this session, the pace per hour and an estimate ("+18 this session (~24/h) · ~32m left"). The count
includes the bank when the game reports it. The **Goals...** window lists the items so you can change the amount or
remove them (X — removed one by mistake? **Undo**, next to the "Farm" title, or `/farol goal item undo`). Up to 10
items per character; the "goal reached" warning covers them too, once per item.
`/farol goal item remove <name or number>`, `/farol goal item clear`. Farol only **counts** items: it never moves, sells,
uses or loots anything, and nothing is sent.

## Accessibility

- **Colorblind-friendly colors** (General tab, off by default; `/farol colors colorblind` / `/farol colors default`):
  green (good) becomes **blue** and red (bad) becomes **orange**, while yellow (warning) stays. The three colors stay
  distinct for protanopia, deuteranopia and tritanopia. It applies to the bar, the tooltips and the counters on the
  📝 👜 buttons.
- Gold amounts show the number in the normal text color and only the **g / s / c** letters in gold, silver and
  copper, so yellow always means "warning".
- Removing a task or a farm goal, or applying a preset, can be **undone** with one click (this session).
- Status colors always come with a number or a word (`60 fps`, `Dur 54%`, `ready`): color is never the only cue.
- The bar's red is lighter, for better reading over bright scenery; windows have an opaque background and hints use a
  lighter gray.
- **Tab** moves to the next number field (Warnings tab and Goals window); Enter confirms and Esc closes.

## Hearthstone

The **Hearthstone** item shows where it is bound and how long until it is ready: `Lighthouse Village · 23m` (yellow),
`Lighthouse Village · ready` (green) or `Lighthouse Village · no stone` (grey, when it is not in your bags — the place
still shows). The tooltip shows what time it will be ready. It is on **only on a fresh install** (approved as an
exception to the "new features start off" rule); if you already use Farol, it arrives off — turn it on in Menu > Bar
(`/farol show hearth`). Optional warning (off) in the **Warnings** tab: **"Hearthstone ready"**, once per cooldown,
waiting for combat and dungeons to end (`/farol warn hearth on`). The **gold** tooltip also shows where each of your
characters was bound when they logged out. Farol only **reads**: it never uses the stone or binds it anywhere.

## Quest log

The bar item **Quests** (off by default) shows how many quests are in your log and how many fit, and how many are
**ready to turn in**: `Quests 17/20 · 3 ready` (green with room, yellow from 3 below the limit, red when full). The
tooltip lists the **ready to turn in** quests first, then the ones **in progress**, with the objective left (`3/8`), the
level colored by difficulty (as in the game) and how many are well above your level (at most 5 per list, "… and N
more"). Two optional warnings (off) in the **Warnings** tab: **quest log almost full** from N quests
(`/farol warn quests 19`, `/farol warn quests on`) and **quests ready** when you enter a city or inn
(`/farol warn ready on`; at most every 5 minutes). Farol only **reads** the quest log: it never accepts, turns in,
abandons or shares quests, and never opens collapsed categories. `/farol warn status` shows what it read.

**Value of the ready quests (since 3.23, off by default):** tick **XP and gold of ready ones** in the Warnings tab and
the bar shows `Quests 8/40 · 5 ready (+7.4k XP)`; the tooltip adds the total XP and gold of the ready quests, each
ready quest with its own reward (most XP first), **"Turning them all in: level 23 → 24 (6.5k XP left over)"** (or how
much XP is still missing) and the XP of the quests still in progress. The rewards come from the game itself for each
quest in your log (modern clients). Optional warning **Ready ones level you up** (off): once per level, when turning
in the ready quests is already enough to level up.

## Completed quests

The **Completed quests** window (Menu > Tools, or `/farol completed`) shows the quests each of **your** characters has
turned in: `[32] Delivery to Lighthouse Bay — #4127 — North Vale — Today 21:40`, newest first, with a **search by name
or ID** and mouse wheel scrolling. The **ID** (`#4127`) is the unique number the game gives each quest, handy to look the
quest up. **Click a quest** to see its Wowhead link in the WoW Forever section
(`https://www.wowhead.com/forever/quest=ID`), already selected so you can copy it with Ctrl+C and paste it in your
browser. It also works for quests from before recording, which only have their ID. Farol does not access the internet:
it only builds the address. At the top, pick the character (only yours, on the same realm).

- **Recording starts off.** Tick **"Record turned-in quests"** in the window (or `/farol completed record on`) and from
  then on each quest you turn in is saved with name, level, zone and date (up to 2,000 per character, the most recent).
- **Quests from before recording, by ID only:** tick **"Show quests from before recording (ID only)"** in the window
  (off by default) to see, after the recorded ones, the quests the game reports as completed: `#3210 (before
  recording)`, highest first, searchable by ID. Farol saves those IDs (up to 15,000 per character) each time you log in
  with recording on; other characters show up after they log in once with it on. The list includes internal markers of
  the game (IDs that are not real quests).
- **Names learned from the game:** with recording on, Farol saves the name of every quest you **see** — when you read
  it at the NPC, accept it, while it is in your log and when you turn it in — in an account-wide dictionary (up to
  5,000 names, for all your characters). Quests from before recording show their name once it is known; the others show
  "(name not seen yet)". The window shows "Known names: X of Y". All local reads: no server requests.
- **Total in game:** how many quests the game says the character has completed, **including those from before
  recording**. Their names are not shown: the game only reports them if the add-on asks the server, and Farol does not
  make that request. The total includes some internal markers of the game, so it may be a little higher than the real
  number. If the client does not report it, it shows `--` (the recorded list still works).
- Optional bar item (off): `Completed 412`, with each character's total, how many you turned in today and the latest
  ones in the tooltip.
- Everything stays on your computer (`FarolDB`); nothing is sent. **Forget characters** also deletes their lists.
  `/farol warn status` shows which game function reported the total. Farol only **reads**: it never accepts, turns in
  or abandons quests.

## Dungeon and raid runs

When you enter a **dungeon or raid**, Farol starts a "run" on its own: time inside, **XP**, **gold** (net, so repairs
count), **loot** (with rares and epics) and **deaths** — your own numbers only. The bar item **Dungeon / raid**
(off by default) shows it while you are inside (`Ember Depths 18m · +4.2k XP · +12g`); hover it for details and your
last time there. When you leave, a short **summary in your chat** (can be turned off): "left Ember Depths (dungeon):
32m · XP +6.8k · Gold +18g 40s · Loot 14 (2 rares, 1 epic) · Deaths 1". The window **Dungeons and raids**
(`/farol dungeon`, or **Dungeons...** in the Tools tab) lists the **last 10 runs** of the character.

A `/reload` inside keeps the run; if you are away from the game for more than 15 minutes, it ends at the last moment
seen. Visits under one minute are not saved. `/farol dungeon summary on|off`, `/farol dungeon clear`. (`/farol lockouts`
still lists your saved instances.)

## Combat log (since 3.35)

**Off until you turn it on** (`/farol combat on`, or **Turn on** in the **Combat...** window of the Tools tab; in the
hub, the **Combat** section). It keeps your **last 50 fights**, each one with:

- the title the game gives it (the main enemy, "Duel: ..." in a duel, "+2" when there were more enemies), when,
  how long, victory or defeat, damage done and taken, healing and deaths;
- **Positive**: your abilities by name, with their **own icon** and in the **color of their school** (fire, frost,
  shadow... as in the game's combat log) — hover one to see the game's own explanation of it —
  damage, share and a bar; critical hits; dodges and blocks;
- **Negative**: who hit you and with what (marked **avoidable** or **deadly** when the game says so), your attacks
  that missed and the hits the target blocked;
- **Participants**: allies and opponents with name, class (or creature/pet), damage done and taken — every one of
  them when more than two fight.

The game blocks its own combat log for add-ons (in WoW Forever, as in the modern client), so Farol does not read it.
The numbers come from the **game's damage meter**, read **after** each fight, and from the combat numbers of you and
your target. Farol only reads: it never clears the game's fights, never changes the game's combat log and sends
nothing. **Other players' names are only shown during the session**: in the saved fights they become "another player"
(creatures keep their names). `/farol combat clear` deletes the saved fights (asks first in the window).

## Timeline (since 3.38)

**Off until you turn it on** (`/farol timeline on`, **Turn on** in the hub's **Timeline** section or in Getting
started, or **Timeline...** in the Tools tab). Farol then keeps **one summary per day**, only numbers, up to **90
days**:

- **Account gold** at the end of the day (all your characters), the day's balance, the best day and the most
  expensive one, and the average per day played;
- **Where it came from** — quests, loot, merchant (sales minus purchases) and other — when "Show where the XP and gold
  come from" is on;
- **Levels and XP**: levels gained (the new level is marked on the chart), XP, quests turned in, dungeons and time
  played.

Choose **30, 60 or 90 days** at the top; hover a day for its details. Days you did not play stay empty. Nothing is
saved while it is off; turning it off keeps what was saved, and **Clear history** (asks first) deletes it.

**A day that does not match (since 3.80.3):** versions up to 3.80.1 could note a false gain or loss on a loading screen.
When the gold noted on a day does not match the account balance (its end-of-day gold minus the day before), a notice at
the top of the Timeline shows both numbers. **Fix** (asks first) changes only "Other" of that day, and the daily gold
record if it came from it; **Ignore** keeps the day as it is and does not ask again; **Undo** works until you log out or
`/reload`. Farol never changes a day by itself.

### Your week (since 3.61)

**Off until you turn it on** (`/farol week on` or the switch in **Features**; it also turns the timeline on,
since it reads from it). The hub's **Home** gets a **Your week** card with the **last 7 days**: gold earned and how it
compares with the 7 days before, XP and levels, quests · dungeons, time played and in how many days, and the best day
— or, with the reputation log on, the reputation that rose the most. Click the card to open the Timeline. In the
modern hub it joins the grid of cards; in the classic hub it shares the bottom strip with Characters. `/farol week`
shows the same summary in chat (it also works with separate windows). Nothing new is saved: it is all counted from
the timeline days. With **Who to play next** also on, the classic hub's bottom strip shows the two cards side by side
and the Characters card stays on the Characters page.

### Who to play next (since 3.63)

**Off until you turn it on** (`/farol who on` or the switch in **Features**). The hub's **Home** gets a **Who to
play next** card with your **other characters that have something waiting**, the one with the most first, and why:
- **mail about to expire** with items or gold (within 7 days; within 3 counts more) — needs the mail log;
- **something ready to craft**: an "I want to make N" plan that already has every material on the account, and who
  can make it — needs the recipe log;
- **full rest** (150%) or over 100% — estimated by Farol, like the Characters page;
- **not played for 2 weeks** or more.

The card shows the name, level and the main reason ("+1" = one more); click it to open Characters. `/farol who` lists
everyone with every reason in chat (it also works with separate windows). With the mail or recipe log off, the card
and the chat say so. With the Weekly checklist on, weekly tasks still to do on a character count too. Nothing new is saved:
it is all counted from what Farol already noted, at most every 30 s.

### Weekly checklist (since 3.65)

**Off until you turn it on** (`/farol checklist on`, the switch in **Features** or the header of the section).
The hub section **Weekly checklist** (group Day to day, right after Tasks; also `/farol checklist`) shows the tasks of
**all your characters** in one grid: tasks in the rows, characters in the columns (you first), each cell **done**,
**to do** or **—** (that character does not have the task). Daily and weekly tasks are separated, each with the time to
the next reset, and each row says "N of M" done. The same task on two characters is matched by its name. More
characters than fit: **<** and **>** page through them; hover a column or a row for the details.

You still mark each character's tasks in its own **Tasks** section: nothing is marked from here. With the checklist on,
Farol keeps on the account a **read-only copy** of each character's tasks (name, daily/weekly and when it was marked),
updated when you mark or change one and when you log out — so a character shows up after you log in with it once.
Done or not is worked out against the resets, the same way as in Tasks. The Home **Tasks and resets** card gets a line
"To do on others", and **Who to play next** counts weekly tasks still to do. Up to 60 characters per realm and 10 tasks
each, validated on load; forgetting a character removes its copy (with Undo); `clear` deletes all copies (asks twice).

### What do you want from Farol? (since 3.73)

Not sure which of the 25 features to turn on? The **Features** page starts with five choices:

| Choice | Turns on |
|---|---|
| **Level up** | XP per hour, quests ready, completed quests, login summary |
| **Make gold** | gold per hour, where XP and gold come from, spending, timeline, Your week |
| **Many characters** | mail, recipes, account professions, checklist, who to play next |
| **Dungeons, fights** | combat log, ammo and reagents, records, reputations |
| **Just the basics** | gold per hour, XP per hour, tasks, quests ready, login summary (the old "recommended") |

A click only shows a **preview**: what each feature does and which ones are already on. Uncheck what you don't want and
confirm. It only turns things **on**, never off, choices add up, and **Undo** puts back just what that choice changed.
In chat: `/farol focus` lists the choices, `/farol focus gold` applies one right away and `/farol focus undo` goes back.
The 24 switches are still there, as before.

### Short help and commands easy to find (since 3.72)

`/farol help` now shows only the **essentials** (7 lines). Want more? `/farol help items` (or bar, characters, progress,
day, general) lists one subject, `/farol help all` the full list and `/farol help mail` explains one command. In the
hub, the **Features** page has a **Commands** button: every command, by subject, with a short explanation (also
`/farol hub commands`). Mistyped a command? Farol suggests the closest one ("Did you mean /farol mail?"); it **only
suggests** and never runs a guess. Every command that existed keeps working.

### Easier hub (since 3.69)

Farol has many features, so the hub keeps the **side bar short**: sections of features that are **off** don't show in
it. They wait in a single **"+ More features (N)"** button at the end of the side bar, which lists them and opens the
**Features** page (formerly Getting started) — the one place to discover and turn on features. A fresh install sees 13
sections instead of 23. The section you have open never hides, and Search and commands still reach everything. When
you turn a feature on, its section comes back with a **"new"** mark for 3 days or until you open it. Every section
title has a **"?"**: hover it for what the screen shows, where the data comes from and whether it is an estimate.
Prefer every section in the side bar? **Settings > General > Full side bar** (or `/farol hub sidebar all`; `compact`
goes back).

### Home your way (since 3.70)

Home cards with **nothing to show** (no goals yet; no dungeon and no alarm) become **slim**: one line with what to do,
two per spot, after the cards that have something — the space goes to what you use. A card comes back to full size by
itself as soon as it has something. **Edit Home** (top right of the session card) shows a switch on each card to
**show or hide** it and arrows to **change the order**; Characters and professions can be hidden too. Nothing is
deleted: a hidden card only leaves the screen. **Back to default** undoes it all, and the **Full-size empty cards**
switch brings back the old Home. Also `/farol hub home edit|default|full|slim`. Saved: the hidden cards and the order
(validated on load).

**Since 3.71, every card is in the same grid.** Your week, Who to play next, Personal records and Characters and
professions also have a switch and arrows, so any of them can come first. The cards of features that are off show up in
**Edit Home** marked **Off**: the switch turns the feature on right there (nothing turns on by itself). An empty one
(no records yet, nobody waiting) is slim like the others. The classic hub has a fixed size with room for 9 full-size
cards: if you show 10, the last one in your order stays out and Edit Home marks it **No room: hide another**. The modern
hub grows to fit them all.

### Where the gold goes (since 3.68, starts off)

The other half of "where the gold comes from": the **Spending** section of the hub (Characters group) and
`/farol spending` split what you spent into **Repairs**, **Vendor purchases**, **Training**, **Flights**, **Mail**,
**Auction house** and **Other**, for the **session**, **today** and the last **7** and **30 days**, with what you
gained and the **balance**. A bar shows each kind's share of the 30 days. With it on, the gold tooltip shows "Spent
this session (estimate)" and the kind you spent most on, and the Your week card gets a Spending line.

**It is an estimate, not an exact count:** the game does not say why gold was spent, so Farol looks at **which game
window was open** when your gold went down (vendor, trainer, flight map, mailbox, auction house). Repairs and vendor
purchases are told apart by the repair cost before and after; a flight counts up to 2 seconds after the map closes;
auction sales and returned bids arrive by mail and count as gains; anything else goes to Other. The window says so
("Why an estimate?" and every row explain it on hover), and so do the tooltip and the chat.

Read only: Farol never buys, repairs, flies, sends mail or bids. Saved: only numbers per day (up to 30 days), no item,
NPC or recipient names; the session stays in memory. Turn it on in Features or in the section header;
`/farol spending clear` deletes the days (asks twice).

### Copy settings (since 3.67)

Take your Farol settings to **another computer** or to **a friend**: **Settings > General > Copy settings...** (or
`/farol export`) shows a **text code** in a box — click it, press Ctrl+A and Ctrl+C, and paste it wherever you want.
Choose what goes in the code: **Bars** (items, order and look of bars 1–3), **Warnings**, **Alarms** and **General
options** (language, clock, summaries, quick buttons, colorblind colors...).

To bring them in, open the **Import** tab (or `/farol import`) and paste the code with Ctrl+V. Farol first shows **what
will change** ("bar 1 with 12 items", "Warnings: 9 of 16 on", "Alarms: 2"); nothing changes until you click
**Apply**, and **Undo** brings back what you had (this session). You can untick the parts you don't want.

**Settings only:** the code never has characters, gold, names, notes, loot, mail or recipes, and the **position of the
bars stays yours** (another screen, another place). Importing never runs code: Farol reads the code itself, with
limits of size and depth, and everything goes through the same checks as the saved data — a bad value goes back to the
default and an unknown key is dropped. A cut, changed or newer code just says "invalid code". Farol never sends the
code anywhere: copying and pasting is always you (the game doesn't let addons use the clipboard).

### Account professions (since 3.66)

**Off until you turn it on** (`/farol professions on`, the switch in **Features** or the header of the
section). The hub section **Account professions** (group Characters, right after Professions; also
`/farol professions`) shows the professions of **all your characters** in one table: character, profession, level /
training limit, status and goal. The status says **train** when a profession reached the limit of its rank (75, 150,
225…) and there is a rank above — time to visit a trainer —, **maxed** at the final limit, or how many points are left.
**Who to play next** counts professions to train.

**Profession goals** (up to 5): click a row to create a goal up to the next limit (click again to remove it), or
`/farol professions goal <profession> [level]` for the character you are on; `remove <n>` removes goal n. Each goal
shows in the Home **Goals** card with a bar; the pace per hour and the time left are measured from the time you play
with that character since the goal was created.

With it on, Farol notes the professions of the character you are on when you log in, when a skill changes and when you
log out (name, level and limit, up to 6 per character, 60 characters per realm), validated on load. A character shows
up after you log in with it once. Read only: it never opens the profession window or crafts anything. Forgetting a
character removes its notes and goals (with Undo); `clear` deletes everything (asks twice).

### Personal records (since 3.64)

**Off until you turn it on** (`/farol records on` or the switch in **Features**). Farol keeps your **best
ever**:
- **best gold day**, **best XP day** and **most quests in a day** — for the whole account, needs the Timeline;
- **best gold session** and **best XP session** (from logging in to logging out);
- **fastest level**: the time played in one level, only when Farol saw the whole level (on before it started);
- **fastest dungeon** (and the fastest run of **each** dungeon) and **most loot in a dungeon**;
- **most damage in a fight** and **highest damage per second** (fights of 10 s or more) — needs the Combat log.

The hub's **Home** gets a **Records** card with the 3 most recent (date, dungeon, character); hover it to see them all
and click to list them in the chat. `/farol records` lists everything in the chat (also with separate windows). With
`/farol records warn on` (off by default), the warning popup shows **"New record"** when you beat a record from another
day or session — on the same day it only updates, and the first of each kind never warns. When you turn it on, the
records start from what is already saved: the Timeline days (up to 90) and each character's last dungeons and fights.
Only numbers, dates, the dungeon name and **your** character's name are saved — never other players' names. In the
classic hub, with Your week and Who to play next also on, the bottom strip shows the three cards.

### Shopping list (since 3.62)

Comes with the **recipe log** (no new option). The hub's **Shopping list** section (in the Characters group, after
Recipes; also `/farol shopping`) joins in **one list** every material your **"I want to make N"** plans need and your
**farm goals** — the same material in two plans is added up; when a farm goal asks for the same item, the larger number
counts (never twice). Each item shows **how many you need, how many you have and how many are missing**, counting bags,
bank, equipped gear and mail of **all your characters** on the realm, and **where** they are ("You 9 · Mira 8
(bank)"). Missing items come first; if one of your characters can craft a missing item, it says so. Click an item to
open its **item sheet** in the hub (or **Where is the item**, with separate windows). **Create farm goals** makes a farm goal for each missing item (`/farol shopping
goals`). Farol never buys, sells or moves anything, and shows no auction prices. Nothing new is saved: the list is
counted from your plans, farm goals and what Farol already noted.

## Where is the item (since 3.39)

**Always on** (since 3.41.1; it has no off switch — open it in the hub's **Where is the item** section, with
`/farol where` or with **Where is the item...** in the Tools tab; only the line in the item tooltip is optional). The game only shows an add-on the items of the character you
are playing, so Farol **notes** what each of your characters has — **bags** and **equipped** gear a couple of seconds
after they change, the **bank** only while you have it open (open it once on each character) — and searches all of them:

- **Item sheet (3.84):** in the hub, click an item to see everything Farol noted about it on one screen: where it is, who
  can make it, which recipes use it, your farm goal, whether it is kept and the shopping list. It also opens from the hub
  search and the Shopping list, and a click on a character's name opens their sheet. **Create goal** and **Keep this item** only act when you click.
  With separate windows, the click still opens the characters under the item.
- Type part of a name (or `/farol where wool`, or Shift-click an item into `/farol where `): each item shows the total,
  and a click opens one line per character with bags, bank, equipped and when it was last seen. Filters: All, Bags,
  Bank, Equipped. With [Mail](#mail-since-342) on, what is in the mail shows up too (a **Mail** column); with
  [Recipes](#recipes-since-343) on, the opened item also says who can make it ("Can make it: Aldric, Mira").
- **Noted** shows when the bags and the bank of each character were last seen ("never opened" for a bank Farol has not
  seen yet).
- Optional line in the **item tooltip** (its own option, off): "Farol: Aldric 52 · Mira 20 (bank) · Tor 15".

Only the item number and the amount (plus the item name), only your own characters, only on your computer; the
auction house is not read (that would need requests to the server) and the mail only with [Mail](#mail-since-342) on. **Clear notes** (asks first) deletes it all, and
forgetting a character also forgets what was noted from it.

## Reputations (since 3.41)

**Off** until you turn it on (`/farol reputations on`, Features or the button in the window). Every faction of
your character's reputation panel in one list:

- Each faction with its standing (Hated … Exalted), a progress bar colored by standing (hostile / neutral / friendly),
  **progress** in the current standing, how much it went up **today** and, at your pace, **next** standing in "~N days"
  ("--" while there is no pace yet; nothing at the highest standing).
- At the top: how many factions, today's and the last 7 days' gains; filters **All**, **Rising** (went up today) and
  **This week**.
- **Details** of the chosen faction: missing to the next standing, today, 7 days, **daily average** (counts only the
  days your reputation went up) and "Revered in ~12 days"; a chart of the **last 14 days**.
- Options (off): a **notice** when a faction reaches a new standing (same popup as the warnings) and the forecast in
  the **Rep** bar item tooltip.
- `/farol reputations guard` answers in chat; the hub search also finds factions by name.

Only numbers per faction and per day (up to 30 days, per character), only on your computer — the faction names come
from the game. Collapsed groups of the game's reputation panel are never expanded (Farol only says how many are
collapsed). Nothing is sent and there are no requests to the server.

## Mail (since 3.42)

**Off** until you turn it on (`/farol mail on`, Features or the button in the window). The game only shows an
add-on the mail of the character you are playing, and only with the mailbox open, so Farol **notes**, when you open the
mailbox, each letter that has **items or gold** and when it **expires** — and shows the letters of all your
characters in one list:

- The letter that expires first on top: character, what it holds ("3 items · 12g 50s") and "in 2 days" (less than 3
  days = alert, less than 7 = attention, by the palette); a click shows the gold and each item. Filters: **All**,
  **Expiring** (less than 7 days) and **This character**.
- **Characters**: how many letters each one has and when its mailbox was last opened (open it once on each character).
- Option (off): a **notice at login** when something expires in less than 3 days ("Mail: 2 letters with items or gold
  expire in less than 3 days (Mira, Tor)"), once per session, in the warnings popup.
- [Where is the item](#where-is-the-item-since-339) and the hub search also find what is in the mail;
  `/farol mail list` answers in chat.

Only the expiry, the gold and the items (number and amount), only your own characters, only on your computer — **the
sender is not saved** (it may be another player). Farol never takes, returns, deletes or sends letters, and does not
ask the server for the mail (the game's own mailbox does that when you open it). **Clear notes** (asks first) deletes
it all, and forgetting a character also forgets its mail.

## Recipes (since 3.43)

**Off** until you turn it on (`/farol recipes on`, Features or the button in the window). The game only shows
an add-on the recipes of the profession whose window you have open, so Farol **notes**, when you open a profession
window, the recipes that character has **already learned** (and the skill) — and shows the recipes of all your
characters in one list:

- One line per recipe with who knows it ("Aldric, Mira +2"; your character first); hover to see the item it makes.
  **Search** by recipe, item or profession name; filters **All** and **This character**.
- **Characters**: each one's professions and skill ("Alchemy 215 · Cooking 150"). Open each profession once on each
  character.
- **Who can make it** also shows in [Where is the item](#where-is-the-item-since-339), in the hub search and, with
  its own option (off), as one more line in the **item tooltip** ("Can make it: Aldric, Mira").
  `/farol recipes bandage` answers in chat; `/farol recipes list` lists each character's professions.
- **What do I need to craft** (since 3.58): click a recipe to see its **materials**, how many you need and how many
  you **have on all your characters** (bags, bank and mail, from Where is the item) — "10 / 2", in red when it is not
  enough — and how many times you can make it. **I want to make** [−] N [+] keeps the recipe on **Home** (Goals card:
  "Craft: Tonic ×5 — 2 missing"); **Make farm goals** creates a [farm goal](#farm-goals-items) for each missing
  material (only when you click). Where is the item adds "· materials for N" to "Can make it", and the item tooltip
  option adds "Used in: Tonic (2), Oil (1)". The materials are noted with the recipes (open the profession window once
  more after updating).

Only numbers (the recipe, the item it makes, its materials, the skill) and the names the game gives, only your own characters, only
on your computer. Farol never crafts, never opens or closes the profession window and never changes its filters; a
profession linked by another player, a guild's or an NPC's is not noted; there are no requests to the server. **Clear
notes** (asks first) deletes it all, and forgetting a character also forgets its recipes.

## Hub search (since 3.40)

**On** (it is a hub tool; turn it off in Menu > General > "Hub search" or with `/farol search off`). A box at the top of
the Farol hub searches everything Farol already has, as you type (2 letters or more; accents and capital letters make no
difference), and shows the results in cards — a click takes you there:

- **Sections and options** — hub sections, bar items, warnings and general options (it opens Settings on the right
  tab); a feature that starts off shows **Turn on** right there.
- **Items** — Where is the item, kept items and farm goals; Shift-click an item into the box (or
  `/farol search [item]`) to search by the item itself.
- **Notes and tasks**, **Completed quests** (the names Farol has learned), **Characters** and **Commands** (the
  `/farol` commands, to type in chat).

Up to 5 lines per card ("and N more"). Esc clears the box. `/farol search wool` opens the hub with the result; with the
separate windows it answers in chat. The search lives only in memory: nothing is saved, nothing is sent and there are no
requests to the server.

## Daily and weekly tasks

Your own checklist of things to do, per character (up to 10): open it with `/farol task` or **Tasks...** in the
menu, type a task, choose **Daily** or **Weekly** and click **Add**. Tick what you have done. **Daily tasks go back to
"to do" at the daily reset, weekly tasks at the weekly reset** — on their own. The bar item **Tasks** (off by default)
shows how many are done (`Tasks 3/5`, yellow while something is left, green when all are done); hover it for the list.
Optional warning (off by default): **1 hour before the daily reset, if a daily task is left**.

Farol does not check anything in the game — you tick the tasks yourself. Commands: `/farol task add [daily|weekly] Name`,
`/farol task done N`, `/farol task remove N`, `/farol task undo`, `/farol task list`, `/farol task warn on|off`.
In the window, **Type: Daily / Weekly** picks the type of the new task; removed one by mistake (X)? A
**Task removed: ... [Undo]** line appears and puts it back in the same place (this session only).

## Notes (notepad)

Since 3.22, Farol has a notepad for the **whole account** (the same notes on every character): up to **10 notes**,
each with a short title (up to 40 letters) and a text of several lines (up to 500 letters), saved as you type. Open it
with `/farol notes` or **Notes...** in Menu > Tools.

- On the left, the list with a checkbox for each note: tick it when it is done. Done notes go below, in grey, and stay
  until you delete them (nothing resets on its own).
- On the right, the title and the text of the selected note; **✓ Done / Reopen** and **Delete**.
- **Delete** and **Clear done** ask first (click again to confirm) and show an **Undo** line (this session only).
- Optional bar item **Notes** (off by default): `Notes 2/5` = 2 pending of 5; hover it for the pending ones.
- **Notes button** next to the bar (since 3.25, off by default; Menu > General > **Appearance...** > "Show the notes
  button", or `/farol notes button on`): the number shows the pending notes; click opens/closes the window,
  **Shift-click** opens it with a new note, hovering lists the pending ones.
- **Key binding** of your choice: Esc → Options → Keybindings → AddOns → Farol → "Notes" (Farol sets no key).
- Commands: `/farol notes new Title`, `/farol notes list`, `/farol notes undo`, `/farol notes button on|off`.
- The notes stay on your computer; nothing is sent. Saved text is checked on load (size limits, no chat codes).

## Farol hub

Farol has three interfaces (names since 3.56.1):

| Name | What it is | How to choose |
|---|---|---|
| **Separate windows** | each window opens on its own, as always | `/farol hub off`, or uncheck Settings › General › "Hub (off: separate windows)" |
| **Classic hub** | everything in one panel with a fixed frame; the ◢ grip zooms | the "Modern hub" switch in the Home header off, or `/farol hub visual off` |
| **Modern hub** | rounded cards; the ◢ grip gives more space and the screens rearrange | the "Modern hub" switch on, or `/farol hub visual on` |

A **new install** starts in the modern hub. If you already used Farol, nothing changes until you choose. Inside the
hub, going back to separate windows asks for a second click (3.44).

- A **search box** at the top (3.40, on): see [Hub search](#hub-search-since-340).
- A side bar with every section: Home · Features · Characters · Timeline · Goals · Quests · Professions · Tasks · Notes ·
  Kept items · Where is the item · Reputations · Mail · Recipes · Dungeons · Combat · Loot · Alarms · Warnings · Settings, and your character's name and level at the bottom.
- **Features** (3.36): the features that start off, in one place, each with what it does, whether it is on or
  off and a switch (by subject since 3.79) — in the hub (combat log, completed quests record, kept item reminders,
  mail, recipes), warnings (break, drink water, ammo and reagents, quests ready), the bar (gold per hour, XP per hour,
  tasks, gold and level goals) and general (where XP and gold come from, login summary, reputations, colorblind colors). On top, **What do you want
  from Farol?** turns on a set of features for your way of playing (3.73, see [below](#what-do-you-want-from-farol-since-373)), and **Go to Settings** opens the rest. A **new install** opens the hub on this page the
  first time, only once; if you are updating, it never opens by itself (`/farol hub start` opens it).
- **Home** (redone in 3.34) shows this session on top (gold, gold per hour, XP, XP per hour, the XP bar with rested
  and "next level in ~42m" at this pace) and cards with bars: **Goals** (gold, level and farm, with the time at this
  session's pace), **Now** (the current dungeon run: time, XP, gold and loot; outside a dungeon, the next alarm),
  **Quests** (ready to turn in, the quest log bar and, with the "value of ready quests" option on, their XP and gold
  and whether turning them in levels you up), **Tasks and resets** (daily and weekly, each with a bar and the time to
  reset), **Gear and bags** (durability and bags with bars, junk, Hearthstone), **Warnings and reminders** (last
  warning, pending notes, kept items, next alarm) and **Characters and professions**. Click a card to open its
  section.
- **Professions** (3.28): a card per profession with its rank, a track with the 75 · 150 · 225 · 300 marks (green =
  what you had, gold = what you gained this session, orange = your training limit), points gained this session (and
  per hour) and the next step ("find a trainer to learn Expert") when you reach the limit.
- **Characters** (3.28): a table of your characters on this realm (level, gold, rested XP with a bar, where the
  Hearthstone is bound, when they were last seen), their saved instances (bosses, time to reset) and who is fully
  rested or when they will be.
  - **Character sheet** (3.83): click a character to see everything Farol noted about it on one screen — what is waiting,
    rest and Hearthstone, professions, mail, tasks, saved instances and items. `<` and `>` change character. It also opens from the hub search and from the Who to play next card. A card whose feature is off offers
    **Turn on**; **See its items** opens Where is the item with only that character's items.
  - **Forget a character** (3.37): deleted one in the game? Click the red **X** on its row. A confirmation opens right
    below the row listing what leaves Farol (gold, level, rested XP, saved instances, Hearthstone, bar profile,
    completed quests); **Forget** removes it and **Undo** (this session only) puts everything back. Characters not seen
    for more than 90 days are marked "N months ago" with a suggestion at the top, but Farol **never deletes anything
    by itself** (the game does not tell addons which characters exist). Your current character has no X. Data saved
    in that character's own file (loot, fights, runs) stays in the game's `WTF` folder.
- **Tasks, Notes and Kept items** (3.29) in cards: tasks in two columns (daily and weekly, each with "N of M", a
  progress bar and the time to reset); notes with the list on the left and the editor on the right ("edited ...");
  kept items as cards with the item's icon, the count (bank included), the reason and when you can use it. The
  separate windows keep the usual windows.
- **Goals, Completed quests and Dungeons** (3.30) in cards: gold and level side by side ("You have", "Left", the
  time at this pace and a progress bar) and the farm goals as cards (icon, bar, gain this session, estimate);
  completed quests with a summary (recorded, today, total in the game) and the list with the Wowhead link;
  dungeons with the current run live, the averages of the last runs and the history.
- **Loot, Alarms and Warnings** (3.31) in cards: loot with filters, a summary and one card per item (Keep and
  + Goal buttons); alarms with the next one in big numbers ("rings in ...", live), the form and one card per alarm;
  the warnings history as a timeline by day (TODAY, YESTERDAY) with a summary.
- **Settings** (3.32) in cards inside the hub: the Bar tab with the bar and pack cards and one card per item group
  ("3 of 8" on), Warnings in cards per group with the numbers on each line, one card per tool, and General in cards
  (Language, Profiles, Chat, Bar and clock, Minimap and accessibility; "Restore and delete" apart, in red). Same options
  as the usual menu, kept in sync; outside the hub the menu stays as always.
- **One line per item** (3.81) in warnings about several things (professions at the training limit, lower-rank spells,
  ammo and reagents, rested characters, goals): the title counts them, each line has its icon and number, up to 5 lines
  ("+ N" for the rest, whole list on hover). In the Modern hub the popups have rounded frames and the hub's buttons.
- **Warning and alarm popups** (3.33) in the hub look when the hub is on: the Farol frame, a colored
  stripe for the level (alert, attention, information), an icon for the kind of warning and the text as title + detail;
  the alarm shows the time in big numbers, the name and Local/Server, with a brighter border while it rings.
- **Hub size** (3.31): drag the ◢ grip in the bottom-right corner to make the whole hub bigger or smaller (70% to
  130%); double-click it to go back to 100%, or use `/farol hub size 85`. Saved for your account. On a small screen
  (or with a large UI scale) the hub and every Farol window shrink on their own to fit (3.34.1).
- The first time you open Farol in a session (minimap button, right-click on the bar, `/farol hub`), the hub starts
  on **Home** (3.34.1).
- The other sections are the usual windows, placed inside the hub; dragging them moves the hub. With the detailed
  style on, opening any Farol window (by command, the menu or the minimap button) opens it inside the hub.
- **Clean top (3.44):** only the search, the title and the close button. Language and the choice between hub and separate windows are in
  **Settings › General**; **Summary now** is in the Shortcuts card there; the bottom line shows the version.
- **Collapse the menu (3.44):** the arrow button under the side bar leaves only the icons (hover one to see its name)
  and the hub gets narrower; the data keeps its size. Want the data bigger? Collapse and drag the ◢ grip: same space,
  bigger text. Farol remembers your choice (expanded for whoever updates).
- **Side bar in groups (3.45):** Home and Features on top, then **Characters** (characters, professions,
  reputations, gold and progress), **Progress** (goals, quests, dungeons, combat), **Items** (where is the item, kept
  items, loot, mail) and **Day to day** (tasks, notes, alarms, warnings, performance); **Settings** stays at the bottom. A feature
  that is off shows dimmed with "off": it still opens (with its Turn on button) and nothing turns on by itself. Your
  character's name and level moved to the bottom line, next to the version.
- **Clearer buttons (3.46):** inside the hub, turning a feature on or off is a **switch** (gold with the knob on the
  right = on; dark = off) in Features and in the sections that record (recipes, mail, reputations, timeline,
  combat); other buttons are bronze, the main one with a gold border, and only **deleting** is red with ⚠. Checkboxes
  in Settings stay as they were; separate windows keep the game's buttons.
- **Section header (3.47):** every hub section starts with the same strip: icon, name and one line of state
  ("64 recipes · 5 characters noted", "daily 2 of 3 · weekly 0 of 2"...). In sections that record (recipes, mail,
  reputations, timeline, combat, completed quests) the **Recording** switch and the red clear button are always on its
  right; the other sections show just the state. Completed quests' "Record" checkbox became that switch inside the hub.
- **Friendlier settings (3.48):** inside the hub, Settings has tabs with icons ("Bar items", Warnings, General)
  in the hub's bronze buttons (the open one in gold), "Which bar are you editing?" (a bar that is off shows dimmed;
  hover it to see why), a **Quick start** card where each pack says what it turns on, "3 of 3 on" on every card, a
  single hint at the bottom with "13 of 31 items on the bar", and "⚙ set up" written next to items that have settings.
  Only "Forget characters" stays red. The checkboxes and separate windows stay as they were.
- **Your bar (3.74):** in the hub, the Bar items tab opens on a short list with **only what is on your bar**, in its
  order: arrows change the order, the X takes an item off (with **Undo**) and the gear opens its settings. A line shows
  what the items read right now. **+ Add item** lists the ones that are off, by group, each with one sentence; the item
  you add goes to the end of the bar. **See all items** brings the usual checkboxes. Nothing on your bar changes when
  you update, and separate windows keep the usual menu.
- **What's new page (3.89):** after an update, a strip on Home says how many new things there are; the page lists them newest
  first, with a sentence, the version and a button to turn each one on or see it. Also in Features, the search and
  `/farol news` (`/farol news all` = the full list in the chat). Nothing turns on by itself.
- **Performance (3.88, off by default):** how the game is running in this session: FPS (now, average, lowest and a 5-minute
  graph), freezes (when and where), connection and the heaviest addons, with a plain-words diagnosis (an estimate). The game
  doesn't tell addons the temperature or usage of your processor, so they are not there. Nothing measured is saved.
  `/farol performance on`.
- **Keys for the hub and the search (3.87):** in Esc → Options → Keybindings → AddOns → Farol, choose a key to open and
  close the hub and another one to open it with the cursor in the search box. Farol sets no key; the ones you chose appear
  in Settings → General → Hub.
- **Names that open the sheet (3.86):** in the hub, a name with a thin line under it opens the item sheet or the character
  sheet: loot, mail, kept items, farm goals, recipe materials, checklist, account professions and more. The rest of the row
  still does what it did, and Shift + click in the loot list still puts the link in your chat box.
- **Back button (3.85):** when a click takes you from one hub screen to another, a button next to the title says where it
  goes back to ("< Shopping list", "< Soft Leather"). It remembers the last 10 steps and brings each screen back as it was
  (open item or character, search, filter, settings tab). Picking a screen on the side bar starts over. Nothing is saved.
- **The bar takes you there (3.76):** left-click an item on the bar to open the screen that explains it: gold opens
  Characters (or Spending or the Timeline, if you use them), goals open Goals, the clock opens Alarms, bags open Where is
  the item, durability, ammo and Hearthstone open their warning. Click again to close. The tooltip says where the click
  goes; items without a screen (FPS, latency...) have no click. It only opens Farol's screens: nothing happens in the
  game, nothing turns on, and in combat nothing opens. Dragging and right-clicking work as before. On for everyone; turn
  it off in Settings › General ("Clicking an item opens its screen").
- **Your warnings (3.75):** in the hub, the Warnings tab opens on a short list with **only the warnings that are on**,
  with the number to edit right there, **See example** (the real popup, marked as an example and kept out of the
  history) and an X to turn it off, with **Undo**. **+ Add warning** lists the ones that are off, by group, and says when
  each one appears. **See all warnings** brings the usual screen. No warning turns on or off when you update, your limits
  stay the same, and separate windows keep the usual menu.
- **Friendlier Warnings tab (3.49):** in the hub, "Recommended only" and "Turn all off" say what they do before you
  click, every card shows "3 of 5 on", ammo and reagent limits read as a sentence ("warn below 400 · critical 200"),
  each break has "also in fights" on its own line, "Snooze by default" replaces the old label, and one hint at the
  bottom ("5 of 17 warnings on") replaces the long paragraph — hover a warning to see what it does.
- **Simpler Settings (3.77):** in the hub, the General tab has five subjects on the left — **Appearance**, **Language and
  chat**, **Bar and buttons**, **Hub**, **Profiles and data** — and shows only the options of the one you pick, each with
  a sentence that says what it does (no need to hover). The delete action is only in Profiles and data, in red, and still
  asks for a second click. Search opens the right subject. The **Tools** tab is gone from the hub, because the side bar and
  "+ More features" already lead to every section; the usual menu of separate windows keeps it. No option was removed and
  nothing changes value when you update.
- **Sister screens together (3.78):** screens about the same subject share one side bar entry, with tabs at the top:
  **Professions** (This character · All characters · Recipes · Shopping list), **Tasks** (This character · All characters)
  and **Gold and progress** (Timeline · Spending). A dimmed tab is a feature that is off: click it to read what it does and
  turn it on there. The entry opens the last tab you used in the session; Search, commands, the bar and Home cards go
  straight to the right tab. Nothing was removed.
- **Features by subject (3.79):** the Features page has five subjects on the left — **Characters**, **Progress**, **Gold**,
  **Fights**, **Day to day** and **General** — and shows only the features of the one you pick, each with a sentence about what it does,
  where it appears (on the bar, in the hub, on Home, warning on screen, in chat...), its switch and, when it is on and has
  a screen, an **Open** button. Nothing was removed.
- **Modern hub (3.53–3.57; called "new look" until 3.56):** switch "Modern hub" in the Home header, or `/farol hub visual on|off`. On by default
  only in a new install; if you already used Farol it stays off until you turn it on. Rounded window and cards with a
  soft shadow, line icons, cards with a title band and thinner bars. Since 3.54 **every hub screen** uses it: rounded
  panels, Farol's own buttons (main action in gold, delete in red), check boxes drawn as switches and dark rounded text
  boxes with a gold border while you type. The ◢ grip changes the window size itself: Home rearranges in 2, 3 or 4
  columns and, since 3.56, the other screens use the space without zooming: lists (Loot, Where is the item, Quests,
  Dungeons, Combat, Mail, Recipes, Warnings) show more rows, cards (Professions, Characters, Tasks, Goals, Kept items)
  widen or go into more columns and the note box widens — the text keeps the size you chose with the − / + buttons.
  Since 3.57 Settings, Features and Search use the space too: the cards of each Settings tab go into up to 4
  columns (or more item groups side by side), Features shows its 4 cards side by side, Search goes into 3
  columns and shows up to 10 results per card, and Tasks puts the reminder in a 3rd column. Collapsing the
  sidebar keeps the window size and widens the cards. Turning it off goes back to the classic hub.
- The bar itself does not change in either style. Read-only; nothing is sent.

## Kept items (for later)

Since 3.26, you can keep a list of items you want to hold on to — for example a material for a recipe you only learn
at a higher level. Open it with `/farol keep` or **Kept items...** in Menu > Tools. The list is for the **whole
account** (up to 50 items).

- At the top: the item — **click the box to pick from a list of what you have** (bags, plus the bank as it was the
  last time you opened it; typing filters, the mouse wheel scrolls, click or Enter picks), or use `/farol keep` and
  Shift-click the item — an optional **reason** and
  **when** it becomes useful: no deadline, a **character level** or a **profession level** (from your professions).
  Click a row to load it back into the form and change it.
- Each row shows how many you have (with how many are in the bank, when the game says), the reason and the state:
  "level 35 — 7 to go", "ready", or "no deadline". **X** removes it, with **Undo** at the bottom.
- Kept items are left out of **Junk in bags**. The **Loot** window has a **Keep** button on each item (a check when
  it is already kept).
- The game only shows the bank while it is open: when you open it, Farol notes which items are there (item number and
  name, up to 1000, per character) just for this list. It never opens the bank or touches items.
- Optional reminders (off by default, in the window or by command):
  - **at a merchant** (`/farol keep merchant on`): which kept items are in your bags, with the reason;
  - **when the time comes** (`/farol keep ready on`): once per character, when you reach the level or profession level;
  - **in the item tooltip** (`/farol keep tooltip on`): a "Farol: kept — reason" line.
- Optional bar item **Kept items** (off): `Kept 4 · 1` = 4 kept, 1 ready.
- Farol never sells, moves or locks items: it only reminds you. Nothing is sent; the list is checked on load.

## Session summary

`/farol summary` shows, **only in your own chat**, what you did in this session:

```
Farol: session summary (2h 14m):
Farol:   Gold: +38g 12s (+17g 6s/h) · XP: +84.2k (1 level, 37.6k/h)
Farol:   Reputation: +1.3k Harbor Guild (Honored → Revered)
Farol:   Loot: 46 (3 rares, 1 epic) · Warnings: 2
```

- When you log out, Farol saves this summary for the character, and **the next time you log in** it shows
  "last session (date, duration)" in your chat. It is not shown after a `/reload`, and sessions under 5 minutes
  are not saved.
- Turn it off with **Session summary at login** in the options menu or `/farol summary off`.
- It uses the same numbers as the bar (session gold, XP/h, reputation per hour) and the loot and warning
  histories. Nothing is sent to anyone.

### Farol messages in a chat tab of their own (since 3.20)

Farol only writes in **your own** chat (nothing is ever sent). By default that is the main chat; to keep it apart:

1. Right-click a chat tab → **New Window** and name it **Farol** (once; Farol never creates or renames tabs).
2. Choose it in Menu > General > **"Farol messages in"**, or type `/farol chat Farol`.

Everything Farol writes goes there: session summary, warnings in chat, diagnostics, command answers, news. The
alarm and warning pop-ups stay on screen as before. If the tab is closed or renamed, messages go back to the main
chat, so nothing is lost. `/farol chat` lists your chat windows; `/farol chat main` goes back to the default.

### Where the XP and gold come from (optional, since 3.19)

Turn on **"Show where the XP and gold come from"** (Menu > General, or `/farol source on`) and the XP and gold
tooltips, plus the session summary, split the session by source:

- **XP:** quests (with how many you turned in), monsters (XP gained in combat or up to 3 s after it) and other
  (discovering places, professions).
- **Gold:** quest rewards, monster loot (with the loot window open), merchant sales, merchant purchases and repairs,
  and other (mail, auction house, trade, trainers, flights...).
- Quests use the XP and gold the game reports when you turn one in; if the game does not report them, the change
  that arrives together with the turn-in (up to 2 s) counts. "Other" is always the session total minus the other
  sources, so the sum matches the session gold and XP. `/farol diag` shows whether the game reported the reward.
- The percentages cover the whole session (the game does not say how long you spent on each activity, so there is
  no "per hour" for each source). Off by default; only events the game already sends are read; nothing is sent.

## Recent loot window

A separate window listing the items **you** looted or received, newest first.

- Open it with the **bag button next to the bar** (a green number shows items looted since you last opened
  it), **Loot...** in the options menu, or `/farol loot`.
- **Show** dropdown — 5, 10, 15 or 20 recent items.
- **Quality** dropdown — tick Poor, Common, Uncommon, Rare, Epic and Legendary+ (names and colors come from the game), or use *Check all* / *Uncheck all*.
- **Resizable** — drag the corner grip; the list follows the width and scrolls with the mouse wheel when it doesn't fit. The size is saved.
- Each row shows the item icon, the colored item link, the quantity and **when** you looted it: **Today 21:42**,
  **Yesterday 21:27**, or the date for older items (**Nov 8 21:12**). Hover for the item tooltip, which also shows
  the full date ("Looted: Sunday, Nov 8, 2026 at 21:12"); **Shift-click** puts the link in your chat box (you decide
  whether to send it).
- History is saved **per character** (last 100 items). **Clear** asks first ("Delete 23 items?") and a second click
  within 5 seconds erases it. The same goes for the warning history and the dungeon log.

It reads only the game's own loot messages about **you** ("You receive loot: …"), using the client's text,
so it works in any language. Other players' loot is ignored. In some instance/combat situations the
modern client may hide chat contents from addons; those items are simply not recorded.

## Bar items

Six items are on by default (FPS, latency, coordinates, zone, durability and gold); the others start off — tick
them in the menu.

Session items (session gold, gold/h, XP/h, reputation per hour, session time) count from login or `/reload`. Use **Reset session**
in the menu, or `/farol session reset`, to restart them (e.g. when you move to a new farming spot).

| Item            | Shows                                                  | Command name | Default |
|-----------------|--------------------------------------------------------|--------------|---------|
| FPS             | Frames per second (green ≥ 50, yellow ≥ 25)            | `fps`        | on      |
| Latency         | Highest of home/world latency (green ≤ 100 ms)         | `ms`         | on      |
| Memory          | Total Lua memory (UI + addons)                         | `mem`        | off     |
| Coordinates     | Your map position (`--` inside instances)              | `coords`     | on      |
| Zone            | Current zone name                                      | `zone`       | on      |
| Speed           | Movement speed (100% = normal running)                 | `speed`      | off     |
| Durability      | Your **most damaged** item (red below 20%)             | `durab`      | on      |
| Bags            | Free / total bag slots (red at 2 or fewer)             | `bags`       | off     |
| Junk in bags    | Vendor value of gray items and the slots they take     | `junk`       | off     |
| Ammo & reagents | Ammo/reagents of your class, colored by your limits    | `ammo`       | off     |
| Gold            | Money on your character (optional total of all your characters) | `gold` | on      |
| Session gold    | Gold gained or spent since login / `/reload`           | `session`    | off     |
| Gold per hour   | Session gold per hour (red when negative)              | `goldh`      | off     |
| Experience (XP) | XP % and rested bonus (hidden at max level)            | `xp`         | off     |
| XP per hour     | XP/h and time to next level (after 1 min of session)   | `xph`        | off     |
| Reputation      | Watched faction: standing (game colors), progress %, rep/hour | `rep`        | off     |
| Professions     | Main professions with level/training limit (yellow near, red at the limit) | `prof` | off |
| Completed quests | How many quests this character has completed (each character's list in the window) | `completed` | off |
| Clock           | Local time, or server time (menu option)               | `clock`      | off     |
| Resets          | Time until the daily and weekly reset                  | `reset`      | off     |
| Notes           | Pending notes of your notepad (`Notes 2/5`)            | `notes`      | off     |
| Kept items      | Items kept for later and how many are ready (`Kept 4 · 1`) | `keep`   | off     |
| Session time    | How long you've been playing since login / `/reload`   | `playtime`   | off     |
| Friends online  | Count of online WoW + Battle.net friends               | `friends`    | off     |
| Guild online    | Count of online guild members (hidden without a guild) | `guild`      | off     |

**Order:** in the hub, use the arrows in Settings › Bar items. Anywhere, open **Order...** in the options menu (or `/farol order`) and use the [▲]/[▼] arrows to move each
item; the bar updates immediately (in any layout). Hidden items are greyed out so you can place them in
advance. **Restore default order** (or `/farol order default`) undoes it.

Example: `/farol hide gold` hides gold; `/farol show gold` brings it back. Portuguese names also work
(`zona`, `ouro`, `bolsas`, `hora`…). Your choices are saved.

**Reputation:** shows the faction you mark as **"Show as Experience Bar"** in the game's reputation panel. The
tooltip adds progress, reputation per hour and an estimate of the time to the next standing.

**Gold of all your characters:** Farol remembers the gold and level of each of **your** characters when you play
with it, and the gold tooltip lists them per realm (richest first, with when you last played each one) plus the
total. Tick **Gold of all characters on the bar** (or `/farol gold total on`) to see `123g 45s 67c (Total 1482g 10s)`.
It only knows a character after you log in with it once with Farol on. Use **Forget characters** in the options
(click twice to confirm) or `/farol gold forget Name` for characters you deleted. This stays on your computer only.

**Rested XP of your characters:** when you log out, Farol also saves your rested XP and whether you were in an inn or
city. The gold tooltip then shows an **estimate** for your other characters — e.g. `Mira (34) 150% full` or
`Tomas (22) 5% full in ~9d 16h` — using the classic rules: in an inn/city, 5% of a level every 8 hours; outside, a
quarter of that; up to 150%. The real value replaces the estimate when you log in with that character. Optional
warning (off by default) in the Warnings tab or `/farol warn rested on`: "Rested XP full (150%): Mira (34)…",
once per session.

**Junk in bags:** adds up the vendor price of your gray (Poor) items, e.g. `Junk 3g 26s (3)`; the tooltip shows
the most valuable ones. **Farol never sells anything** (that would be automation): you sell at a vendor. Items the
game has not loaded yet are counted as soon as their information arrives.

**Professions:** the bar shows your main professions (or the secondary ones if you have no main profession); the
tooltip lists all of them, including cooking, fishing and first aid, with the points gained this session.

**Resets:** counts down to the **daily** and **weekly** reset, using the time the game itself reports. The tooltip
shows when each one happens in local and server time. Older clients only report the daily reset.
The tooltip also lists your **saved instances** (raid/dungeon lockouts) — e.g. `Cinder Caverns 7/10 bosses, reset in
2d 4h` — and the gold tooltip shows where your **other characters** are saved (saved when you log out; expired
lockouts disappear by themselves). `/farol lockouts` lists everything in your chat. To get the list, Farol asks the
server once at login and at most once a minute after that (the same request as the game's own Raid window).

**Tooltip:** hover an item to see **only its details** — e.g. gold shows your gold, gold per hour, your characters
and their rested XP/lockouts; durability shows each damaged item; Resets shows the reset times and saved instances.
One line at the end says where the click goes (3.80). Hold **Shift** on the item to see what it means and the
instructions. The edge of the bar shows a **summary**: gold, XP, bags, durability and the next reset; with **Shift** there,
you see **everything** at once: home/world latency, subzone, exact XP, local *and* server time, friends split by WoW / Battle.net, and more. Long lists show 5 lines and "and N more".
Prefer the old way? Tick **Full tooltip** in the Appearance window (`/farol appearance tooltip`).

**Privacy:** friends and guild items only read **counts**; no names are read or stored.

## Language

By default the addon follows your client language: **Portuguese** on `ptBR`/`ptPT` clients and
**English** on all others. Switch any time with `/farol lang en` or `/farol lang pt`; your choice is saved.

## Finding your client version

Run `/farol version` in game. The Interface number it prints goes on the first line of the `.toc` file:

- `Farol_Mainline.toc` — **WoW Forever** (16001) and Retail. **This is the file WoW Forever reads.**
- `Farol_Camelot.toc` — WoW Forever-specific fallback (16001)
- `Farol_Vanilla.toc` — Classic Era (11507)
- `Farol.toc` — default for any other client

Clients pick the `.toc` with the matching suffix and fall back to the default one. If a future WoW Forever
patch marks the addon as incompatible, update the number in `_Mainline.toc` from the login screen version
(e.g. 1.60.1 → 16001), or check it in game with `/run print(select(4, GetBuildInfo()))`.

### WoW Forever notes

WoW Forever runs on the modern (Midnight) client and inherits its "secret values" combat restrictions.
Every value Farol reads is protected: if the game hides or blocks a value (for example during combat), the panel
shows `--` instead of raising an error.


WoW Forever **does not report the realm** and characters have a **first name and a surname**. Farol identifies each
character by name + surname (e.g. "Oxis Raknash") and groups them all under a fallback realm, shown as "this realm".
This applies to your characters' gold and rested XP, saved instances, per-character profiles and completed quests.
`/farol warn status` shows how the character was identified. When you log out, WoW Forever reports 0 gold, so Farol
saves the gold from the last reading made while you were playing; other readings that fail at that moment (rested
XP, saved instances, Hearthstone place) never erase what was already saved.

`/farol diag` (since 3.18) shows **in your own chat** how the game answered: character name and surname, the realm as
the game reported it, current gold, whether the game reported 0 gold at your last logout (and Farol kept the right
value), server time and resets, completed quests, and how many times some game events happened this session (quest
turn-in, reward window, quest accepted, gold changed). It only reads: nothing is sent or requested from the server,
and the counts live only in memory. A screenshot of it helps a lot when you report a problem.
**Light on the game (3.52):** each part of Farol only "wakes up" while it has something to do (a mailbox to read,
bags that changed, a dungeon run, a search being typed) and sleeps the rest of the time; with the combat log off,
Farol doesn't even listen to fight events. `/farol diag` shows how much memory Farol uses and how many parts are
working right now.
**Measure names the culprit (3.60.2):** `/farol diag measure` also lists the Farol functions that created the most
memory and which modules kept working, so a report points straight at the cause. The quest log is now read once and
kept until the game says it changed.

**Lighter Recipes and Reputations pages (3.60.3):** with the hub open on Recipes or Reputations, Farol no longer
rebuilds the whole recipe list (or redoes every faction's math) every second; it keeps the result until something
changes. The section header recounts every 5 s. Nothing visible changes.

**Lighter Home with craft plans (3.60.1):** with the hub open on Home and "Craft" plans, Farol no longer recounts
every second what all your characters hold; it recounts only when bags, bank, mail, recipes or plans change (or once
a minute). Nothing visible changes.

**Measure Farol (3.60):** `/farol diag measure` watches for 60 seconds how much Farol's memory grows and then says
what was open (which hub and page, how many bars, how many parts were working), whether that is light, normal or
heavy, the most likely cause when it is heavy, and compares with your previous measurement in the same session
(`/farol diag measure stop` cancels). It only reads: nothing is saved or sent. Try it with the hub open and then
closed, and send the two results when you report slowness.
**Even lighter (3.59):** the bar updates once a second and only redraws what changed; junk in bags is read again
only when your bags change; the modern hub no longer re-styles every switch and button every second, and its sidebar
and Home cards only redraw when what they show changes. With the hub open on Settings, Farol now creates about 5×
less temporary memory (less work for the game's memory cleanup). Nothing you see changes.

## Security

Information security is this project's first rule:

- **Nothing leaves your computer.** The addon never uses `SendAddonMessage`, chat or any other channel to send data.
- **No external code is executed.** No `loadstring`/`RunScript`; commands only accept fixed words.
- **No automation.** It only reads and displays information; it never plays for you (which would break server rules).
- **Saved data is validated.** `FarolDB` only stores your settings: panel position and state, language, visible
  items and their order, appearance, alarms (time, clock type, on/off, a cleaned-up name and the snooze time),
  loot window and warning settings (since 3.0 the bar settings are grouped in a profile), your notes (notepad, titles and texts checked on load), and the gold and level of **your own** characters per realm (for the account
  total). `FarolCharDB` (per character) stores only your loot history (validated item
  links), the last 10 warnings, the last session's summary (numbers only, including the XP/gold by source when that option is on) and whether the game reported 0 gold at the last logout (yes/no and when, for `/farol diag`). Everything is checked on load — a corrupted or tampered file falls back to defaults.
- **Only download from the official sources** (this repository or the CurseForge page). Addons are plain Lua text:
  you can read all of it in the `Farol` folder.

Found a security issue? Please report it **privately** (Security → Report a vulnerability), as explained in
[`SECURITY.md`](SECURITY.md). Never include personal data, passwords or account details.

## Tests

The add-on has automated tests that run **outside the game**, on Lua 5.1 (the same version the WoW client
uses), against a small mock of the WoW API (`tests/wow_mock.lua`). They cover the bar on WoW Forever and
3.3.5a clients, secret values, the options menu, alarms and snooze, the loot window, warnings (including break and
water reminders and the grouped window), appearance, reputation, resets, the session summary, the `.toc` files, a
scan that fails if the code ever uses automation, messaging or dynamic-code APIs, a check that the add-on creates no
generic global names (only `Farol…`), and fuzzing with random and malicious commands, chat messages and tampered
saved data. The suite runs on Lua 5.1 and is also checked on Lua 5.4. It runs **twice**: once with a "textbook" mock
and once ("forever-real") the way WoW Forever really answers — empty realm, a surname in the character name and
0 gold at logout — plus a test where every game reading returns 0 or empty at logout and nothing saved may be lost.

```
lua5.1 tests/run.lua
```

GitHub Actions runs them on every pull request and every push to `main` (`.github/workflows/tests.yml`). Runs on
`main` (and manual runs, *Run workflow*) attach an install-ready `Farol-<version>` package, kept for 7 days (Actions tab →
the run → *Artifacts*). Each run also does an
automatic security check (`lua5.1 tests/security.lua`): no secrets, e-mails or personal folders in the repository,
the workflow itself (actions pinned by commit, read-only permissions, no secrets), only add-on files in the package
and the same version in every `.toc`; it also runs the tests on Lua 5.4 three times and checks the package layout.

## Publishing on CurseForge

The page text is in [`assets/curseforge-description.md`](assets/curseforge-description.md) and the project
avatar in [`assets/farol-icon-400.png`](assets/farol-icon-400.png); the screenshots (illustrations) are in
[`assets/curseforge/`](assets/curseforge/). Upload a ZIP whose root contains **only** the `Farol` folder (with
`LICENSE.txt` inside it — any file loose at the root is rejected), and select the WoW Forever game version (1.60.1).
Each GitHub Actions run on `main` builds that package for you (*Artifacts*).

The in-game icon (`Farol/Media/Farol.tga`, shown in the AddOns list) is original artwork made for this project.

## Blizzard add-on policy compliance

This addon follows Blizzard's [UI Add-On Development Policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534):

| Policy rule | This addon |
|---|---|
| Must be free | ✅ Free, MIT license — no paid version, no paid features |
| Code must be visible (no obfuscation) | ✅ Plain, commented Lua in the `Farol` folder |
| No ads, and no donation requests in game | ✅ None in game. The only donation link is an optional one on the CurseForge page and in this README, which rule 5 of the policy allows ("limited to the add-on website or distribution site") |
| Must not hurt realm performance | ✅ Only two server requests, both read-only and rate-limited: the guild roster (at most once a minute, only if the Guild item is on) and the saved-instance list (once at login, then at most once a minute) — the same requests the game's own Guild and Raid windows make |
| Must not automate gameplay | ✅ Uses only the official addon API to **read and display** information; it never casts, moves, targets, buys, sells or sends chat |
| Must follow the Terms of Use / EULA | ✅ No external programs, no memory reading, no injection — it is not a `.exe` |

**Not affiliated with Blizzard Entertainment.** World of Warcraft and WoW Forever are trademarks of Blizzard Entertainment, Inc.

### How to stay safe from bans

- What gets accounts banned is **bots, automation software, unlockers, memory/injection tools and exploits** — not regular Lua addons like this one.
- Avoid key-automation tools (e.g. AutoHotkey macros that press keys for you); they can trigger "third-party automation" bans.
- Never run an `.exe` that claims to be an addon. Real addons are only `.lua`/`.toc`/`.xml` text files.
- Download only from this repository (or its official releases), and never type your password anywhere but the official Battle.net launcher.

## Enjoying Farol?

- **Leave a comment on the [CurseForge page](https://www.curseforge.com/wow/addons/farol).** It helps other players find Farol and tells me what to improve next.
- **Found a bug or have an idea?** [Open an issue](https://github.com/PedroHBorgens/Farol-WoW-Forever-Addon/issues) — I read every one.
- **Want to say thanks?** You can buy me a beer on PayPal: send any amount to **pphhbbdev@gmail.com** (in PayPal, choose *Send* and type this e-mail). It is completely optional: Farol stays free, with every feature, for everyone, and a donation unlocks nothing.

## Changelog

See [`CHANGELOG.md`](CHANGELOG.md) for the changes in each version.

## License

MIT — free to use, modify and distribute. See `LICENSE`.
