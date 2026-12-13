# Changelog

Changes to Flip30 are documented here. English is the source; Indonesian ([CHANGELOG.id.md](CHANGELOG.id.md)) is a faithful translation kept in sync.

## v4.5.0

A forced-rule fix, conditional crafting, persistent rule history, magnet for gold, and a CI runtime smoke test.

### New features

- **Conditional crafting.** Crafted rules now evaluate their condition every frame (always, low lives, high combo, late game) and apply or revert automatically.
- **Persistent rule history.** Every rule you have ever seen is remembered in your profile (`r_` flags), so the ARSIPARIS achievement is reachable across runs.
- **CI runtime smoke.** CI now installs LÖVE and runs the game headless for 300 frames under Xvfb.

### Bug fixes

- **Forced rules in test mode.** `--force-rule` was wiped by the transition-delayed run start. Screenshot mode now starts instantly.
- **Music loop clicks.** The procedural loop now fades its edges and guards audio device failures.
- **Magnet attracts gold and pickups**, not only green food.
- **Modding docs** now list every `ctx` field actually passed to rules.

## v4.4.0

Probability guarantees, working mode multipliers, and a ghost that actually follows you.

### New features

- **HUD presets take effect.** COMPACT tightens the score chip, MINIMAL hides the combo chip.
- **Ghost replay.** Recording a run keeps player positions; the next run with the same seed draws your previous self as a translucent ghost.

### Bug fixes

- **Food can no longer starve.** Spawn probabilities are clamped so food always remains reachable, even with HUJAN EMAS and HUJAN MUSUH combined.
- **Mode score multipliers work.** Blitz x1.5, Marathon x1.2, Zen x0.5, Chaos x2 and Boss Rush x1.5 now actually scale points.
- **Campaign rules no longer pile up.** Chapter force rules apply the matching bundled rule instead of inserting a duplicate every run.
- **Daily runs are reproducible.** Rule selection now uses the shared seeded RNG like everything else.
- **Music pitch for two rules.** Pitches compose across both active rules instead of falling back to x1.
- **Colorblind palette applies.** Theme colours mutate in place, so the spawner follows the setting too.

## v4.3.0

Polish pass: preferences that finally stick, a mod manager that works, and a CI build check.

### New features

- **Persisted preferences.** Accent colour, HUD preset, player skin, campaign progress and key bindings are now saved in your profile and restored on launch. UI scale is adjustable in settings.
- **Working mod manager.** Disabling a mod removes its rule from the pool; re-enabling puts it back.
- **CI build check.** CI builds the `.love` archive on every run and verifies its contents.

### Bug fixes

- **Mute from the menu** now also mutes music.
- **Gamepad polling** runs once per frame instead of twice.
- **Photo mode** writes into the save directory, so it works in the fused Windows build.
- **Transition stacking.** Rapid starts no longer queue multiple screen wipes.

## v4.2.0

Input flexibility and save safety complete the v4 roadmap.

### New features

- **Command palette.** Slash opens quick actions.
- **Audio mixer.** Three-band gains with G.
- **Key remap.** R rebinds movement, dash, focus, pause and mute.
- **Gamepad and touch input.** Joystick axes, gamepad buttons and touch zones.
- **Save utility.** U backs up all save files, Y restores them, plus a verifier.

## v4.1.0

Share cards and quick tools.

### New features

- **Share card.** Post-run grade, score, time, combo and seed.
- **Command palette.** Slash opens the action list.
- **Audio mixer.** Three-band gains persisted in settings.
- **Theme persistence.** Accent and HUD preset survive restarts.

## v4.0.0

The motion and UX update.

### New features

- **Design system.** Shared tokens for colour, spacing, radius, elevation and motion.
- **Animations.** Tweens, easing, stagger, screen wipe, squash and spring. All durations respect reduce motion.
- **Onboarding.** Three-step first-run guide, H to replay.
- **Recap.** Post-run grade, score graph, peak combo and rules seen, press V.
- **Toast system.** Transient notifications for achievements and records.
- **Theme editor.** Accent colour and HUD preset with N.
- **Mod manager.** Enable and disable mods with B.
- **Photo mode.** Freeze with J and capture PNG with K.

## v3.0.0

The arena update: campaign, bosses, multiplayer, hazards and rule crafting.

### New features

- **Campaign.** Eight chapters with score, survival and boss goals, selectable with F9.
- **Bosses.** Five patterns with distinct HP, speed and transparency.
- **Multiplayer.** Co-op, versus and hot-seat with F11.
- **Crafting.** Combine condition and effect into a reversible rule with F12.
- **Cosmetics.** Eight skins with F10.
- **Hazards.** Laser, shrinking arena and blackout.
- **Leaderboard and tournament.** Daily top ten with L, eight-player bracket with T.
- **Final design document.** `docs/GDD.md` and `docs/GDD.id.md`.

## v2.0.0

The biggest Flip30 update: seven modes, thirty rules, enemy variants, pickups, abilities, progression and replay.

### New features

- **Seven modes.** Classic, Blitz, Marathon, Zen, Chaos, Daily and Boss Rush, selectable with F1.
- **Thirty rules.** Thirteen new rules plus a draft system in Chaos where you pick one of three.
- **Enemy variants.** Fast, armored, splitter, phantom and bomb enemies unlock as you survive.
- **Pickups and abilities.** Magnet, shield, freeze, double, life, rule skip, screen clear. Dash with Shift and focus with Space.
- **Progression.** XP, levels, 20 achievements, three profiles, coin shop and export/import.
- **Screens.** Settings, codex, achievements, profiles and replay, plus a daily seed and run recording for ghost playback.
- **Web build script** and itch.io metadata.

## v1.8.0

Top-five scores, a fuller pause menu, and fixes from a deep source audit.

### New features

- **Top five scores.** `scores.txt` stores your five best scores; the stats panel on the menu shows all five.
- **Pause menu actions.** R restarts the run, Q or ESC returns to menu, P resumes, M mutes.

### Bug fixes

- **Mute did not reach music from the menu.** The M key now calls `game.setMute` everywhere, so music is muted too.
- **Stats panel showed raw streak as multiplier.** It now shows the multiplier awarded (streak 4 becomes x2).
- **Music source churn.** The loop source is created once and reused, instead of rebuilt at every restart.
- **Duplicate `game.setMute` definition.** Removed the dead copy.
- **Missing rule pitches.** SKOR GANDA, HUJAN EMAS and TANPA BATAS now retune the music too.

## v1.7.0

Two new rules, music that follows the rules, and small bug fixes from a deep audit.

### New features

- **Seventeen rules.** `TANPA BATAS` lets the player wrap around the arena edge instead of stopping. `HUJAN EMAS` quadruples the golden drop chance.
- **Music follows the rules.** The procedural loop now changes pitch when a new rule is applied, and stops when you leave the game.

### Bug fixes

- **SFX pitch leaked between sounds.** `sfx.play` now resets the pitch to x1 when no pitch is passed, so a high-pitched gold pickup no longer leaves later catch sounds high.
- **Music could not see the rules.** `game.ctx` now carries `rulemanager` and `music`, so the rule manager can ask the music module to retune.

## v1.6.0

Procedural music during the run.

### New features

- **Procedural music.** A generated 10-second loop playing during the run, with pitch shifts for the active rules (KONTROL TERBALIK is slightly low, WAKTU LAMBAT lower, SEMUA 2X CEPAT up). Nothing to set, it just sounds around your rules.

## v1.5.0

Two new rules, an in-game debug overlay, and a combo display fix.

### New features

- **Fifteen rules.** Two new rules: `HANTU` (objects turn translucent, tag vision) and `WAKTU LAMBAT` (everything crawls at half speed, tag speed).
- **Debug overlay.** `love . --debug` shows FPS, draw calls, canvas switches, live objects and texture memory. Press I to toggle it in game.

### Bug fixes

- **Combo display.** The menu and game over panels showed the raw streak as "COMBO TERBAIK xN"; they now show the multiplier that streak actually awards (a streak of 4 is x2, not x4).

## v1.4.0

Lifetime statistics, golden food, and many small joys layered over v1.3.0.

### New features

- **Lifetime statistics panel.** Press TAB on the menu to see total games, total time survived, total score, total food, best score, and best combo. Stats are stored locally and accumulate across runs.
- **Golden food.** A rare (7%) drop worth +50 points and exempt from TUKAR WARNA.
- **Combo milestones.** "COMBO x2 / x3 / x4 / x5" popups fire when your streak crosses a threshold.
- **Heartbeat pulse.** A red vignette pulses when only one life is left.
- **Animated score.** The score counter eases toward the real value instead of snapping.

### Bug fixes

- **Red flash stuck on game over.** The flash lifetime now decays even after the run ends, so the game-over screen is never tinted.

## v1.3.0

Thirteen rules, player-size rules, turbulent gravity, and bug fixes from the deep audit.

### New features

- **Thirteen rules.** Three new rules: `BESAR` (player becomes 72 px wide, tag control), `KECIL` (player becomes 22 px wide, tag control), and `GRAVITASI TURBULEN` (fall direction flips every 2 seconds, tag gravity).
- **Total games counter.** The main menu now shows how many runs you have started in total.

### Bug fixes

- **Player size leaks.** The player's width is restored to the 40 x 40 default on restart, otherwise `BESAR` and `KECIL` would carry their effect into a new run.
- **Escape penalty popup.** An enemy that leaves through the top during an upward-gravity rule shows the popup at the top, not at the bottom.

## v1.2.0

The biggest upgrade yet: combo scoring, two new rules, and the richest presentation so far.

### New features

- **Combo streak.** Every 4 catches in a row raises the score multiplier by one, up to x5. An enemy hit resets it. The best combo ever is saved locally and shown at game over.
- **Mute.** Press M to silence all SFX, anywhere.
- **Ten rules.** Two new rules: `HUJAN` (double object spawn rate, tag `spawn`) and `SKOR GANDA` (double score gains, tag `scoring`). Every rule now carries an in-game Indonesian description shown under the banner text.
- **Sticky note eyes.** The player's eyes track its direction of travel, with an idle bob, and squash and stretch on impacts.
- **Richer look.** Pre-rendered gradient arena with dot grid and vignette, additive glow halos, spinning or wobbling falling objects, chip-based HUD (score, lives, rule pill, survival timer, combo chip, mute chip, 2x chip in the two-rule phase), drifting silhouettes behind the menu, banner with description line and glowing border, and a pitch that varies per tag for the rule-swap jingle.

### Improvements

- **Release tooling.** `scripts/build.ps1` parses the current changelog shape, emits bilingual English and Indonesian release notes with Install / Update and SHA-256 tables, and bundles the Indonesian docs into the Windows build.
- **Headless tests.** 227 assertions including dual-rule escalation and combo-multiplier coverage.

## v1.1.0

The second release of Flip30, focused on feel, the interface, and the late game.

### New features

- **Two rules at two minutes.** Past the two minute mark, two rules are active at once; they never share a tag, and the HUD shows a "2x ATURAN" chip.
- **Pause.** Press P to pause the action and P again to resume; the world, rule timer and banner all freeze.
- **Sticky-note eyes.** The player's eyes track the direction of motion, with an idle bob and squash and stretch on impact.
- **Trauma shake and hit-stop.** Enemy hits fire trauma-based screen shake and a 60 ms hit-stop freeze.
- **Richer look.** Brand-derived palette, gradient arena, dot grid, vignette, glow halos for objects, chip-based HUD showing score, lives, and survival time, drifting silhouettes behind the menu, and a per-tag pitch for the rule-swap jingle.

### Improvements

- **Release tooling.** `scripts/build.ps1` parses the current changelog shape, emits bilingual English and Indonesian release notes with Install / Update and SHA-256 tables, and bundles the Indonesian docs into the Windows build.
- **Headless tests.** 197 assertions including dual-rule escalation coverage.

## v1.0.0

The first public release of Flip30.

### New features

- **Core gameplay.** An 800x600 arena with a 40x40 sticky-note player on A/D or arrow keys, FOOD worth +10 and ENEMY costing 1 life, and a difficulty curve that grows fall speed and spawn rate over time.
- **The rule system.** Rules are single Lua files in `rules/`, hot-swapped every 30 seconds with a two second banner and 0.3x slow motion. Rules never repeat back-to-back, and rules sharing a tag are never active together.
- **Eight rules.** KONTROL TERBALIK, GRAVITASI MATI, GRAVITASI NAIK, MUSUH JADI POIN, TUKAR WARNA, LAYAR GELAP, SEMUA 2X CEPAT, TIDAK BISA BERHENTI.
- **High score.** Stored locally in `highscore.txt`, with a "REKOR BARU!" celebration on a new record.
- **Game states.** Menu, playing, and game over, with hearts, a thin rule countdown bar, floating score popups, screen shake, and a red flash on hit.
- **Synthesized SFX.** Catch, hit, swap, gameover, record, and select, generated at load time; zero audio assets.
- **Sandboxed mods.** Extra rules in the save directory `rules/` folder run without `os`, `io`, or `love` access. Example mod included (`examples/rules/gerak_pelan.lua`).
- **Deterministic artwork mode.** `love . --screenshot out.png --frames N [--force-rule "NAME"]` produces the captures used in this repository.
- **Open source.** MIT license.

### Improvements

- **Letterboxed canvas.** The 800x600 virtual canvas is letterboxed and scaled to any window size.
- **Headless test suite.** 193 assertions under LuaJIT, run in CI together with a StyLua format check.
