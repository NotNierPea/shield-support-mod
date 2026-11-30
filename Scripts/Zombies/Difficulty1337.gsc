/*
    The zombies difficulty 1337 (zmDifficulty 4, ZMDifficulty1337.lua): its values are the scriptbundle zm_1337_difficulty
    of support.ff, a copy of zm_base_difficulty's realistic ones with 1 health. zm.gsc reads level.var_cd45ee9f's bundle in
    place of zm_base_difficulty when it's set (as Rush's), and a difficulty past realistic from its normal column. Its
    stats by difficulty (zm_stats.gsc) are kept by shield-client (custom_map_stats.cpp), the game has four.
*/
ZM1337Is()
{
    return isdefined(level.zm_1337);
}

// before zm.gsc's init
ZM1337PreInit()
{
    if(getgametypesetting(#"zmdifficulty") !== 4)
     return;

    level.zm_1337 = getscriptbundle("zm_1337_difficulty");
    if(!isdefined(level.zm_1337))
    {
        ShieldLog("^11337 difficulty: no bundle (support.ff)");
        return;
    }

    level.var_cd45ee9f = "zm_1337_difficulty";
    ShieldLog("^21337 difficulty");
}

ZM1337Init()
{
    if(!ZM1337Is())
     return;

    callback::on_spawned(&ZM1337OnSpawned);
    level thread ZM1337RoundTime();
}

// shorter round transitions: the seconds between rounds (zm.gsc's 15), once its zombie vars are there
ZM1337RoundTime()
{
    level endon(#"end_game");

    if(!isdefined(level.zm_1337.zombetweenroundtime))
     return;

    level waittill(#"start_of_round");
    level.zombie_vars[#"zombie_between_round_time"] = level.zm_1337.zombetweenroundtime;
}

// after zm_customgame.gsc's init, which has the slowest run cycle of the custom game settings
ZM1337PostInit()
{
    if(ZM1337Is() && isdefined(level.zm_1337.zomsupersprint) && level.zm_1337.zomsupersprint)
     level.var_43fb4347 = "super_sprint";
}

// zm_customgame.gsc sets the base health once all players spawned: what the spawn gave above it goes
ZM1337OnSpawned()
{
    self endon(#"disconnect", #"death");

    level flag::wait_till("all_players_spawned");
    waitframe(1);
    waitframe(1);

    if(isdefined(self.var_66cb03ad) && self.health > self.var_66cb03ad)
     self.health = self.var_66cb03ad;
}

// weak armor: it takes more damage, what it lets through isn't more
detour zm_armor<scripts\zm_common\zm_armor.gsc>::damage(n_damage, mod_type, e_attacker)
{
    if(!ZM1337Is() || !isdefined(n_damage) || n_damage <= 0 || !isdefined(self.armor) || self.armor <= 0)
     return self [[ @zm_armor<scripts\zm_common\zm_armor.gsc>::damage ]](n_damage, mod_type, e_attacker);

    mult = isdefined(level.zm_1337.plyarmordamagemult) ? level.zm_1337.plyarmordamagemult : 1;
    n_left = self [[ @zm_armor<scripts\zm_common\zm_armor.gsc>::damage ]](int(n_damage * mult), mod_type, e_attacker);

    if(!isdefined(n_left) || n_left <= 0)
     return 0;

    return int(max(1, n_left / mult));
}

// Winter's Wail's blast on a hit: realistic's rule (the other needs health left, there's none)
detour zm_perk_widows_wine<scripts\zm\perk\zm_perk_widows_wine.gsc>::widows_wine_damage_callback(einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime)
{
    if(!ZM1337Is())
     return self [[ @zm_perk_widows_wine<scripts\zm\perk\zm_perk_widows_wine.gsc>::widows_wine_damage_callback ]](einflictor, eattacker, idamage, idflags, smeansofdeath, sweapon, vpoint, vdir, shitloc, psoffsettime);

    if(!self hasperk(#"specialty_widowswine") || !self [[ @zm_perk_widows_wine<scripts\zm\perk\zm_perk_widows_wine.gsc>::has_charge ]]())
     return;
    if(self [[ @bgb<scripts\zm_common\zm_bgb.gsc>::is_enabled ]](#"zm_bgb_burned_out"))
     return;

    if(smeansofdeath == "MOD_MELEE" && isai(eattacker) || smeansofdeath == "MOD_EXPLOSIVE" && isvehicle(eattacker))
     self thread [[ @zm_perk_widows_wine<scripts\zm\perk\zm_perk_widows_wine.gsc>::widows_wine_contact_explosion ]]();
}
