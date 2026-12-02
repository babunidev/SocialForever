# Development log

Social Forever, by Babunigaming. Newest step first.

When a change ships, add it at the top. Keep the note about what the player can see, and why it was made.

## 0.4.12-beta — 2026-12-02

- Babuni asked to publish the monster-nameplate detection and the new frame. The tag is `v0.4.12-beta`. The detection was probed live in the Forever open world, out of combat and in combat. Before publication Babuni said the new frame had been seen in the client and looked fine. The addon's own list of a monster's target after `/reload` was not rechecked.

## Unreleased — monster-nameplate targets checked live (2026-12-02)

- Babuni asked for proper research before trusting the 2026-11-26 change. Blizzard's generated Forever API documentation (mirror `Gethe/wow-ui-source`, branch `forever`, build 1.60.1.71139) marks `UnitName` with `SecretWhenUnitNameIdentityRestricted`; the identity rule says compound tokens are secret “if any unit in the chain fails this” (unit not player-controlled or not in the group). A monster is the first link of `nameplateNtarget`, so the documentation suggested the name would be secret. `UnitIsPlayer`, `UnitExists` and `UnitIsVisible` carry no secret flag.
- Live probes by Babuni in the Forever open world contradicted that reading. Watching someone fight, not in combat: two `nameplateNtarget` players, `issecretvalue(UnitName(...))` false, combat restriction inactive. In combat: `3 false true`, so the name stayed readable while `C_RestrictedActions.IsAddOnRestrictionActive(Enum.AddOnRestrictionType.Combat)` was true.
- Still unknown: dungeons, raids and other addon-restricted maps (the `Map` restriction), and whether the addon itself listed the fighter after `/reload`. The case Babuni raised, a monster attacking Babuni while another player hits the same monster, is not covered: the monster's target is Babuni, and no documented API names the other attacker during combat. The Combat Log is restricted, `C_DamageMeter` is `SecretWhenInCombat` and stays a post-combat source, threat APIs need the player's unit token already, `UNIT_COMBAT` names only the damaged unit, and `UnitIsTapDenied` says only that someone else tagged the monster.

## Unreleased — fighters from monster nameplates (2026-11-26)

- Babuni noticed that during a fight, another player fighting a monster nearby usually appeared only after a mouseover. Cause found in the source: in combat the only automatic identity sources were target/mouseover/soft target, their `…target` units, party targets, friendly nameplates (off for Babuni) and buffs. `CheckInteractDistance` is skipped in combat, the Combat Log is protected, and `C_DamageMeter` is read only after combat. Nothing exposed a stranger fighting their own monster.
- `NAME_PLATE_UNIT_ADDED` now records non-player plates in `S.P.mobPlates`. `Detection.ConsiderMobTargets` (called from `Detection.Scan`) checks `<plate>target` for each, with origin `mob_target` (“Fighting a monster nearby”). `UNIT_TARGET` on a tracked plate lists a newly engaged player at once and calls `Publish` only when that player was not already listed. `BuildLiveUnitMap` includes `<plate>target`, so `ValidatePresence` keeps confirming them while the monster still fights them; when the plate goes away the normal 15 s grace applies.
- Cost: O(visible monster nameplates) per 0.5 s Scan and per 5 s presence check; no SavedVariables walks, no new tickers. `NAME_PLATE_UNIT_REMOVED` and `ClearSightings` drop plates.
- Requires enemy nameplates to be shown; the addon does not change CVars. If Forever seals a plate target's name or `UnitIsPlayer` in combat, `Util.PlainString`/`PlainBool` reject it and nothing is listed from that path. That is unverified live.
- `tests/test_mob_target.lua` covers listing in combat with no range check, self exclusion, `UNIT_TARGET` switching, untracked units ignored, presence kept while engaged, and grace after the plate goes. Live Forever retest required.

## Unreleased — cut-corner frame in Morkahja colours (2026-11-26)

- Babuni asked for a slightly nicer frame that stays plain: no sharp corners, and a little of the Morkahja look with its two colours. The colours were taken from `MorkahjaWebApp` (`morkahjaText.css`): gold `#ffcc66` and deep red `#330000`, as `C.BRAND_GOLD` / `C.BRAND_RED`.
- `UI.Chrome` no longer uses the tooltip backdrop. It builds the fill and a 1 px gold outline from colour textures, with a 5-unit chamfer (`C.CHROME_CUT`) drawn as a 1 px stair, so no texture files or rotation are needed. `UI.SetChromeAlpha` replaces the `SetBackdropColor` calls in `UI.ApplyBackground`. The fill is `C.CHROME_FILL`, near-black with a faint warm cast.
- `UI.BrandRule` replaces the flat separator under the tabs: gold fading out to both ends (`SetGradient` when available, flat gold otherwise) over a deep-red line. The selected tab paints deep red with a gold border and label. Rows, Invite and mark colours are unchanged.
- A mock preview was rendered outside the game; the in-game look is not yet checked.


## 0.4.11-beta — 2026-11-13

- Babuni asked to tag and publish the rating-window fixes. The tag is `v0.4.11-beta`. Filling the last party slot, and a member going offline, no longer open **How was this player?** The window opens when someone actually leaves, or when the party ends.
- Automated checks passed before the tag, and GitHub's pre-release verification passed on the push. The GitHub prerelease is https://github.com/babunidev/SocialForever/releases/tag/v0.4.11-beta. CurseForge was not checked in this pass. These two prompts were not rechecked in a live group before publication, so this release does not claim that in-game confirmation.

## 0.4.11-beta — a disconnect is not someone leaving (2026-11-13)

- A party member who disconnects was still opening **How was this player?** while their slot remained in the group.
- `Group.PartyKeys` required `UnitIsConnected`. An offline member dropped out of the roster diff and looked like a leave. The slot now counts for as long as it exists, online or offline. Nearby still drops offline group members; that list is separate from the rating window.
- If the slot exists but the name cannot be read, the previous roster is kept and nobody is asked. `tests/test_group_rate.lua` covers a disconnect with no prompt, then the same person actually leaving.

## 0.4.11-beta — a full group is not someone leaving (2026-11-13)

- Babuni saw **How was this player?** for Unknown ("Grouped 8 times") every time the last person filled the group, including from the group finder. Nobody had left.
- The roster diff treated a party slot with no real name as a member, then as a member who left once the real name replaced "Unknown". `Util.IsPlaceholderName` rejects that client placeholder. While any party slot still exists without a real name, `Group.RefreshRoster` keeps the previous members and does not open the rating window.
- `UNIT_NAME_UPDATE` on party and raid units runs the same refresh once the name arrives. Login cleanup drops a stored Unknown memory so the old grouped count is not kept. This walk is only in `Util.InitDB`, not on Scan, Publish, or roster ticks.
- `tests/test_group_rate.lua` covers a party filling through an Unknown slot, the real name arriving with no prompt, and a later real leave still opening the window. `tests/test_names.lua` rejects the placeholder key. Live Forever retest is still required.

## 0.4.10-beta — 2026-11-11

- Babuni asked to tag and publish the local work that had stayed unreleased after `v0.4.9-beta`. The tag is `v0.4.10-beta`. It includes one list during combat, secure name clicks, two-name display, self-exclusion, stricter presence, and the buff lifetime plus buff-caster tooltip.
- Automated checks passed before the tag. GitHub's pre-release verification also passed on the push. The GitHub prerelease is https://github.com/babunidev/SocialForever/releases/tag/v0.4.10-beta. CurseForge was still listing v0.4.9-beta when checked immediately after the tag. The live Forever checks still listed on the roadmap were not rerun for this publication, so this release does not claim those in-game checks are done.

## Unreleased — buff lifetime and buff tooltip (2026-11-11)

- Babuni noticed players who buffed them staying on Nearby for a long time. The 40s buff TTL was not the cause. Every aura update, including a full rescan when the payload is sealed, called `Remember` again and restarted `at` and the grace timer for as long as the buff remained.
- A buff caster is now remembered once per aura. Repeat updates for that same buff do not refresh the clock. The stored lifetime is `C.SEEN_TTL` (90s), the same cap as other nearby sightings, and the normal interaction grace still applies when no live unit confirms them. `C.BUFF_TTL` remains defined but is no longer used for this path.
- When the caster is known, the aura instance id is cached on `S.P.buffCasterByAura`. Settings → **Show buff caster** (on unless `SF.db.showBuffCaster == false`) hooks `GameTooltip:SetUnitAura` and adds `From: Name` on the player's own buff tooltip. Harmful auras are skipped. A sealed caster leaves the line off. Live Forever tooltip verification is still required.

## Unreleased — one list during combat (2026-11-10)

- Babuni did not want the list to swap when a fight starts. The combat overlay (`combatCover` / `combatRows` / `RefreshCombatList`) was a second visual list on top of frozen secure rows. That overlay is removed.
- List rows are ordinary buttons again. `UI.RefreshList` paints them during combat, including show, hide, height and anchors. Each row also has a secure `/target` button anchored to the list, not to the moving row. That button is hidden in combat by a state driver, so the window cannot be dragged or resized during a fight. The list itself still scrolls and repaints.
- Invite is the same normal button in the same place. A click calls `UI.DirectInvite` (`C_PartyInfo.InviteUnit` with the stored name), which Forever already allowed during combat. The button hides for grouped, blocked, Kill on Sight and other-faction players.
- Name clicks use a secure `/target` button in the same slot. Addon code never calls the protected targeting API. The button is hidden in combat by a state driver. The ordinary row then receives the click and prints `Targeting players isn't allowed in combat.`
- That button was created hidden, and the visibility driver does not show it until combat state changes. After a reload, or sometimes after a fight, the name was visible but the click never returned. `UI.SetTargetDriver` now clears the driver, shows or hides the button immediately, then registers `[combat] hide; show` again. `PLAYER_REGEN_ENABLED` always repaints once lockdown is actually over, including a one-frame retry, so every visible row gets its click back.
- The same-mob prompt still has its own secure Invite button. That prompt stays forced off.
- `tests/test_combat_lockdown.lua` now paints Combatmouse on the same row during a mocked lockdown, invites that name, refuses an other-faction invite, and asserts the protected targeting API is never called. A combat name click records the chat line. Live Forever retest is still required.
- Live BugGrabber then reported `ADDON_ACTION_FORBIDDEN` for `TargetUnit()` while Babuni was not in combat. Insecure addon code cannot call that function at all. Name clicks use a secure `/target` button again, parented to the list rather than the moving row. A state driver hides that button in combat. The ordinary row receives the click and `UI.NoteCombatTarget` prints `Targeting players isn't allowed in combat.` The print is throttled to once every two seconds.

## Unreleased — no invite for other-faction players (2026-11-10)

- Babuni saw a Horde player (other-faction name tint) with an Invite button. Row paint hides Invite when `Util.IsOtherFaction(key, entry)` is true, the same check that drives `C.ENEMY_FACTION_RGB`. `UI.DirectInvite` refuses other-faction keys too, using the Nearby entry for faction.
- `Util.MyFaction` is now cached in `S.P.myFaction` and cleared by `Util.InvalidateMeCache` (login / entering world), so row paint does not call `UnitFactionGroup("player")` per row. `FactionOf` stays O(1) lookups.
- If faction is unknown (no unit faction and no race mapping) the button still shows, matching the name color. `tests/test_combat_lockdown.lua` covers the hidden button and refused invite. Live retest pending.

## Unreleased — middle-ground Nearby linger (2026-11-10)

- After the stricter presence pass, Babuni found people leaving Nearby too quickly. Compared with GitHub `main` (`7526e49`): before, `SEEN_TTL`/`CHAT_TTL`/`UNIT_TTL` were 180s, buffs used the 180s unit TTL, grace was 18s trackable / 25s interaction, nameplate loss only started the grace, and unknown-range unit tokens refreshed forever.
- Babuni chose the middle ground: `C.STALE_TRACKABLE = 15`, `C.STALE_INTERACTION = 20`. `OnNameplateRemoved` now calls `MarkPresenceStale` (start grace) instead of the removed `DropIfNoLiveUnit` instant drop; a live unit seen again clears `unconfirmedSince`. Lifetimes stay at 90s / 60s chat / 40s buff, and unknown range still expires through the grace.
- With the 5s `ValidatePresence` tick, real removal is roughly 15–20s (trackable) or 20–25s (interaction) after the last confirmation. No new tickers or table walks. `tests/test_self_exclusion.lua` asserts the player survives just under the grace and is dropped after it. Live retest pending.

## Unreleased — keep Forever second names in player keys (2026-11-10)

- Babuni saw one-word names in Nearby (Neera, Faded, Kasai) and chat errors “No player named 'Alexandra' is currently playing.” Every Forever character has two names.
- Root cause: the realm-token fix made `Util.MakeKey` ignore the `realm` argument entirely. Forever unit APIs often return `UnitName` as `("Neera", "Faded")`, so the second name was dropped. One-word keys then passed the Sharing hello guard (which only skips two-word names) and whispered nonexistent players.
- `MakeKey` now joins the realm-slot value as the second name when the name is one word and the value is neither our own realm nor a `LooksLikeRealmToken` blob (`CAMWOWEU4Realm10RP`). Trailing realm tokens are still stripped.
- `Detection.KeyFromSender` is now just `MakeKey(sender)`; its first-hyphen split would have reduced `Neera-Faded-<token>` to `Neera`.
- `Util.MyKey` also caches `myKeyFull` (name + realm slot) so `IsMe` still recognises self if our second name equals the realm name. Constant-time; no hot-path walks.
- One-word records created during the broken build stay in SavedVariables as orphans; they are not deleted automatically. `tests/test_names.lua` covers the realm-slot second name and chat-sender token forms. Live Forever retest after `/reload` still needed.

## Unreleased — agent instructions and hot-path performance guardrails (2026-11-10)

- After the CPU peg, `AGENTS.md` gained mandatory hot-path rules and a “document every implementation step” table. `.cursor/rules/agents-md.mdc` always-applies those rules in Cursor for this project.
- GitHub `main` still had the older shorter `AGENTS.md` at the time of this local note; local Forever tree is ahead until Babuni asks to push.

## Unreleased — self exclusion and stricter presence (2026-11-10)

- Babuni still saw themselves on Nearby (including familiarity charges), especially around buff detection, and buffed players lingered too long.
- Root causes addressed: buff/GUID paths could miss self when only a caster GUID was available; `ValidatePresence` refreshed unknown-range unit tokens indefinitely; nameplate removal only shortened grace instead of dropping; interaction TTL was 3 minutes.
- Fixes: reject player GUID/unit everywhere identity is resolved; purge self from sightings and SavedVariables; nameplate loss drops immediately when no other live unit remains; unknown range goes through stale grace; buff TTL ~40s, general Nearby TTL ~90s, stale grace ~8–10s, presence tick every 2s.
- Regression coverage in `tests/test_self_exclusion.lua`. Live Forever retest still required after `/reload`.

## Unreleased — strip Forever GUID realm tokens from names (2026-11-10)

- Live buff detection (`GetPlayerInfoByGUID` / helpful aura casters) returned an internal realm token such as `CAMWOWEU4Realm10RP` that did not match `GetNormalizedRealmName`, so `MakeKey` appended it and the UI showed “Otto Bywater CAMWOWEU4Realm10RP”.
- Player keys never append realm. Trailing realm-like tokens are stripped from keys and from SpokenName / invite slash names. Name normalization tests cover the CAMWOW-style token.
- Babuni reproduced this on buff Nearby sightings in Forever. Automated `tests/test_names.lua` passes; live retest after `/reload` still needed for a fresh buff.

## Unreleased — settings, header, tooltip guild, mark vs familiarity color (2026-11-10)

- Settings keep only **Name size** and **Background**. Same-mob ask is forced off and removed from Settings; Memory reset menu entries are removed from Settings. Shared combat/activity detection remains for other features.
- Main top row: close, settings, region (zone) tab, Nearby tab.
- Tooltips can show `<Guild>` under level/race/class when `GetGuildInfo` has been read from a unit and stored on the sighting/player record.
- A centered/stacked tooltip with underlined section labels was tried in live Forever and rejected; compact default tooltip returned.
- Green/Yellow/Red marks color the left letter only. Names keep familiarity (or other-faction) tint; Kill on Sight may still tint the name.
- Repository docs (`AGENTS.md`, `docs/`, etc.) were restored into the Forever AddOns working tree. Workflow: `main` only, local test first, push/tag only when Babuni asks.
- Live layout/tooltip feedback came from Babuni in Forever. No push or tag for this pass.

## Unreleased — combat-time Nearby and inviting

- Live use showed that the 0.4.8 protected-frame hotfix had become too conservative: detection continued during combat, but a player discovered by mouseover could remain invisible until combat ended.
- The secure target rows are still never rearranged or rebound during combat. Instead, `UI.RefreshCombatList` paints current Nearby entries into a separate normal-frame overlay that can safely change geometry, visibility, text and colors while lockdown is active.
- Fresh combat discoveries are placed ahead of the stable overlay order so a new mouseover remains visible even when the pre-combat list was already full.
- The combat overlay uses a normal Invite button calling `C_PartyInfo.InviteUnit` from the user's deliberate click with a plain stored player name. The ordinary out-of-combat rows and same-mob prompt keep their existing secure macro paths.
- The overlay deliberately intercepts the frozen secure rows underneath. A newly displayed combat entry therefore cannot accidentally fire an old target macro; secure click-to-target is restored only by the full post-combat repaint.
- Automated tests verify that the combat painter never touches protected-row geometry and that the direct invite helper receives the intended player name. Actual combat-time behavior still requires live Forever testing.

## Unreleased — recognition/list synchronization

- A live inconsistency showed the familiar-player thought could appear before the same player was visible in Nearby.
- Recognition now treats the current Nearby set as a hard prerequisite at fire time.
- Deliberate target recognition first runs that target through `Detection.ConsiderUnit(..., "target")` and publishes the resulting Nearby state before scheduling the chat thought.
- Delayed recognition is discarded if the player is no longer Nearby.
- If recognition becomes ready during combat lockdown, it is queued until `PLAYER_REGEN_ENABLED`, after detection and the deferred secure-row repaint, so the chat message cannot outrun a list that is intentionally frozen in combat.

## Unreleased — sighting provenance

- Nearby sightings now retain a bounded set of verified origin codes for the current appearance instead of exposing the internal coarse `trackable` / `interaction` source field.
- The tooltip renders those origins as **Nearby because**, with human-readable labels such as target, mouseover, nameplate, group proximity, chat/emote, crafting, fighting, helpful aura, trade, duel and resurrection.
- Repeated evidence is deduplicated and multiple real pathways can accumulate during one sighting. Origins disappear when that sighting expires; they are not stored as permanent judgments about a player.
- **Seen before** was clarified to **Seen before in** so historical place memory remains visibly separate from present detection provenance.

## Unreleased — nearby activity detection review

- Live observation showed a player fighting and then skinning directly beside Babuni without appearing in Nearby.
- The existing craft path only handled `CHAT_MSG_TRADESKILLS` / `CHAT_MSG_SKILL`; `CHAT_MSG_SYSTEM` was registered but returned after invite-decline handling, even though craft announcements can arrive there.
- Craft detection now consumes `CHAT_MSG_TRADESKILLS` directly, checks craft-shaped `CHAT_MSG_SYSTEM` lines, prefers event GUID/sender identity, and uses Blizzard's localized craft templates when available.
- `CHAT_MSG_SKILL` was removed from nearby-craft detection because it is principally a local skill-gain event, not evidence that another nearby player crafted.
- The Combat Log chat-frame polling fallback was removed. Forever protects those lines from addon parsing; the supported post-combat path is `C_DamageMeter` when the other player participated in the same combat session.
- Skinning remains unverified as a direct nearby-player event source. It is a gathering action, and the addon must not infer a skinner's identity unless Forever exposes an identity-bearing event or unit token.


## 0.4.8-beta — combat-lockdown hotfix

- Live Forever testing produced `[ADDON_ACTION_BLOCKED] AddOn 'SocialForever' tried to call the protected function 'Button:SetHeight()'` from `UI.RefreshList`.
- Diagnosis: list rows are `SecureActionButtonTemplate` frames. The existing combat path avoided rewriting secure macro attributes, but still changed protected row height, anchors, width and visibility while `InCombatLockdown()` was true.
- `UI.RefreshList` now defers the entire secure-row paint during combat and marks the list dirty. Detection and memory state continue updating.
- `UI.OnMainAnimUpdate` also pauses secure-row fade/hide animation during combat so an already-running animation cannot mutate a protected row after lockdown begins.
- `PLAYER_REGEN_ENABLED` forces one clean repaint when deferred list work exists.
- Added `tests/test_combat_lockdown.lua` plus a static assertion for the post-combat flush. Automated verification is not a live-client retest; the original reproduction must still be checked in Forever.
- A second live error then showed `Util.Interact` reaching protected `CheckInteractDistance` during combat. The helper now returns `nil` before invoking that API whenever combat lockdown is active. This matters because `pcall` catches Lua errors but does not prevent the client from raising `ADDON_ACTION_BLOCKED`.
- Babuni directed immediate 0.4.8-beta release preparation because both failures affect normal combat use. The release candidate passed automated verification. A focused live Forever retest then reproduced combat without either previously observed BugGrabber protected-action error recurring; broader addon verification remains separate.


## 0.4.7-beta — Forever release preparation

- Added `.github/workflows/verify.yml` and a repository-local `tests/` suite so deterministic pre-release checks run automatically on pushes, pull requests, and manual workflow dispatches.
- CI validates all seven Lua modules, SavedVariables cleanup, identity icons, familiarity/recognition, reset behavior, raid proximity and call counts, sorting, detection separation, same-mob prompt-only behavior, sharing privacy, player-name normalization, static cleanup, TOC references, and a clean re-extracted package. These are automated/mock checks only, not in-game verification.

- Removed friend auto-invite UI/state and the empty `UI.TryAutoInvite` path; friend detection remains for future highlighting.
- Removed `sameMobAutoInvite`, `sameMobApiInvite`, `InviteByKey`, and the automatic same-mob branch. The existing same-mob prompt remains opt-in and its Invite action is a secure user click.
- Rebuilt the icon map from Blizzard's official Forever race/class matrix, including the six new combinations and Skyborne Mage/Shaman faction options; later-client Draenei/Blood Elf/Death Knight combinations were removed.
- `IdentityIcon` now prefers a known class icon before a generic race portrait.
- Group roster caches retain unit tokens; validation reuses them instead of a second full raid sweep, and raid members without positive nearby evidence can stale out.
- Added a `C.SORT_EVERY` UI refresh ticker so distance/recency can be reconsidered without membership changes.
- Added `LICENSE` (MIT) to align GitHub with the existing CurseForge license declaration.
- Automated/local verification is green. Babuni approved preparing 0.4.7-beta for public release before final launch-day in-game verification; live Forever behavior remains unverified and any client-specific defects found after servers open will be handled in a follow-up version.
- Release commit `4c71618fa453619cfae6144d6fe8f576b995c60b` was tagged as annotated `v0.4.7-beta`; the matching GitHub prerelease was published on 2026-11-04.
- The tag-triggered CurseForge beta for game version 1.60.1 reached **Processing**. That confirms the integration accepted the tag, but does not yet count as CurseForge approval or completed publication verification.


## 0.4.6-beta — Cleaner hover tooltip

- `UI.ShowTip`: drop empty General / Your mark / Flags lines. Keep General tally and Flags list only when non-empty; name color already carries the mark.
- Last seen / Seen before use the same `Label: value` shape as Been nearby (`Last seen: Astranaar`, `Seen before: Ashenvale, Darnassus`); time-ago phrasing removed.

## 0.4.5-beta — Familiar recognition thoughts

- Uses existing `nearbyTimes` / `FamiliarityBand` (blue/purple only). No new score.
- `Detection.Publish`: keys newly in `S.nearby` (not zone) call `Memory.NoteNearbyRecognition` after `S.armed`; random delay 2–5s (0.5s steps) then `FireRecognition`.
- `PLAYER_TARGET_CHANGED` → `Memory.NoteTargetRecognition` (immediate if eligible).
- Persist `rec.lastRecognitionAt` via `Util.Now()` / `GetServerTime`; cooldown `C.RECOGNITION_COOLDOWN` 1200s. Skip if grouped, white band, or pending.
- Chat: muted gray `DEFAULT_CHAT_FRAME:AddMessage`, no addon prefix, no sound.
- Settings Memory: reset one (name + confirm) / reset all; clears players, remote, invite/hello/peer runtime for those keys; keeps UI prefs.
- `NoteNearbyPlace`: on new sighting (`isNew`), charge `nearbyTimes` only if `CurrentArea()` differs from saved `lastFamiliarityPlace` (fallback `nearbyArea`). Same place after drop/reload does not increment; `lastFamiliarityPlace` set only when charging.

## 0.4.4-beta — Flags stay personal; Nearby count matches rows

- Wire `D` messages still reserve the flags field for older clients, but `Sharing.Encode` always sends it empty and `StoreRemote` ignores incoming flag text.
- `Memory.FlagCounts` only reads your own `players[key].flags`. Tooltip no longer shows `xN` from remote votes.
- `ToggleFlag` / `AddCustomFlag` no longer `Touch` or `ShareSubject`. `HasOpinion` / `NoteEmpty` are mark-only so flag-only records are not pushed to peers.
- README: marks shared, flags + declines + KOS personal.
- `IsListHovered` no longer uses `list:IsMouseOver()` (EnableMouse false chrome). That kept `listFrozen` stuck over empty space so `PaintListTabs` showed live `S.nearby` counts while `displayOrdered` stayed empty.
- Frozen refreshes adopt brand-new Nearby/Zone keys into `displayOrdered` and paint via `scrollOnly`; otherwise tab counts use `displayNearCount` / `displayZoneCount`.
- `OnPlayerAura`: if `updateInfo` / `addedAuras` missing or secret, `ScanPlayerHelpfulCasters` walks HELPFUL auras (GetAuraDataByIndex or UnitAura).

## 0.4.3-beta — Declined invite counter

- `CHAT_MSG_SYSTEM` decline match already painted Invited→Declined; `UI.NoteDecline` now also calls `Memory.NoteDecline`, which increments `players[key].declines`.
- Tooltip shows **Denied invite: N time(s)** in red under Grouped together when count > 0. Rate-popup history line mentions declines too.
- Count is personal memory only; not shared over addon whispers.

## 0.4.2-beta — Invite send path honesty

- Forever rejects programmatic `InviteUnit` even when `pcall` succeeds. `sameMobApiInvite` starts false and `InviteByKey` only runs after a proven API; same-mob auto falls through to the secure Invite popup instead of marking Invited + a 5-minute cooldown with no send.
- `EvaluateSameMobGrouping` no longer burns `sameMobStamp` on an empty candidate list. `QueueDamageMeterHarvest` retries (up to 6) through lockdown and empty meter so prompts are not deferred to a later fight.
- Same-mob prompt pending flag replays on `PLAYER_REGEN_ENABLED`.
- List Invite / same-mob Invite PostClick only paints Invited when `UI.InviteArmed` matches key + macrotext; invite visibility uses `invite.secureKey`, not the row target key. Tooltip and README mention invitee combat deferral.

## 0.4.1 — Tabs, same-mob grouping, Nearby-only memory

- List split into Nearby (area/subzone tab) and Zone (General roster tab); zone list shows up to 100 with `100+` when full.
- Subzone purge delayed 15s; combat list display + click shield retained.
- `sameMobAsk` / `sameMobAutoInvite` (default off, mutually exclusive). After regen + meter settle, DamageDone spell target details find shared mob names; ask popup or `C_PartyInfo.InviteUnit` / fallback secure Invite; 5-minute per-player cooldown.
- Familiarity and place history only from Nearby; zoneTimes counter and tooltip line removed.

## 0.3.2 — Immediate mark paint while frozen

- `UI.PaintRowAppearance(key)` refreshes mark letter/colors (and invite block) for one row without reordering; called from SetColor / ToggleKos / flags after RefreshList.
- Leaving the list always force-rebuilds once so deferred detection/sort catch up; mark/KOS invalidates the 3s stable-sort hold; menu hide re-checks freeze; mid-paint RefreshList sets listDirty instead of dropping the update.

## 0.3.1 — List stability + target priority

- Current player target (if present in Nearby) is pinned to the first Nearby row; pin updates on `PLAYER_TARGET_CHANGED` via existing Scan/Publish and forces a resort when the pin changes so the 3s stable-hold cannot bury them.
- Hovering the list container, rows, Invite buttons, or scrollbar sets `S.listFrozen`; `UI.RefreshList` then marks `S.listDirty` and only refreshes target chrome. Detection keeps running underneath.
- On mouse leave of the whole interactive area, one rebuild applies (`skipMove`) with current sort + pin. Scroll/resize while frozen repaints from `S.displayOrdered` without adopting live additions/removals.

## 0.3.0 — Multi-file split

- Split the former single `SocialForever.lua` into load-ordered modules: `Core`, `Memory`, `Group`, `Detection`, `Sharing`, `UI`, `Events`.
- Shared namespace is `SocialForever` (`SF`), with `SF.Const`, `SF.State` (including former `P` as `SF.State.P`), `SF.Util`, and per-module tables. `SocialForeverDB` schema unchanged.
- No player-facing behavior change intended; slash commands and the addon compartment still enter through `Events.lua`.
- Pushed to GitHub without a release tag so CurseForge does not pick this build up.

## 0.2.32 — Nearby presence validation

- Every 5 seconds, only the current Nearby set is checked against live unit tokens (target, mouseover, soft targets, party/raid, nameplates, and the usual chains).
- A real distance over 50 yards removes them immediately. No matching token starts a short unconfirmed window (about 18s for trackable sources, 25s for interaction sources), then they leave Nearby.
- Missing a token is not treated as proof they left. Group members are not aged out while still grouped. Nameplate remove accelerates the stale timer without an instant drop.
- The 3-minute TTL remains the final fallback.

## 0.2.31 — Plumbing optimization pass

- The 0.5s unit scan still runs, but the list only rebuilds when the displayed nearby/zone set, group status, or current target actually changes. Quiet TTL refreshes no longer repaint.
- Fade/move OnUpdate is armed only while an animation is active, then cleared.
- Familiarity maximum is cached and updated when nearby/zone counts rise, instead of walking the whole saved DB every refresh.
- Damage meter harvests once per finished combat (debounced), current session only, GUID-deduped.
- General roster events debounce to one scan; the safety refresh is every 60s. Login still loads the roster promptly.
- Combat-log chat polling only Publishes when it finds a new player link.
- Raid members/targets scan on a 3s ticker that exists only while you are in a raid. Group membership is a cached lookup for party and raid, so Invite hides for raid mates too.

## 0.2.30 — General roster reader fixed again

- You were right: after 0.2.29 it still only showed talkers.
- Modern roster info returns `name, owner, moderator, guid`, not an 8th-slot GUID. The code was dropping GUIDs and often querying with the chat channel number instead of the ChannelFrame display index.
- It now tries the display index and the channel number, uses the listed member count from the channel UI, and only selects General when the roster is empty so the client fills it.

## 0.2.29 — General roster actually loads

- **In this zone** was meant to list people on the General channel roster, not only people who talk.
- Finding General used the wrong return from the channel API, so the roster never loaded. Speaking in General still worked.
- General is found through the joined-channel list, then the display list, and the roster refreshes more often.

## 0.2.28 — Other faction reads dusty red

- Opposite-faction names use a muted dusty war-red so they stand out from your own side.
- That color is not the bright Red mark. Green, Yellow, Red, and Kill on Sight marks still win when set.
- Faction comes from the unit when seen; race fills it in for the classic races. Skyborne can be either side, so they need a real faction read.

## 0.2.27 — No offline echoes on Nearby

- Offline party or raid members were still treated as grouped, so Nearby kept refreshing their timer and never let them expire.
- The damage meter also walked older combat sessions, and GUID name lookup works for offline characters, so yesterday's groupmate could be re-added after every fight.
- Offline group members are dropped. Meter and GUID paths only count players the client still has as a live connected unit. Old stored meter sessions are ignored.

## 0.2.26 — Race, class, and level on the list

- The level sits to the right of the name in class color, instead of being glued onto the name text.
- Between the name and the level is one icon chosen for that race and class together, including Skyborne.
- Race and class are remembered when the client exposes them, so the icon can still show later from GUID or unit data.

## 0.2.25 — More ways to notice people

- Friendly nameplates you turn on yourself can feed Nearby. Social Forever never flips that setting.
- A player who buffs you, or resurrects you, can appear Nearby when Forever still exposes the caster.
- After combat ends, other players from the damage meter can appear Nearby when that data is readable.
- The General channel roster and yell fill **In this zone** only. They do not raise familiarity.
- Raid members in range and a few more unit tokens are scanned. Secret values are skipped, not forced.

## 0.2.24 — You are not nearby

- Your own name could show in the list when one path stored it with a space and another with a hyphen. Those forms are treated as the same person, and you stay off the list.

## 0.2.23 — No false “not playing” for two-word names

- Hello whispers were still going out for hyphenated two-word names such as `Lyrianda-Nik`. The client looks that up as a spaced name and prints that nobody is playing.
- Two-word names are not whispered. One-word names still exchange marks as before.

## 0.2.22 — Sealed names in a dungeon

- In a dungeon while grouped, reading a sealed unit name could error when the list refreshed. Those names are skipped instead of compared.

## 0.2.21 — Close sits on the left

- The close **x** is in the top-left corner, so it is harder to hit by mistake when using the gear.
- Hovering the **x** shows how to open the window again with `/sf` or `/socialforever`.

## 0.2.20 — Fade, then move, then fade back

- A name that is about to change place fades to half opacity while it is still in the old place. It moves at half opacity, then fades back to full in the new place.
- Names that are not changing place stay as they are.
- That fade takes twice as long as before.

## 0.2.19 — Three minutes, and a short history

- Nearby names stay for 3 minutes. The time on the tooltip is in whole minutes: just now, 1 minute ago, 2 minutes ago.
- Last seen includes the subzone, such as **Last seen 1 minute ago in Astranaar**.
- **Seen before in Ashenvale, Darnassus** lists the zones and dungeons where you have met them. A dungeon is stored by its dungeon name.
- The tooltip no longer explains the target click.
- If a click does not target that person, they leave the nearby list.

## 0.2.18 — Slower fades, and a dip when a name moves

- A new name fades in from invisible. It no longer pops in at full strength and then fades.
- When the sort moves a name, that row dips to half opacity and comes back in the new place.
- A name that leaves fades out over three seconds. At zero opacity it is removed, instead of the old fast pulse.

## 0.2.17 — Chinese names are readable

- A Chinese name was already on the list, but the letters drew as empty boxes. The list had switched to a Latin-only font. The portrait still used the game font, which has those characters.
- The name line now keeps the game font, including Chinese and other scripts. The 16, 18, and 20 size choices still apply.

## 0.2.16 — The window loads again

- 0.2.15 never started. Lua stopped the file while it was loading, so the list, the gold target frame, and the fades from that build never appeared.
- 0.2.16 loads. The target row still keeps its gold frame and warm background.

## 0.2.15 — The current target stays marked

- The row for your current target keeps a gold frame and a warm background after the mouse leaves, so you can see who you have targeted.

## 0.2.14 — Fade in, pulse, fade out

- A name fades in when it joins the list.
- A name that leaves pulses in opacity, then fades out, instead of vanishing in one step.

## 0.2.13 — Only the current subzone outdoors

- Out in the world, a nearby name from another subzone is removed as soon as you leave that subzone, even if time is left on the timer. The list stays the people around you.
- Inside a capital city the whole city is still one place, so the bank and the auction house do not clear each other.
- Group members stay with you.
- The tooltip says **In this subzone, Goldshire** when it matches, or **Met in Northshire** when the stored place is somewhere else. In a city it says **In this city**.

## 0.2.12 — No false “not playing” message

- Mousing over a two-word name was sending a hidden addon whisper to that name, such as `Statefarm Dotcom`. The client looks that whisper target up and prints that nobody by that name is playing, even when they are online.
- Those whispers are skipped. There is no `/who`. One-word names still exchange marks as before.

## 0.2.11 — Tooltip follows the list

- The hover tooltip closes when its row leaves the list, including when a zone change clears the window. It no longer stays stuck on screen.
- The tooltip keeps **Last seen** and no longer shows when the name drops off.

## 0.2.10 — Timers, and leaving the last zone behind

- The tooltip shows how long ago a name was last seen, and how long until it drops off the list. Group members say they stay while they are in the group.
- The list sorts by this zone first, then by how often you have seen them, then by who has more time left. A familiar name from another zone no longer sits above the people who are actually here.
- 30 seconds after the main zone changes, names still tagged with the previous zone are removed. Anyone seen again in the new zone keeps their place. Booty Bay no longer inherits a city full of people from the zone you just left.

## Docs — README and this log

- `README.md` is the player-facing page for GitHub: install, the list, invites, colors, marks, and how shared marks work.
- This file is the running history. New steps go at the top while development continues.

## 0.2.9 — Level, and a calmer memory of places

- The level sits beside the name once the game has reported it.
- A nearby count is stored with the place you met that person. Coming back in that same place does not add another count. A different place does, and only when they enter the list again.
- Ironforge, Stormwind, Darnassus, Orgrimmar, Thunder Bluff, Undercity, the Exodar, Silvermoon City, Shattrath City, and Dalaran each count as one place. Their subzones do not add extra meetings.
- Out in the world, the subzone is the place.
- People still on the timer from another subzone drop under the people in the subzone you are standing in, so clicking down the list starts with who is actually there.
- Group members keep the place you are in now, so they stay with the top of the list while you travel together.

## 0.2.8 — Longer nearby memory, and the place in the title

- Nearby names stay for five minutes. Activity starts that time over.
- The title shows the current subzone, then the nearby count, such as `The Great Forge (4)`.
- The first version of the place rule treated a subzone change as a brand-new meeting. 0.2.9 replaced that with a remembered place.

## 0.2.7 — Marks and flags only

- Ignore, Add to Friends, and the star row left the right-click menu.
- The menu is the mark, the flags, a box for a flag of your own, and kill on sight.

## 0.2.6 — Ignore crash, and a friend button that could not run

- Ignore crashed because it called `Touch` before that function existed.
- Add to Friends was calling a protected friend API from the menu, so the click did nothing. A secure `/friend` button was tried here, then both actions were removed in 0.2.7.

## 0.2.5 — A calmer list, and an invite button that is separate from the name

- The order of the list refreshes every 3 seconds. New people still appear immediately.
- The right-click menu stays open until the mouse button is released. A click outside closes it after that.
- The invite control sits beside the name. It reads Invite, Invited, or Declined.
- The invite uses the full name, such as `/invite Chad Thorne`.
- Leaving the group puts a stuck Invited button back to Invite.

## 0.2.4 — How often you have seen someone

- A person is counted once each time they enter a list, not on every refresh while they remain.
- The tooltip shows **Been nearby** and **Been in the same zone**.
- Nearby hold was one minute in this version, and group members stayed on the list.
- Names go white, blue, then purple against the person you have seen the most.
- A mark or kill on sight still uses its own color.
- People you have seen more often sit higher. The rating window also opens when one player leaves the group.

## 0.2.3 — Invite click no longer fights the name

- The invite button is a sibling of the name row, so the two clicks do not share one secure button.
- Both clicks run on mouse down. Invited paints immediately, with no timer in between.
- The tooltips show the exact `/target` and `/invite` lines.

## 0.2.2 — Targeting from the list

- Name rows are secure buttons on a plain list, with a scroll offset. They are not inside a scroll frame, which was swallowing the click.
- Left-click runs `/target` with the first name.
- Secure buttons are left untouched while you are in combat, so the list freezes instead of erroring.

## 0.2.1 — The window, the zone, and who stays visible

- Nearby players are the top section. People who speak in General are **In this zone**, for 10 minutes.
- The gear replaces the old font toggle. It sets auto-invite, name size (16, 18, or 20), and background opacity.
- The window can be resized from the bottom-right grip. Size and place are saved.
- Two-word names display with a space. Slash commands use the spoken name.
- Kill on sight sorts to the top of a section and shows a red K when there is no other mark.
- Ignore, at this point, kept the player on the list with a red mark and an Ignored flag, sorted last. That menu row was removed in 0.2.7.
- Mobs are kept out. A two-word name is taken from a crafting line, not from combat prose.
- Distance sorts closest-first when the game reports a real distance.

## 0.2.0 — First playable list

- A small window above the chat frame lists nearby players.
- Green, yellow, and red marks, flags, and a custom flag.
- After a party ends, up to four people can be rated Again, Okay, or Bad.
- Other copies of the addon can whisper marks and flags. Green is +1, yellow is 0, red is −1.
- Memory is account-wide in `SocialForeverDB`.
- Nameplates were tried and removed. Sightings come from speech, emotes, crafting, the cursor, and units the game is already tracking.
- Background friend invites were removed from the ticker. This client blocks an invite that is not a real button click.
