# Whispers

**Text message leads for GTA VI's collectibles, right on the in-game phone.**

![Whispers: Leonida's secrets, by text message](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/1-poster.jpg)

People in the know text Jason and Lucia about things hidden around Leonida. Each lead is a riddle, not a waypoint: you get a few lines and a search area on the map, then you go look. If you're stuck, text back.

Every lead, contact, text and portrait in Whispers was made for this mod, with AI help.

## What it does

- **Ten contacts, 2,474 leads**, each with a specialty:

  | Contact | Knows about |
  |---|---|
  | Bev Tackett | flamingos, street art |
  | Tamsin Rahimi | loot boxes, hidden packages, chance encounters |
  | Dana Quiroga | stunt jumps, parachutes, standout vehicles |
  | Emmett Frost | safes, SCOOP containers |
  | Harlan Mensah | unique weapons, oddities |
  | Auguste Pell | trading cards, watches |
  | Idris Haddad | meteorites, quiet places to meditate |
  | Thuy Landry | hunting, fishing, gold doubloons, bottles, sunken treasure |
  | Theo Monroe | clothes, tattoos, hairstyles, things to scan |
  | Vicente Arroyo | magazines, comics, books |

- **A search area, not the answer.** The spot is somewhere in the circle, never at its center. Each hint shrinks it. Keep asking and you get the exact place, or close to it.
- **A real group chat.** Jason is calm and helpful, Lucia teases and swears a little. Switch characters and the conversation continues on the other phone.
- **Your whole history.** Scroll up in a conversation to read it all again.
- **Seven themes**, light or dark, and four color sets for the bubbles.
- **A notebook** in the app: your open areas, how far they are, and your finds with each contact.
- **Finds recognized by the game** for most collectibles. For the others, tell the contact you found it. They won't always believe you.
- **Rumors.** Rita, Wendell, Dex and Odette text you once in a while about something close by: odd people, strange signals, easy money, shipwrecks. They never say exactly what it is, except for Odette's secret places: the game doesn't keep track of those, so she tells you what to look for. If you're stuck, they give you the exact spot.
- **Close to what you know.** Leads stay in the part of the map you've explored, or just past its edge. You can open them up to the whole map.
- **As quiet as you want.** Contacts can write often, now and then, or only when you ask. No text arrives during a mission.
- **English and French**, same as your game by default. In Spanish, the app, Jason, Lucia and the rumors are translated, but the ten contacts write in English.

![Three conversations: a lead, a hint, a find](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/2-conversations.jpg)

![Search areas on the game's map](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/3-map.jpg)

![The contacts on the in-game phone](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/5-contacts.jpg)

![The notebook](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/6-notebook.jpg)

*The conversations in the first two images were rendered by the app outside the game. The others are in-game captures.*

## What you need

- GTA VI on PC, build 1.0.2.1, in story mode
- [VISE](https://github.com/letilav0/VISE) 1.2.1
- [phone-kit](https://github.com/dazacode/phone-kit) 0.3.0

These are the versions the mod is tested with.

## Install

1. Close the game.
2. Make a copy of your saves.
3. Get the zip from the [releases page](https://github.com/JGtm/Whispers/releases) and open it. Copy its `scripts` folder next to the game's program, where VISE already has its own `scripts` folder.
4. For Jason's and Lucia's photos, open `scripts/phone_kit/apps/pistes/photos`, right-click `get-photos.ps1` and choose **Run with PowerShell**. It reads the two photos from your own copy of the game. If you skip this, the app shows the letters J and L.
5. If you have phone-kit 0.3.0, open the `phone-kit-fix` folder and copy its `scripts` folder to the same place. Replace the file when asked. It keeps the phone from getting stuck after you put it away.
6. Start the game. The Host texts you within a minute or so, once things are calm.

To update, do the same. Your progress and the two photos stay.

## How to play

1. Take out the phone and open **Whispers**. A red dot on the icon means you have an unread message.
2. Read the lead. Select its search area to set it on your GPS.
3. Pick one of the two replies to get a hint, or to swap the lead for another one.
4. Once you have what you came for, your character replies and the area goes away.

In the app, everything works with the D-pad or the arrow keys. Hold up to scroll back through a conversation. The settings are at the top right.

## Your saves

By default, the mod adds a small note (4 KB at most) to each story save, so your finds match the save you load. It never edits the game's own data. It could still clash with a game update or another mod, so **keep a copy of your saves**.

Nothing is written before you answer The Host, or before five minutes without an answer. To turn it off, answer "Turn tracking off", or use **Follow my game** in the settings. Your finds then stay the same whatever save you load.

## Known limits

- Still being tested in the game: finds that follow the save you load, and the recognition of most kinds of finds, including Dex's and Odette's places.
- Without the included fix, phone-kit 0.3.0 can leave the phone stuck after you put it away. This has been [reported to its author](https://github.com/dazacode/phone-kit/issues/5).
- 0.31.0 itself was tested outside the game, not played yet. Earlier versions were played, with a controller and a keyboard.
- The contacts cover a selection, not every collectible in the game.
- Some leads mention several items in one place. The first one you find closes the lead.

## Uninstall

Close the game, then delete `scripts/pistes_sms.luau`, the two `scripts/pistes_sms_historique_*.luau` files, `scripts/lib/pistes_sms` and `scripts/phone_kit/apps/pistes`. Your progress and your messages are in `scripts/.data`, in the files whose names start with `pistes_sms`.

## Credits

- Rumor locations: [Side Mission Markers](https://github.com/Peron4TheWin/SideMissionMarkers) by Peron4TheWin (MIT), based on GTA Base; the place catalog of [VISE](https://github.com/letilav0/VISE) (MIT) for Dex's robberies; [Open GTA 6 Map](https://github.com/fbritoferreira/gta6) by fbritoferreira and contributors ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)), through LootGoblinTracker, for gangs, shipwrecks, secret places and the ten contacts' leads. Changes: a selection, with positions converted for the game.
- Object, vehicle and weapon data: CompletionistVI by bigFloofster (MIT) and Leonida-Map-Tracker (MIT). The game's names for flamingos were found by [Save Garage](https://github.com/NotHGM/save-garage). Card numbers: gta6-weapons-data, through LootGoblinTracker.
- Mission counters: gtavimap-native by sizzlins (MIT), [gta6-hash-database](https://github.com/NotHGM/gta6-hash-database) by NotHGM (MIT) and VISE.
- Jason's and Lucia's photos belong to Rockstar Games. The mod doesn't include them: `get-photos.ps1` reads them from your game.
- Made for this mod: The Host; Bev Tackett, Tamsin Rahimi, Dana Quiroga, Emmett Frost, Harlan Mensah, Auguste Pell, Idris Haddad, Thuy Landry, Theo Monroe and Vicente Arroyo, with their 2,474 leads; Rita Calloway, Wendell Pike, Dex Malloy and Odette Quill; and Jason's and Lucia's replies. All the portraits, except The Host's logo, are AI-generated.

This is a fan-made mod, not affiliated with Rockstar Games.

## Versions

### 0.31.0

First public version.

## License

The code, texts and portraits are under the [MIT license](LICENSE). The data taken from other projects keeps its own: see [THIRD-PARTY.txt](THIRD-PARTY.txt).
