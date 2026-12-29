# Immersive Hair Growth

Hair that grows in the story mode of **Leonida**. Lucia's and Jason's hair gets longer with the game's clock, one length at a time, and
barbers cut it short again.

> **This is vibecoded.** All of the code was written by Claude (Anthropic's AI). MasterRoshiHehe decided what it should do
> and tried it in the game. No human has reviewed it line by line.

> **Not affiliated with the rightful copyright owners.** Unofficial, free fan project. The names and content of Leonida belong
> to their owners, who reserve all rights to them. No game files are included. Offline story mode only.

## What it does

- Each of them has a hair length from 1 to 9, the game's own numbers. It goes up by one every **14 game days**, sleeping included.
- At each new length the hair becomes a random loose style of that length, in the type it grows in: straight, wavy or curly.
- A paid shorter cut at a barber or salon really cuts the length. At the mirror at home only the style changes.
- Buns, ponytails and braids stay in while the hair grows. The next length replaces them.
- A style never brings its own colour. The one she wears stays.
- Pubic hair grows too, one stage every 3 game days. You can turn it off.
- It is kept in the story save, so an older save has the hair of that save.
- It waits during missions, in shops, in scenes and in cars.

## You need

| What | Version |
|---|---|
| Leonida, Xbox Series version, running on PC through a runtime | **1.0.2.1** |
| [VISE](https://github.com/letilav0/VISE) | played on **1.2.1** |
| Optional, for its page in the menu: [Open RaceMenu Port](https://github.com/MasterRoshiHehe/Open-RaceMenu-Port) | **0.22.5** |
| Optional, for pubic hair and to choose your own styles: [Immersive Bodies](https://github.com/MasterRoshiHehe/Immersive-Bodies) | **1.5.3-r78** |

Without the two optional mods, head hair grows with the standard times and styles.

## Install

1. Close the game and back up your save.
2. Download the zip from this page's **Releases** and copy its `scripts` folder into your VISE folder (the folder with `vise_core.dll` in it).

To remove it, delete `scripts\hair_growth.luau`. The hair worn at that moment stays.

## Settings

With RaceMenu they are on the **Hair** tab:

- Growing on or off, days per length, natural type, and the length now.
- **Styles**: pick a type, then a length, and choose which styles she may grow into. "Add more" opens the whole hair list with preview.
- Pubic hair: days per stage, trim, shave.
- **Test a growth cycle** shows every step in a few seconds and then puts the old hair back.

Without RaceMenu, edit `scripts\.data\hair_growth.json` with the game closed. The file is made at the first run: `on`, `days`, `pubic_on`,
`pubic_days`, and `natural_lucia` / `natural_jason` with `"S"`, `"W"` or `"C"`.

## Good to know

- **State:** the growth cycle test works in game, and the timers count and are saved. A head hair length gained by just playing on for 14 days is
  not confirmed yet.
- Hair the mod doesn't know, for example from other mods, counts as length 4 until you put it into one of the lists.
- It writes what it does to `vise.log`, on lines with `hair_growth:`.

## Tests

`luau tests/run.luau` runs the script against a stand-in for the game. It needs [luau](https://github.com/luau-lang/luau/releases).

## Settings for mods by others

The version is the one it is played with. Others may work too. Close the game before you change an `.ini`.

| Mod | What happens | Settings |
|---|---|---|
| [Leonida Outfitters](https://github.com/SirReborn/leonida-outfitters) (2.3.3, version Immersive) | It sells more hairstyles. A style this mod does not know counts as length 4. | With Open RaceMenu Port, put those styles into the right list on the **Hair** page |

## Works together with

- **[Immersive Bodies](https://github.com/MasterRoshiHehe/Immersive-Bodies)**: Pubic hair grows on the body of Immersive Bodies. Head hair grows without it. Optional.
- **[Open RaceMenu Port](https://github.com/MasterRoshiHehe/Open-RaceMenu-Port)**: A Hair page in the menu with the timers and your own lists of styles. Optional.

## My other Leonida mods

- [Immersive Bodies](https://github.com/MasterRoshiHehe/Immersive-Bodies): CBBE bodies with physics, soft breasts, muscles that grow and body presets
- [Immersive Clothing](https://github.com/MasterRoshiHehe/Immersive-Clothing): keeps clothes out of her body and out of each other
- [Open RaceMenu Port](https://github.com/MasterRoshiHehe/Open-RaceMenu-Port): a character editor and outfit menu
- [More Outfit Slots](https://github.com/MasterRoshiHehe/More-Outfit-Slots): more places to save outfits, on the phone
- [Immersive Keep Outfit](https://github.com/MasterRoshiHehe/Immersive-Keep-Outfit): she keeps her outfit after loading and after missions
- [Immersive Gym Training](https://github.com/MasterRoshiHehe/Immersive-Gym-Training): each exercise trains its own muscles
- [Immersive Needs](https://github.com/MasterRoshiHehe/Immersive-Needs): hunger and thirst
- [Immersive Showers](https://github.com/MasterRoshiHehe/Immersive-Showers): a free camera in the shower, her own spoken lines, and a towel afterwards
- [Immersive Undress](https://github.com/MasterRoshiHehe/Immersive-Undress): clothes off and on in layers from the wheel, with animations
- [Immersive Shop Hours](https://github.com/MasterRoshiHehe/Immersive-Shop-Hours): shops close at night
- [Immersive Mod Wheel](https://github.com/MasterRoshiHehe/Immersive-Mod-Wheel): a MODS tab in the game's own wheel
- [Immersive Skate](https://github.com/MasterRoshiHehe/Immersive-Skate): Skate 3 skateboarding, with the board as a weapon too
- [Immersive OStim](https://github.com/MasterRoshiHehe/Immersive-OStimLeonida): OStimGTA with the game's own look and controls (adults only)

## Credits

- **letilav0**: [VISE](https://github.com/letilav0/VISE).
- **fxceless**: VICBBE and the RaceMenu port that Immersive Bodies and Open RaceMenu Port are based on.
- **MasterRoshiHehe**: idea, design and playtesting. **Claude**: code and text.

## Licence

MIT, see [LICENSE](LICENSE). It covers this script, not the game.
