# Whispers

**Text message leads for GTA VI's collectibles, right on the in-game phone.**

![Whispers: Leonida's secrets, by text message](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/1-poster.jpg)

People in the know text Jason and Lucia about things hidden around Leonida. Each lead is a riddle, not a waypoint: you get a few lines and a search area on the map, then you go look. If you're stuck, text back.

Every lead, contact, text and portrait in Whispers was made for this mod, with AI help.

## What it does

- **Ten contacts, 2,655 leads**, each with a specialty:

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
- **Seven themes**, light or dark, four color sets for the bubbles, and two sets of contact pictures: illustrated portraits or 3D avatars.
- **A notebook** in the app: your open areas, how far they are, and your finds with each contact.
- **Finds recognized by the game** for most collectibles. For the others, tell the contact you found it. They won't always believe you.
- **Rumors.** Rita, Wendell, Dex and Odette text you once in a while about something close by: odd people, strange signals, easy money, shipwrecks. They never say exactly what it is, except for Odette's secret places: the game doesn't keep track of those, so she tells you what to look for. If you're stuck, they give you the exact spot.
- **Close to what you know.** Leads stay in the part of the map you've explored, or just past its edge. You can open them up to the whole map.
- **As quiet as you want.** Contacts can write often, now and then, or only when you ask. No text arrives during a mission.
- **English and French**, same as your game by default. In Spanish, the app, Jason, Lucia and the rumors are translated, but the ten contacts write in English.

![Three conversations: a lead, a hint, a find](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/2-conversations.jpg)

![Search areas on the game's map](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/3-map.jpg)

![Contact pictures: illustrated portraits or 3D avatars](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/7-avatars.jpg)

![The notebook](https://raw.githubusercontent.com/JGtm/Whispers/main/docs/6-notebook.jpg)

*The app screens in the poster, the conversations and the contact pictures were rendered outside the game. The map and the notebook are in-game captures, from an earlier version.*

## What you need

- GTA VI on PC, build 1.0.2.1, in story mode
- [VISE](https://github.com/letilav0/VISE) 1.2.1
- [phone-kit](https://github.com/dazacode/phone-kit) 0.3.0, with its `plugins` and `scripts` folders copied next to the game's program. Without it, the app doesn't open.
- The Microsoft Edge WebView2 runtime, for phone-kit. It comes with Windows 11.

Works with Tequila (played with 1.1.0, native engine). Earlier versions of the mod were played on VODKA.

The versions above are the ones the mod is tested with. On Darner, take VISE 1.2.2 or newer: 1.2.1 can stay on a black loading screen there. Darner keeps its real program in a `native` folder, and that's where VISE goes: copy the `scripts` and `plugins` folders of Whispers and phone-kit into `native`, not next to the outer `darner.exe`. **Known problem on Darner:** the app opens, but after a few presses its screen goes black or stays on an old page. It can't be fixed from Whispers alone, so it's [reported to VISE](https://github.com/letilav0/VISE/issues/759).

## Install

1. Close the game.
2. Make a copy of your saves.
3. Get the zip from the [releases page](https://github.com/JGtm/Whispers/releases) and open it. Copy its `scripts` folder next to `tequila.exe` or `vodka.exe`, where VISE already has its own `scripts` folder.
4. For Jason's and Lucia's photos, open `scripts/phone_kit/apps/pistes/photos`, right-click `get-photos.ps1` and choose **Run with PowerShell**. It reads the two photos from your own copy of the game. If you skip this, the app shows the letters J and L.
5. If you have phone-kit 0.3.0, open the `phone-kit-fix` folder and copy its `scripts` folder to the same place. Replace the file when asked. It keeps the phone from getting stuck after you put it away, and gives the app its right colors on Tequila.
6. Start the game. The Host texts you within a minute or so, once things are calm.

To update, do the same, `phone-kit-fix` included. Your progress and the two photos stay.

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
- Without the included fix, phone-kit 0.3.0 can leave the phone stuck after you put it away. This has been [reported to its author](https://github.com/dazacode/phone-kit/issues/5). The app's colors also look washed out on Tequila; the correction has been [sent to the author](https://github.com/dazacode/phone-kit/pull/9).
- The latest versions were played on Tequila only. Earlier ones were played on VODKA, with a controller and a keyboard.
- The contacts cover a selection, not every collectible in the game.
- Some leads mention several items in one place. The first one you find closes the lead.

## Uninstall

Close the game, then delete `scripts/pistes_sms.luau`, the two `scripts/pistes_sms_historique_*.luau` files, `scripts/lib/pistes_sms` and `scripts/phone_kit/apps/pistes`. Your progress and your messages are in `scripts/.data`, in the files whose names start with `pistes_sms`.

## Credits

- Rumor locations: [Side Mission Markers](https://github.com/Peron4TheWin/SideMissionMarkers) by Peron4TheWin (MIT), based on GTA Base; the place catalog of [VISE](https://github.com/letilav0/VISE) (MIT) for Dex's robberies; [Open GTA 6 Map](https://github.com/fbritoferreira/gta6) by fbritoferreira and contributors ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)), through LootGoblinTracker, for gangs, shipwrecks, secret places and the ten contacts' leads. Changes: a selection, with positions converted for the game.
- Object, vehicle and weapon data: CompletionistVI by bigFloofster (MIT) and Leonida-Map-Tracker (MIT). The game's names for flamingos were found by [Save Garage](https://github.com/NotHGM/save-garage). Card numbers: gta6-weapons-data, through LootGoblinTracker.
- Mission counters: gtavimap-native by sizzlins (MIT), [gta6-hash-database](https://github.com/NotHGM/gta6-hash-database) by NotHGM (MIT) and VISE.
- Jason's and Lucia's photos belong to Rockstar Games. The mod doesn't include them: `get-photos.ps1` reads them from your game.
- Made for this mod: The Host; Bev Tackett, Tamsin Rahimi, Dana Quiroga, Emmett Frost, Harlan Mensah, Auguste Pell, Idris Haddad, Thuy Landry, Theo Monroe and Vicente Arroyo, with their 2,655 leads; Rita Calloway, Wendell Pike, Dex Malloy and Odette Quill; and Jason's and Lucia's replies. All the portraits and avatars, except The Host's logo, are AI-generated.

This is a fan-made mod, not affiliated with Rockstar Games.

## Versions

### 0.34.4

- The 3D avatars no longer all face the same way: seven of them now look to the left.

### 0.34.3

- A search area could stay on the map after you finished it or asked for a smaller one, until you restarted the game. It now goes away by itself.

### 0.34.2

- The app's colors no longer look washed out on Tequila. The correction is in the `phone-kit-fix` folder, so copy that one again too. Nothing else changes.

### 0.34.1

- The row of faces under **Contact pictures** showed broken images. It works now.

### 0.34.0

- New setting under **Appearance**: **Contact pictures**. Keep the illustrated portraits, or switch to 3D avatars that look like the ones other contacts use in the game. A row of faces below the setting shows your choice. The alerts on screen follow it too. Illustrated stays the default, and Jason and Lucia keep their photos.

### 0.33.1

- A rumor with several possible places now keeps the name of the area where you finished it. It used to say "Search area". Rumors finished before this version still do.
- The symbols next to the contacts' names are now flat and follow the app's color theme. The shapes are still the ones on the map.

### 0.33.0

- When you're done with a lead, its search area card now stays in the conversation, with the name of the area and no GPS button. It gets a check mark if you found the item.
- Every search area now has a symbol that shows what to look for: a bank, a paw, a music note, a diving mask, a T-shirt... No more "?" or "!" shared by several contacts. A contact with several things open shows several symbols.
- Odette's rooftop secrets now count when you climb up there and stop for a moment. The game sometimes said you couldn't see them, even when you were standing right on top.

### 0.32.1

- The search area stays under its message when you open a conversation. It used to disappear a moment later, along with the GPS button.
- Idris now says which waters to search in 11 leads that only gave a depth.

### 0.32.0

- **181 more leads**, in English and French: 171 trading cards and 9 luxury watches with Auguste, and 1 meditation spot with Idris. That makes 2,655 leads.
- The game recognizes 149 of these new cards by itself when you pick them up.

### 0.31.0

First public version.

## License

The code, texts and portraits are under the [MIT license](LICENSE). The data taken from other projects keeps its own: see [THIRD-PARTY.txt](THIRD-PARTY.txt).
