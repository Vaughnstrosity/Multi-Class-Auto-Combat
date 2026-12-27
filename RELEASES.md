# Triune AutoCombat Releases

Short, human-readable notes for each release. The GitHub release page is built
from the entry that matches the tag (`v3.0` -> `## 3.0`). The full, detailed
history of every change stays in [CHANGELOG.md](CHANGELOG.md).

## 4.3.2

- **/ac perf (new):** shows where MCAC spends time: main loop and combat tick, the slowest loop steps, the drawing cost of every window, start-up steps, and freezes that happen while MCAC is not running. `/ac perf reset` clears the worst-case numbers.
- **/ac perf profile on|report|off (new):** a detailed profile of the combat tick (time per section and per function, with game commands and console output timed too). While it is on, any single call over 250 ms is printed as it happens.
- **Less lag while moving:** MCAC asked MQ2Nav whether a path existed on every movement call, which runs MQ2Nav's pathfinder on the game thread. A found path is now reused for 2 s, and the path-length progress check (4.3.0) only runs once there has been no progress for 3 s.
- **Unreachable mobs:** a `/nav` that ends at once without reaching the target is now counted as a stall and not re-sent every tick (at least 1.5 s apart), so a mob the mesh cannot reach is dropped within seconds.
- **Faster start-up:** the spell list merge sorts string keys in C instead of using a Lua comparator (about 9 s down to about 0.1 s).
- **Clear mode:** waits 3 s between path checks after one fails.

## 4.3.1

- **Clear mode now goes to a location, not a spawn:** enter Y, X, Z as `/loc` prints them, or press Use Target's Location / Use My Location. Selecting Clear no longer needs a target.
- **Saved locations per zone:** give a location a label, save it, and pick it again later (Go) to clear the same dungeon repeatedly. Shared by all your characters.
- **Clear stays in Clear:** it fights anything that aggros you on the way, still shown as Clear mode, then resumes. Only arriving switches to Manual (with your target cleared). No path, no progress or a missing MQ2Nav now print a reason and wait instead of leaving Clear mode.
- **Path check:** MCAC tries the location with its height, then without it, and only gives up after 10 seconds without a path.
- **Clear to Location section** shows only in Clear mode. `/ac clearto [off|target|here]`.

## 4.3.0

- **Clear to Target (new mode):** target a monster, select **Clear** (or `/ac clearto`) and press Start. MCAC remembers that spawn by ID and navigates to it, stopping to fight anything that aggros you on the way (the normal Manual fight logic, including Kill adds first) and resuming the trip once XTarget is clear. It never pulls. On arrival it clears your target and switches to Manual, so nothing is attacked unless it attacks you or you retarget. With no monster targeted it reverts to Manual and tells you to target something first. Arrival Distance slider on the Control tab; the existing med-break settings still apply. Ends with a message if the destination dies, there is no nav path, or there is no progress.
- **Detours no longer count as "no progress":** progress is now also judged by MQ2Nav's remaining path length, so a route that first turns away from the target (around a wall, a switchback) is not abandoned. The same fix is in the normal pursuit code, whose 8-second stall timer could drop a target on such a route.

## 4.2.1

- **Kill adds first fix for Puller Hunt:** it never switched to adds unless you had clicked a target yourself, because a Hunt puller's state stays Idle during a fight. A Puller now holds off only while it is out pulling (heading to the mob, dragging it home, returning); otherwise adds are switched to as usual.

## 4.2.0

- **Kill adds first and casting:** the add check was skipped while a spell was being cast (and on heal ticks), so the switch could be delayed by a whole cast or missed. It now runs first, every tick; a cast in progress finishes on the target it began on.
- **/ac adds debug (new):** `/ac adds debug on` prints a line saying why adds are tracked but MCAC is not switching to them (for example you picked a target yourself, Puller is not Fighting yet, or the adds are beyond Max XTarget Chase Range). `/ac adds` shows the current status.
- **Act While Casting (new setting, off by default):** for servers that let you move and melee while casting. With it on, MCAC keeps choosing targets, moving, sticking, auto-attacking and using ability skills during a cast instead of waiting for the cast bar, and no longer stops nav or stick when a cast starts. It still waits for the cast to end before starting another spell, AA, discipline, clickie or heal. Leave it off where acting mid-cast interrupts the spell.

## 4.1.1

- **Kill adds first fix:** it did nothing if you had targeted the raid mob yourself with Respect my target changes on (your target counted as a pick to respect). Now a target you held before the adds appeared does not stop the switch: MCAC kills the adds and goes back to it. If you pick a different target yourself during the add fight, that still wins until the adds are cleared.

## 4.1.0

- **Kill adds first (new):** Manual and Puller modes, Control tab. When a new enemy joins your Extended Target window mid-fight, MCAC switches to it (lowest level first, nearest on a tie), kills all the adds, then goes back to the original target. Adds are tracked by spawn ID, so clones with the same name as the boss count. Adds farther away than Max XTarget Chase Range are ignored until they come within it. A cast in progress finishes on its own target. Your own target picks win while Respect my target changes is on, and Puller only does this once the pull is home. A new list, Kill Adds First: Only For These NPCs (Universal or per zone), turns the feature on only while a listed mob is on your XTarget, so raid fights can use it without it being on everywhere.

## 4.0.10

- **Spells above level 65 (new):** MCAC now reads the `spells_us.txt` in your EverQuest folder at start-up and adds every spell it lists, for all classes and levels, to the built-in list, which stopped at 65. New expansions are picked up after a client patch, with nothing to download. The result is cached; use the new Rebuild list button beside Scribed, or `/ac spelllist rebuild`, to re-read it. The spell Lvl filter now goes up to the highest level found and defaults to your character level. If the file is not found, the built-in list is used as before. Update all of `lua/mcac`: this version adds the file `spell_list.lua`.

## 4.0.9

- **Crash Trace (new, off by default):** helps find "Abnormal exception thrown from coroutine!" crashes. Turn it on with `/ac trace on` or the Crash Trace checkbox beside Log To File. MCAC then writes each step and game command to `mcac_trace_<character>.log` in the MacroQuest Logs folder before running it, and keeps the trace from a crashed run as `..._crash_<date>.log`. It adds constant disk writing, so leave it off unless you are hunting a crash. Update all of `lua/mcac`: this version adds the file `crash_trace.lua`.

## 4.0.8

- **Respect my target changes** now works only in combat: while you are auto-attacking, in the combat state, or have a hostile on your Extended Target list. Out of combat it does nothing, your pick is released when the fight ends, and a mob you select before a fight does not count until you target it again in combat.

## 4.0.7

- **Respect my target changes (new, off by default):** in Manual and Puller modes, an enemy you target yourself stays your target until it dies or you change it. MCAC no longer switches back to the old one, and in Puller mode your pick becomes the pull target. Assist modes are unchanged. Find it under Settings -> General Settings -> Combat Style & Positioning.

## 4.0.6

- **Stand after Feign Death (new, off by default):** MCAC stands you up again after a feign it started, after a delay you set in tenths of a second. Optionally it also waits until no enemy is still on you, with a time limit. Feigns you do by hand are left alone. Find it under Settings -> General Settings -> Resting & Resource Management.
- **Fix:** MCAC no longer breaks its own feign by moving, using another ability or turning auto-attack back on.

## 4.0.5

- **New trigger, ToT HP <=:** fires when whoever the enemy is attacking is at or below your percentage. Available on spells, AAs, disciplines, abilities and clickies, and as an And / Or second trigger. The spell still goes to the target chosen on the line, so `F: Tank` heals the tank even if someone else has aggro.

## 4.0.4

New triggers, AA cast limits, optional plugin support and fixes, several of them ported from Triune AutoCombat 3.6.

- **Second triggers:** every action row has an **Only / And / Or** box that adds a second condition. New conditions **my HP >=** and **my Mana >=**: choose And, then my Mana >=, to give a line its own minimum mana. It can only raise the bar, because the global Min Mana % still applies to non-heals outside Burn. For heals, put the HP condition first. Box Network buff requests follow the first condition only.
- **AA cast limits:** limit an AA to 1-10 uses per target.
- **MQ2Memorize (optional):** used to memorize spells when available, with the spellbook window as the fallback.
- **MQ2Pets (optional):** classes you set with `/pets assign "pet name" "class"` are used. A pet name typed in MCAC wins.
- Both plugins are loaded at startup if you have them, without changing your `MacroQuest.ini`. Without them MCAC behaves as before.
- **Bard:** songs are no longer cut off right after casting, skip the reagent check, and are detected in more places.
- **Heals:** a "Lowest-HP Ally" heal on yourself no longer goes through the enemy you have targeted.
- **Also:** fewer moving mobs wrongly marked unreachable, the "cannot be mesmerized" immunity message is recognized, and MCAC stays idle at character select and while loading.

## 4.0.3

Bug-fix release from the first round of guild feedback.

- **Sitting:** MCAC no longer stands you up for abilities that are on cooldown or otherwise not going to be used.
- **Targeting:** instant AAs and item clicks (an All Enemies slow on an add, for example) switch back to your previous target.
- **AA cooldowns:** an AA only counts as used once the game confirms it. One that fails to fire no longer shows a false cooldown; MCAC retries it with increasing delays (up to 30 s) and tells you on the third try.
- **Heals:** Burn, Min XTarget and Boss now apply to heals. **A heal marked Burn will only be used during Burn mode**, so untick it if you want it all the time. Boss on a heal means "while fighting a named".
- **Spell data:** many ports, summons, dispels and auras were wrongly tagged as heals. To get this fix, copy the new `config/mcac_data.lua` over the one in your MacroQuest config folder (this replaces any edits you made to it).
- **Class picker:** the drop-down now shows every class, including Bard.

## 4.0.2

Bug-fix release. Typed pet names (Settings -> Pet Names) reported "no pet of yours with that name" even though the pet was alive: the lookup depended on MQ's name search, which does not necessarily match the pet's CleanName. The typed name is now compared by exact CleanName only: Me.Pet and the tracked pets are checked first, then the name search, then a sweep of pet spawns.

## 4.0.1

Bug-fix release for pets getting mixed up between pet classes. Several paths could pin one class's pet to another class (and save the wrong name for it): a summon fell back to "any untracked pet", and `Me.Pet`, reconcile and a refused summon handed an unidentified pet to the first pet class without one. Pets are now assigned by one order: typed name, learned name, pet type, "appeared after this class's own summon", and only then `Me.Pet` when exactly one pet class lacks a pet. A name another class owns is never taken, and a pet MCAC cannot identify stays an extra pet instead of being guessed onto a class (type its name under Settings -> Pet Names). Skeleton/spectre/zombie pets read as Nec or SK depending on your trio. The learned pet names saved by earlier versions are cleared once on load (typed names are kept) and re-learned from each class's next summon. Debug mode prints which class each pet is assigned to.

## 4.0.0

New **Imm OK** checkbox on spell lines, AAs and clickies. Mobs often report "immune" when they resist only one effect of a spell, and MCAC then stopped casting it on that mob entirely. Tick Imm OK (next to Boss / Burn) to keep casting that spell, AA or clickie regardless; it is off by default and saved per character. The version jumps from 3.6.5 to 4.0.0 so the update checker, which read the old 3.51 as newer than any 3.x.y release, ranks every 4.x release correctly.

## 3.6.5

Bug-fix release. **Retarget After Cast Starts** (new in 3.6.3) could leave MCAC not targeting or not attacking, so it is now **off by default** and safer when enabled (it only acts for casts that switched your target, never for detrimental spells, and resumes auto-attack afterwards). If you ran 3.6.3 or 3.6.4, the setting was saved as on: untick it in Settings -> Combat Style & Positioning.

## 3.6.4

Bug-fix release. Running back to a mob after a knockback or summon no longer stops every few steps: MCAC's "Target too far away -- repositioning closer" handler used to cancel and restart the run each time EverQuest repeated its range message, and sometimes cancelled it without restarting. A repeated message now leaves a run that is already heading for the mob alone.

## 3.6.3

Two new settings. **Passthrough Targeting** (off by default) is for servers where a beneficial single-target spell cast while a hostile NPC is targeted lands on that NPC's target: when the intended recipient is the mob's target (needs the Target of Target window), MCAC casts without switching targets. **Retarget After Cast Starts** (on by default) puts your previous target back as soon as the cast bar is up instead of holding the spell's target for the whole cast; turn it off if your server applies the spell to the target at the end of the cast.

## 3.6.2

Cure and buff fixes merged from upstream Triune AutoCombat 3.5 (dtarjeft): ordered friendly heals, cures and group buffs now use each group member's real buff and affliction state (Box Network reports first, then cached buffs, then a short inspection) and target the right member, emergency heals still go first, and your previous target is restored afterwards. **Update on every box:** the Box Network plugin reports buffs, songs and curse/poison/disease/corruption counters more accurately and boxes running older versions fall back to the old behaviour. Upstream's navmeshes and unrelated changes (four-class support, plugin API, log folder) are not included. Also new: **shift+click any slider to type an exact value**, and Floor Height / Max Height Diff sliders now go up to 1000.

## 3.6.1

Bug-fix release. **Settings now really are kept per server:** 3.6.0 read a server-name member that does not exist, so every file was still keyed by character name only. MCAC now reads the real server name and prints it at login; your existing files are copied to the server-tagged names on first start (nothing is deleted). **Cast While Moving** is now honoured by the main combat loop, which used to halt movement for every cast, and it turns off MQ2MoveUtils' AutoPause (which paused movement for self/group heals). Walking back to a mob after a knockback or summon restarts promptly instead of stalling, and Debug Diagnostic Logging adds `[MOVE]` lines explaining why movement stopped.

## 3.6.0

New features: a **Cast While Moving** setting for servers that allow casting in motion
(Settings -> Combat Style & Positioning), and settings kept **per server as well as per
character**, so the same character name on two servers stays separate. MCAC now also notices
when you switch to the same name on another server while it is running. Chat layout/history/logs
and DPS settings gain the server in their file names; existing files are copied on first start.
Delete nothing: old files are left in place.

## 3.51

Renamed to **MCAC (Multi Class Auto Combat)**. The script is now `lua/mcac/init.lua`
(`/lua run mcac`), plugins sit beside it in `lua/mcac/`, and saved `config/triune_*` files are
copied to `config/mcac_*` on first start. **Delete the old `lua/triune.lua`, `lua/triune/` and
`lua/tac/` when updating.** The update checker now follows the Multi-Class-Auto-Combat repository.

## 3.5

Configurable class count, typed pet names and Advanced Tuning settings. The core script moved to
its own folder (`lua/triune/init.lua`).

- **1-16 classes:** set the number of classes under Settings -> General Settings ->
  Character Classes & Loadout; class slots and per-class lists follow it.
- **Pet names:** type each pet class's pet name (Settings -> Pet Management -> Pet
  Names) and pets are found by name, so they are never mixed up between classes.
- **Advanced Tuning:** pet radii and timers, pull distances, the unreachable-mob
  blacklist, idle roaming and group-rez attempts are now sliders. Defaults match the
  old values. Radius and chase-range sliders go up to 10000.

## 3.4

Target recovery, optional group resurrection and core hooks for the Long-Duration
Buffs plugin. Drop-in update from 3.2 (there was no 3.3 release).

- **Target recovery:** approach progress is tracked, movement is retried a bounded
  number of times, and a target is marked unreachable only after progress stalls.
  The oversized arrival-distance fallback is gone, and range-error recovery can
  start before MacroQuest reports combat.
- **Group resurrection (off by default):** uses the configured `ally is Dead` spell
  gems, MQ2Rez detection and corpse navigation, with at most three cast attempts
  per corpse.
- **Long-Duration Buffs hooks:** `runtime.nextLongBuffCast` lets the separate
  plugin (https://github.com/DeFluxStudios/Triune-Long-Buffs) add a buff to the
  safe downtime buff path; with no plugin installed nothing changes.

## 3.2

A fix-and-hardening release from a full code review, plus one new (opt-in)
plugin. Drop-in update from 3.1. A few behaviours changed on purpose; they are
listed under **Changed**.

### New

- **GM Commands plugin** (`/ac gm`, off by default). A searchable reference and
  runner for the server's `#` GM commands with argument boxes, a quick bar,
  history and favourites. Destructive commands ask first; password and
  login-server commands are never saved or echoed.
- **NMS Looter Handoff plugin** (off by default): hands the active-looter role
  between your boxes by priority, in all zones or dynamic zones only.
- **High Priority spells.** Mark emergency heals, lifetaps or other Spell Gems
  to be checked right after Abilities, before clickies.
- **Boss option for Spell Gems and AAs**: fire only on named mobs.
- **Ordered self/group targets** (Me, then Group / Group, then Me) for spells,
  discs and clickies.
- **Puller: Universal and per-zone Pull / Ignore lists** with a zone NPC
  picker.
- **Waypoint patrol combat anchors** and redesigned node settings.
- **Med Break can ignore group combat.**

### Fixed

- **Targeting an NPC no longer counts as combat.** Clicking a merchant or
  conning a distant mob used to fire in-combat rules and repositioning.
- **"You have entered an area where levitation..." no longer acts like a zone
  change** (it paused the bot and cleared the camp and lockouts).
- **Heals no longer freeze movement or stand you up** when the chosen heal
  cannot fire; the next eligible heal is tried.
- **Buffs on groupmates and pets are recast when they wear off** (non-bard
  "missing buff" entries were cast once per life).
- **Puller (Hunt) closes on XTargets out to the Hunt radius** instead of
  marking them unreachable.
- **Player chat can no longer trigger** the "too far away", "can't see your
  target", line-of-sight, crit DoT / heal floaters or DPS melee parsing.
- **Settings that did not save:** Clickies-tab edits, Min XT on Disciplines /
  Abilities. The Pull Spell no longer resets to gem 1.
- **Memorizing an unscribed spell no longer empties the gem first.**
- **Switching characters** saves the old character first and no longer copies
  its data into the new one.
- **Swarm pets and familiars are not mistaken for your main pet.**
- **Map NPC tracker no longer re-targets the selected mob every frame**, and a
  click on the map no longer turns Follow off.
- **Game Database prefix search no longer skips names.**
- **Hot Buttons: a set named `end`, `for`, etc. no longer wipes the button
  library.** A library that fails to load is kept as `.corrupt` and saving is
  paused until you reload or `/ac btn reset confirm`.
- **Cursor Manager only destroys the exact item you confirmed.**
- **Inventory give never trades equipped gear** unless you picked that slot, a
  cancelled trade is reported as failed, and drag-and-drop onto an occupied
  slot completes the swap.
- **DPS meter counts only your damage** (not other players' damage shields,
  nukes or pets).
- **Auto AA stops reopening the AA window** for rows that are maxed or
  unaffordable.
- **Chat Windows: mute / unmute apply to lines already shown**, history is never
  wiped by Clear notifications, and native item-link clicks are no longer
  hijacked while the chat is hidden.
- **One error in a chat event no longer stops the script.**
- **Self-targeted cures during combat** no longer drop your hostile target.

### Changed

- **Auto-Accept trusts exact names only** (stored IDs no longer authorize), and
  expedition invites are accepted only when the dialog's own sender is
  whitelisted.
- **Box Network trust now gates** inventory snapshots, remote trade-accept and
  group-scoped Camp Here; a remote NMS Destroy needs Arm Destroy on the
  receiving box.
- **Entering a zone with no saved waypoint route clears the live route.**
- **Buffbot caps queued tells** and answers thank-yous / bans at most once per
  few minutes per player.
- **Cursor Manager: tick Confirm Destroy again for each destroy.**

---

## 3.1

A bug-fix release for 3.0. No new plugins; if you are on 3.0 this is a
straight drop-in update.

### Fixed

- **Box Network: crash in mq2lua.dll.** Pressing a group- or single-box Box
  Control button more than once (or any `/ac net group ...` / `/ac net Bob ...`
  command, ping, buffme) could crash the client. The RPC reply was read after
  MacroQuest had already freed it; it is now read immediately.
- **Box Network: `/ac net all /camp` runs `/camp`.** A full slash command sent
  over the network now runs on the boxes exactly as typed instead of being
  mangled into an `/ac` command.
- **Effects & Songs / Spell Gems: wrong buff totals and missing rows.** Buff
  durations were read through a string fallback that mistook ticks for
  seconds, so a 60-minute buff showed as 600 s and a 2h30 buff as 1.5 s with
  the bar pinned full; disc reuse timers past 50 minutes had the same hole.
  The Effects window also walks all 42 buff slots and shows the running
  discipline, and the Spell Gem bar no longer trusts `Me.NumGems` alone.
- **Auto AA: priorities are bought first.** Checked priority abilities are
  trained before the fireworks cap spender gets to spend anything; the spender
  no longer runs while a priority is still saving up.
- **Puller (Hunt): the Combat Radius Anchor is a hard limit.** XTarget adds and
  chases no longer drag the character outside the anchor circle.
- **Manual mode: with Stick to Target off, a selected hostile in reach is
  fought** instead of being ignored until something else engaged it.
- **Floating Damage: melee, ranged and skill crits float.** Only spell and heal
  crits used to show.
- **Chat Windows: NPC dialogue links answer the NPC** (`[ready]`,
  `[Non-Respawning]` and other EQEmu saylinks) instead of searching for an
  item.
- **Chat Windows: every tab keeps its own history**, so guild / ooc lines are
  no longer pushed out by one fight's combat spam.
- **Parcels: Collect All works on UIs where Parcels is not the third tab**, and
  the parcel list shows Item / Qty / From / Sent / Note in the right columns.
- **Navigation: a character stranded on a navmesh island no longer waits
  forever.**

### Improved

- **Hot Buttons: custom Box Network commands** and a single-box scope on the
  Box Control tab of the Add From Game browser.
- **Chat Windows: NMS loot lines get their own channel.**

---

## 3.0

The biggest update yet. Triune is now a plugin system: every window and tool is
its own file in `lua/tac/`, can be turned on or off under **Settings -> Plugins**,
and a broken plugin no longer takes the bot down with it.

### New

- **Box Network** - your Triune instances on one PC now talk to each other over
  MacroQuest Actors (nothing extra to install). Assist boxes follow the main
  assist's real target, pullers stay off each other's mobs, boxes count as
  allies for cures and buff requests, and `/ac net all <command>` runs a command
  on every box.
- **Chat Windows** (`/tacchat`) - a full chat window replacement: tabs, filters,
  colours, highlights, a Tells window, `@Name` completion, input history,
  clickable item / spell / NPC links, and tells that survive a crash.
- **Game Database** (`/ac db`) - an offline copy of the server's items, NPCs and
  spells with search, item filters and a Spell Info replacement window. Ships in
  `resources/gamedb/` (included in the update zip).
- **Hot Buttons** (`/ac btn`) - Button Master-style hotbars with cooldown
  overlays, share strings and Group / Zone / All box-control buttons.
- **NMS Loot** (`/ac nms`) - the server's `#nms` personal loot system as a
  window, shared across your boxes.
- **Inventory & Bank: Box Inventories** - see every box's bags and hand items
  between characters from one window.
- **Parcels** (`/ac parcels`) - tells you when parcels arrive and collects them
  all at a parcel merchant.
- **Update Checker** (`/ac update`) - tells you when a newer release is out.
  Nothing is downloaded automatically.
- **Group DPS meter** in the DPS Parser, fed by the Box Network.
- **Floating Damage 2.0** - impact pops, damage tiers, combos and records.
- **Diagnostic logging** - `/ac log on` writes to a file in `Logs/`, `/ac dump`
  saves a one-shot state dump for bug reports.

### Improved

- **Every window**: one right-click menu, hide title bar, ghost fade, and a
  global UI scale (`/ac scale 1.25`).
- **Target & Player HUD**: cast bars, every pet you own, and the target frame
  as its own popout window.
- **Extended Target**: per-spawn Force / Ignore toggles; pets and friendly
  players are hidden.
- **Manual mode**: stick-to-target and auto-nav are optional, and another
  character's fights no longer count as your combat.
- **Ranged and Spell combat styles** are back (`/ac style melee|ranged|spell`).
- **Multi-pet tracking**: one pet per class, no duplicates, no re-summon loops.
- **Auto AA** no longer needs MQ2AAspend - every purchase goes through the AA
  window - and fireworks are summoned only after the AA is actually bought.
- **Navigation**: a character stranded on a navmesh island no longer waits
  forever; the map draws player movement smoothly.
- **Compact Mini HUD** reworked, with Ghost mode as its own option.
- Only heals cast through a hostile target; everything else selects the caster.
- Separate *has Poison* and *has Disease* triggers.

### Removed

- The popout Character Stats / Inventory / Currency window (the Inventory &
  Bank plugin replaces it).
- The standalone companion scripts (`triune_spellbook.lua`, map, DPS, inventory,
  buffbot, cursor) - they are all plugins now and open from the header buttons.
- The MQ2AAspend dependency for Auto AA.

---
