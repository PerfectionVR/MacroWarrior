-- Macros worth having besides the stance ones: keys that pick between abilities by
-- stance, by combat or by a held key. They don't depend on a primary stance.
--
--   name     the macro's name: at most 16 letters, and not an ability's name
--   spells   what it casts; it is offered once one of them is in the spellbook, and
--            the first one that is gives the row its icon
--   about    what it does, for the row and the tooltip
--   text     the macro. $1, $2 and $3 become the numbers of Battle, Defensive and
--            Berserker Stance on the stance bar.
local _, ns = ...

local ICONS = "Interface\\Icons\\"

ns.EXTRAS = {
    {
        name = "Gap Closer", icon = ICONS .. "Ability_Warrior_Charge",
        spells = { "Charge", "Intercept" },
        about = "Charge out of combat, Intercept in combat. Switches to the stance each needs first.",
        text = "#showtooltip\n/startattack\n/cast [nocombat,stance:$1] Charge; [combat,stance:$3] Intercept; [nocombat] Battle Stance; Berserker Stance",
    },
    {
        name = "Interrupt", icon = ICONS .. "INV_Gauntlets_04",
        spells = { "Pummel", "Shield Bash" },
        about = "Pummel in Berserker Stance, Shield Bash with a shield on; otherwise switches to Berserker Stance. Stops a Slam you are casting.",
        text = "#showtooltip\n/stopcasting\n/cast [stance:$3] Pummel; [stance:$1/$2,equipped:Shields] Shield Bash; Berserker Stance",
    },
    {
        name = "Taunt Mouseover", icon = ICONS .. "Spell_Nature_Reincarnation",
        spells = { "Taunt" },
        about = "Taunts the enemy under your mouse, or your target when there is none. Switches to Defensive Stance first.",
        text = "#showtooltip Taunt\n/cast [nostance:$2] Defensive Stance; [@mouseover,harm,nodead][] Taunt",
    },
    {
        name = "Taunt or Mock", icon = ICONS .. "Ability_Warrior_PunishingBlow",
        spells = { "Mocking Blow", "Taunt" },
        about = "Mocking Blow in Battle Stance, Taunt in Defensive Stance; from Berserker Stance it switches to Defensive.",
        text = "#showtooltip\n/cast [stance:$1] Mocking Blow; [stance:$2] Taunt; Defensive Stance",
    },
    {
        name = "Reaction", icon = ICONS .. "Ability_MeleeDamage",
        spells = { "Overpower", "Revenge" },
        about = "The ability that lights up after a dodge or a block: Overpower in Battle Stance, Revenge in Defensive Stance.",
        text = "#showtooltip\n/cast [stance:$1] Overpower; [stance:$2] Revenge; Battle Stance",
    },
    {
        name = "Big Cooldown", icon = ICONS .. "Ability_CriticalStrike",
        spells = { "Retaliation", "Shield Wall", "Recklessness" },
        about = "The long cooldown of the stance you are in: Retaliation, Shield Wall or Recklessness.",
        text = "#showtooltip\n/cast [stance:$1] Retaliation; [stance:$2] Shield Wall; [stance:$3] Recklessness",
    },
    {
        name = "Pack Key", icon = ICONS .. "Ability_Whirlwind",
        spells = { "Whirlwind", "Thunder Clap" },
        about = "Hits everything around you: Whirlwind in Berserker Stance, Thunder Clap in the others.",
        text = "#showtooltip\n/startattack\n/cast [stance:$3] Whirlwind; Thunder Clap",
    },
    {
        name = "Rage Dump", icon = ICONS .. "Ability_Rogue_Ambush",
        spells = { "Heroic Strike", "Cleave" },
        about = "Heroic Strike; hold Shift for Cleave. Starts your attack.",
        text = "#showtooltip\n/startattack\n/cast [mod:shift] Cleave; Heroic Strike",
    },
    {
        name = "Shouts", icon = ICONS .. "Ability_Warrior_BattleShout",
        spells = { "Battle Shout", "Demoralizing Shout" },
        about = "Battle Shout; hold Shift for Demoralizing Shout.",
        text = "#showtooltip\n/cast [mod:shift] Demoralizing Shout; Battle Shout",
    },
    {
        name = "Victory Kill", icon = ICONS .. "Ability_Warrior_Devastate",
        spells = { "Victory Rush" },
        about = "Victory Rush on your target; picks the nearest enemy when you have none, so it isn't lost after a kill.",
        text = "#showtooltip Victory Rush\n/targetenemy [noharm][dead]\n/cast Victory Rush",
    },
    {
        name = "Fear Stop", icon = ICONS .. "Ability_GolemThunderClap",
        spells = { "Intimidating Shout" },
        about = "Intimidating Shout, and stops your attack so the next swing doesn't break the fear.",
        text = "#showtooltip Intimidating Shout\n/stopattack\n/cast Intimidating Shout",
    },
}
