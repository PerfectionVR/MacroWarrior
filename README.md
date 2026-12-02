# MacroWarrior

Stance macros for warriors in World of Warcraft: Forever.

Pick the stance you stay in (Battle, Defensive or Berserker) and MacroWarrior makes one
macro for every ability that needs a stance. A macro casts its ability when your current
stance allows it; otherwise it switches stance, and a second press casts.

```
Overpower Defense          #showtooltip Overpower
                           /cast [stance:1] Overpower; Battle Stance

Hamstring Berserker        #showtooltip Hamstring
                           /cast [stance:1/3] Hamstring; Berserker Stance
```

The stance a macro switches to is your primary stance when the ability works there, and
the nearest stance that works when it doesn't.

## Use

- `/mw` (or the minimap button) opens the window. `/mw battle`, `/mw defensive`,
  `/mw berserker`, `/mw extras` and `/mw settings` open a page.
- **Make all** writes every macro on the page for the abilities in your spellbook, then
  asks to reload: the game only saves macros when the interface is loaded again.
- Click a row to make its macro. Click it again to pick the macro up and drop it on a bar.
- Shift-click writes a macro again. Right-click deletes it.

## Extras

The Extras page suggests macros that pick between abilities for you, whatever your
primary stance: a gap closer (Charge out of combat, Intercept in combat), an interrupt
(Pummel or Shield Bash), a mouseover Taunt, Taunt or Mocking Blow, Overpower or Revenge,
the big cooldown of your stance, an area key, a rage dump, shouts, Victory Rush with
auto-targeting, and Intimidating Shout that stops your attack. They are in
`Data/Extras.lua`.

## Names

A macro is named after its ability and the stance: `Overpower Berserker`. The game's
macro window allows 16 letters; if the game cuts a name, MacroWarrior switches to
shortened names (`Overpower Zerk`, `Shield Wall Def`, `Thunderclap Bat`) so the three
sets never overlap.

## Stance requirements

For an ability in your spellbook the addon reads the "Requires ... Stance" line of the
game's own tooltip, so talents and patches that change a requirement are picked up. When
the tooltip names no stance it falls back on the list in `Data/Abilities.lua`, which is
where to add or correct an ability.

Spell names are English: on another client language the abilities show as not learned.

## Install

Copy the `MacroWarrior` folder to `World of Warcraft\_forever_\Interface\AddOns` and
restart the game.

The window, side rail, buttons and themes are those of [RP Sheet](https://github.com/PerfectionVR/RPSheet).
