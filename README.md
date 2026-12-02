# Social Forever

**Author:** Babuni.dev

**Social Forever remembers the people you meet while playing World of Warcraft: Forever.**

While you quest, the same players often cross your path again and again. Social Forever keeps a small list of those people above your chat so they are easier to recognize, target, invite, and remember the next time you meet.

Over time, strangers can become familiar names.

Built by **Babunigaming** for **World of Warcraft: Forever** (Interface 16001).  
Current version: **0.4.12-beta**

## What it does

Social Forever keeps track of players you encounter and gives you a simple social history for them.

You can:

- See recently encountered players in a small movable window.
- Click a name to target that player.
- Invite them directly from the list.
- See how often you have encountered them before.
- See where you have met them in the past.
- Mark players as **Green**, **Yellow**, or **Red** based on your experience with them.
- Add flags such as **Really friendly**, **Generous**, **Weird**, or **Bad behavior**.
- Create your own custom flags.
- Mark someone as **Kill on sight**.
- Rate party members after a group ends.
- Exchange marks with nearby players who also use Social Forever.
- Quietly notice familiar faces again (blue or purple names) with a soft chat thought.

Your social memory is stored account-wide in `SocialForeverDB`.

## The player list

The window is split into two kinds of players.

### Nearby

Players the addon has recently detected around you appear at the top.

A nearby player can stay up to about **90 seconds** after the last confirmed sighting. Someone who buffs you is noted once, then leaves on that same timer. The buff staying on you does not keep them listed. Presence is checked every 5 seconds. If the client can prove they are more than 50 yards away, they leave right away. If their nameplate disappears or they stop showing up on any unit token, they linger for a short grace period (about 15 seconds, or 20 for chat, buff, and other interaction-only sightings) before leaving. Seeing them again clears that and keeps them. You never appear on your own list.

Out in the world, moving into another subzone removes players from the previous subzone immediately. Capital cities are treated as one larger place, so walking between areas of Ironforge or Stormwind does not clear everyone from the list.

Party members remain while they are still in your group. Raid membership by itself does not prove proximity; raid members still need positive nearby evidence to stay on Nearby.

### In this zone

**In this zone** lists people who are on your **General** channel roster (you must be joined to General — you do not need to speak). People who speak in General, and people who yell, are added the same way.

They remain there for **10 minutes** after speaking, or while they stay on the roster.

You do not need to say anything yourself. Roster-only and yell names do not raise familiarity. A real encounter (mouseover, buff, nameplate, and so on) still can.

A player who is already in the Nearby section is not shown twice.

When you change to another main zone, players left over from the previous zone are cleared after about **30 seconds**.

## How players are ordered

The list tries to keep the most relevant people near the top.

It prioritizes:

1. Players in your current zone and area.
2. Players marked **Kill on sight** within their section.
3. People you have encountered more often.
4. Players seen more recently.

The order refreshes every few seconds rather than constantly jumping around.

The same list stays up during combat. People can still appear, leave, and be invited from those rows. Clicking a name to target them waits until the fight ends.

New names fade in, departing names fade out, and names that change position briefly fade before moving.

## Targeting and inviting

Social Forever never sends invitations automatically. Every invitation remains a deliberate click on the Invite button. That button stays on the same list during combat and can send the invite while the fight is still going.

Click a nearby player's name to target them. During combat that click does not target, and chat says **Targeting players isn't allowed in combat.**

If the target does not resolve to that player, Social Forever removes them from the nearby list rather than pretending they are still there.

Your current target is highlighted with a gold frame.

The button beside a player can show:

| Button | Meaning |
| --- | --- |
| **Invite** | Ready to invite them. |
| **Invited** | An invitation has been sent. |
| **Declined** | They declined. You can click again to invite them once more. |

The invite button disappears while that player is already in your group and returns after they leave. Players from the other faction never get an invite button, since they cannot join your group.

If the other player is still in combat, their invite popup waits until they leave combat — that can look like a long delay even when your click already went through.

## Familiar faces

Social Forever remembers how often you encounter each player.

A “Been nearby” count rises when someone enters Nearby in a **new** place (subzone, or whole city in a capital). **Battlegrounds are counted once per player per match**, regardless of deaths, respawns, subzone changes or reloads; a later match can count again. If they leave the list and return in the **same** place — including after a reload — that does not add another count.

Names gradually change color based on how familiar that person is compared with the player you have encountered most often:

| Color | Familiarity |
| --- | --- |
| **White** | First encounter, or up to 30% of your highest count |
| **Blue** | 31% to 80% |
| **Purple** | 81% to 100% |

Players of the other faction use a dusty war-red instead of the familiarity colors, so they read as hostile without looking like a Red mark.

Green, Yellow, and Red marks appear as a colored letter on the left of the row. They do **not** recolor the name, so familiarity (or other-faction) tint stays readable. Kill on Sight still tints the name.

### Recognition

When a **blue** or **purple** familiar appears on Nearby (not only on the zone tab), or when you target them, Social Forever may print a quiet gray thought in chat, such as:

I've seen this Human Paladin before.

It waits a few seconds after they join Nearby so the list can settle first. Each person has a 20-minute cooldown that survives reload and logout. Party or raid members do not trigger it. There is no sound and no popup.

Hover over a player to see more of their history, including:

- Level, race, and class when known.
- Guild name, when Social Forever has seen that player on a unit token.
- Last seen: the place.
- Seen before: other zones or dungeons where you have met them.
- How many times they have been nearby.
- How many times you have grouped together.
- How many times they declined your invite (in red, when it has happened).
- Your mark and the shared mark, when set.
- Flags, when you have attached any.

Their level appears to the right of the name once WoW has reported it through your target, mouseover, or group. It uses that player's class color. Between the name and the level is a small icon for their race and class together (including Skyborne). A chat message by itself does not reveal a player's level.

## Marks, flags, and Kill on Sight

Right-click a player to add your own impression of them.

### Marks

- **Green** — someone you would happily group with again.
- **Yellow** — neutral.
- **Red** — someone you had a bad experience with.

### Flags

Flags are your private reminders. They stay on your machine and are never shared with other Social Forever users.

The built-in flags are:

- Really friendly
- Generous
- Weird
- Bad behavior

You can also create your own custom flags.

### Kill on Sight

**Kill on sight** is personal. It is never shared with other Social Forever users.

## Rating a group

When a party ends, or when someone leaves your party, Social Forever can ask:

**How was this group?**

Filling the last open slot does not ask. The game can call that new person Unknown for a moment, and that is not someone leaving. Someone going offline while they are still in the party does not ask either. The window opens when they actually leave the group.

Each player can be rated:

- **Again**
- **Okay**
- **Bad**

These become Green, Yellow, and Red marks.

Converting the group into a raid does not open the rating window.

## Shared marks

If another nearby player is also using Social Forever, the two addons can quietly exchange **marks only** (Green, Yellow, Red) through WoW's addon-message system.

Nothing is printed in normal chat.

Shared marks use a simple score:

- Green = +1
- Yellow = 0
- Red = -1

Your own mark is included in the result. The tooltip shows how many good, okay, and bad marks contributed to the shared impression.

Some information always stays personal and is never shared:

- Flags (including custom ones).
- How often you have seen someone.
- Kill on sight.
- How many times you have grouped with someone.
- How many times they declined your invite.

Two-word character names are not contacted through the hidden addon whisper because this client can incorrectly report those players as offline even while they are standing nearby.

## How "nearby" works

Social Forever does **not** scan every player within a fixed radius. WoW does not give addons a simple list of everyone standing around you.

Instead, Social Forever builds the nearby list from players the game has already exposed through things such as:

- Your target, mouseover, focus, or soft target. A player exposed by mouseover can enter Nearby immediately even while you are in combat.
- The player a monster is fighting, read from that monster's nameplate. This lists people fighting near you without a mouseover, also during combat, but only while enemy nameplates are on (Social Forever never turns them on for you).
- Friendly nameplates, if you have turned them on yourself (Shift+V). Social Forever never changes that setting.
- Someone who buffs you, when Forever still exposes the caster.
- A resurrection cast on you.
- Other players from the **current** damage meter after a fight ends, only while they are still online and present to the client.
- Party and raid members who are online and actually within range. Offline group members are not kept on the list.
- Say, emotes, trade-skill craft announcements, duel, and trade. Craft announcements can arrive through either the trade-skill or system chat event path.

**In this zone** is broader and weaker. It includes people who speak in General, people currently on the General channel roster, and yell. Being on that roster alone does not count as an encounter or raise familiarity.

The tooltip keeps current detection evidence separate from long-term memory: **Nearby because** explains how the current sighting entered the list, while **Seen before in** lists remembered places from earlier Nearby encounters.

Because of that, a silent player standing beside you may not appear immediately if the game has not exposed them to the addon yet. Skinning is a gathering action rather than a craft announcement, and no dedicated nearby-player Skinning event is currently verified; a skinner therefore still needs some other usable identity signal such as a unit token, nameplate, interaction, or shared Damage Meter session.

During combat the window keeps the same rows. A new mouseover can show up on that list immediately, and Invite on that row can still be clicked. A name click during combat prints **Targeting players isn't allowed in combat.**

Social Forever does not enable nameplates or use `/who` to build the list. Forever's protected Combat Log text is not parsed; post-combat combat discovery uses the built-in Damage Meter when available.

## Window and settings

The window normally sits above the chat frame. It is deliberately plain: a dark panel with cut corners and a thin gold edge, with a touch of deep red on the selected tab and under the tab row. Gold and deep red are the two Morkahja colours.

- Top row, left to right: close **x**, settings gear, region (zone) tab, Nearby tab.
- Hover the **x** for a reminder that `/sf` or `/socialforever` brings the window back.
- Drag the window or the list tabs to move it.
- Drag the `..` grip in the bottom-right corner to resize it.
- Use the gear button for **Name size**, **Background** opacity, and **Show buff caster**. Buff caster adds the player's name to your buff tooltip when Forever still tells Social Forever who cast it.
- Use the mouse wheel to scroll longer lists.
- Press Escape to close the right-click menu or group-rating window. The main Social Forever window stays open.

Use:

```text
/sf
```

or

```text
/socialforever
```

to show or hide the window. The addon-compartment button does the same.

## Installation

Copy the `SocialForever` folder into:

```text
Interface/AddOns/SocialForever
```

Then reload the game:

```text
/reload
```


## License

MIT. See [LICENSE](LICENSE).

## Development

The version-by-version development history is in [DEVELOPMENT.md](docs/DEVELOPMENT.md).

## Development documentation

- [Concept](docs/CONCEPT.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](CHANGELOG.md)
- [Architecture](docs/ARCHITECTURE.md) · [Design evidence](docs/DECISIONS.md) · [Development journal](docs/DEVLOG.md)
- [AI collaborator rules](AGENTS.md)

The journal distinguishes source-based reconstruction, human creative direction, AI assistance, and independently verified behavior.

## Documentation audit #32 — 27 October 2026

The original [development log](docs/DEVELOPMENT.md) and [changelog](CHANGELOG.md) remain the primary account of releases and corrections. The supporting [design](docs/DESIGN.md), [content/provenance](docs/CONTENT.md), [architecture](docs/ARCHITECTURE.md), [decisions](docs/DECISIONS.md), [development journal](docs/DEVLOG.md), and [AI collaboration](docs/AI_COLLABORATION.md) documents interpret them for the portfolio without inventing missing history.

**Current documented state:** last published tag **0.4.9-beta**, Interface 16001, plus **unreleased** local Forever work (slimmer settings, header order, guild on tooltip, marks vs familiarity color). The Nearby/Zone split matters: names in General do not prove physical proximity or count as personal familiarity. The familiar-thought mechanic uses a 20-minute per-player cooldown surviving reload/logout. Flags, KOS and declined invite counts are personal; compatible nearby users may exchange color marks, not flags. The 2026-10-27 documentation audit did not execute WoW, send invitations, inspect real player data or test migrations. Later betas passed automated/mock verification; broader live Forever verification remains ongoing. Unreleased local changes have not been pushed or tagged yet.
