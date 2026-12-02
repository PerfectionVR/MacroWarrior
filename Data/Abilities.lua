-- The stances, and every warrior ability with the stances it can be used in.
--
-- `stances` is a string of stance numbers: "1" Battle, "2" Defensive, "3" Berserker.
-- "13" is Battle or Berserker; "" is any stance, and such an ability gets no macro.
-- These are the values the addon falls back on: for an ability in your spellbook it
-- first reads the "Requires ... Stance" line of the game's own tooltip (Core/Game.lua),
-- so a talent or a patch that changes a requirement is picked up without an edit here.
-- That is also why abilities without a requirement are listed: one may gain one.
--
-- To add an ability: one line with its exact name, an icon and its stances.
--   short   a shorter name for the macro, when the full one doesn't fit in 16 letters
local _, ns = ...

local ICONS = "Interface\\Icons\\"

--   suffix   what a macro's name ends in
--   cut      the same, when the full word doesn't fit
ns.STANCES = {
    { name = "Battle Stance", label = "Battle", suffix = "Battle", cut = "Bat", icon = ICONS .. "Ability_Warrior_OffensiveStance" },
    { name = "Defensive Stance", label = "Defensive", suffix = "Defense", cut = "Def", icon = ICONS .. "Ability_Warrior_DefensiveStance" },
    { name = "Berserker Stance", label = "Berserker", suffix = "Berserker", cut = "Zerk", icon = ICONS .. "Ability_Racial_Avatar" },
}

local function Ability(name, icon, stances, short)
    return { name = name, icon = ICONS .. icon, stances = stances, short = short }
end

ns.ABILITIES = {
    -- Battle Stance
    Ability("Charge", "Ability_Warrior_Charge", "1"),
    Ability("Overpower", "Ability_MeleeDamage", "1"),
    Ability("Mocking Blow", "Ability_Warrior_PunishingBlow", "1", "Mocking"),
    Ability("Retaliation", "Ability_Warrior_Challange", "1"),
    Ability("Sweeping Strikes", "Ability_Rogue_SliceDice", "1", "Sweeping"),
    Ability("Spearing Strike", "INV_Spear_05", "1", "Spearing"),
    -- Battle or Defensive (Thunder Clap works in Defensive Stance in Forever)
    Ability("Thunder Clap", "Spell_Nature_ThunderClap", "12", "Thunderclap"),
    Ability("Rend", "Ability_Gouge", "12"),
    Ability("Shield Bash", "Ability_Warrior_ShieldBash", "12"),
    -- Battle or Berserker
    Ability("Hamstring", "Ability_ShockWave", "13"),
    Ability("Execute", "INV_Sword_48", "13"),
    -- Defensive Stance
    Ability("Taunt", "Spell_Nature_Reincarnation", "2"),
    Ability("Revenge", "Ability_Warrior_Revenge", "2"),
    Ability("Shield Block", "Ability_Defend", "2", "Shld Block"),
    Ability("Disarm", "Ability_Warrior_Disarm", "2"),
    Ability("Shield Wall", "Ability_Warrior_ShieldWall", "2"),
    -- Berserker Stance
    Ability("Intercept", "Ability_Rogue_Sprint", "3"),
    Ability("Whirlwind", "Ability_Whirlwind", "3"),
    Ability("Pummel", "INV_Gauntlets_04", "3"),
    Ability("Berserker Rage", "Spell_Nature_AncestralGuardian", "3", "Zerker Rage"),
    Ability("Recklessness", "Ability_CriticalStrike", "3", "Reckless"),
    -- Any stance, as far as is known: listed only when the game's tooltip names one.
    Ability("Victory Rush", "Ability_Warrior_Devastate", "", "Victory"),
    Ability("Heroic Strike", "Ability_Rogue_Ambush", ""),
    Ability("Cleave", "Ability_Warrior_Cleave", ""),
    Ability("Slam", "Ability_Warrior_DecisiveStrike", ""),
    Ability("Sunder Armor", "Ability_Warrior_Sunder", "", "Sunder"),
    Ability("Mortal Strike", "Ability_Warrior_SavageBlow", "", "Mortal"),
    Ability("Bloodthirst", "Spell_Nature_BloodLust", ""),
    Ability("Shield Slam", "INV_Shield_05", ""),
    Ability("Concussion Blow", "Ability_ThunderBolt", "", "Concussion"),
    Ability("Reckless Swings", "Ability_Warrior_Rampage", "", "Reck Swings"),
    Ability("Shockwave", "Ability_Warrior_Shockwave", ""),
    Ability("Piercing Howl", "Spell_Shadow_DeathScream", "", "Pierce Howl"),
    Ability("Death Wish", "Spell_Shadow_DeathPact", ""),
    Ability("Bloodrage", "Ability_Racial_BloodRage", ""),
    Ability("Battle Shout", "Ability_Warrior_BattleShout", ""),
    Ability("Demoralizing Shout", "Ability_Warrior_WarCry", "", "Demo Shout"),
    Ability("Intimidating Shout", "Ability_GolemThunderClap", "", "Intim Shout"),
    Ability("Challenging Shout", "Ability_BullRush", "", "Chall Shout"),
}
