// BO3's Summoning Key in MP and Blackout on the client (BO4 Custom Maps/Summoning Key (BO4)/tools/build_key_mp.py; Core/SummoningKey.gsc throws it)
// first person: its held glow on the view model (BO3's tagfx, as zm_room's csc), gone at the throw's release (the clip empties at the fire, the key leaves 0.4 s on)
// whoever holds it: BO3's idle hum on them

SummoningKeyInit()
{
    if(SessionModeIsZombiesGame())
     return;

    // Blackout: the client's item world reads the same list swaps (Core/SummoningKey.gsc SummoningKeyWZLoot)
    if(sessionmodeiswarzonegame())
     SummoningKeyWZLoot();

    level.shield_key_weapon = getweapon(#"special_summoningkey_t8");
    if(!isdefined(level.shield_key_weapon) || level.shield_key_weapon.name == #"none")
     return;

    callback::on_weapon_change(&SummoningKeyWeaponChange);
    callback::on_localplayer_spawned(&SummoningKeyLocalSpawned);
}

// Blackout's floor loot: build_key_mp.py's copies of the launcher lists with both weapons added
SummoningKeyWZLoot()
{
    SummoningKeyWZSwap(#"guns_launchers", #"shield_guns_launchers");
    SummoningKeyWZSwap(#"guns_launchers_dlc1", #"shield_guns_launchers_dlc1");
}

// item_world_fixup's list swaps, match and prematch; a playlist's own swap of the list kept
SummoningKeyWZSwap(stock, ours)
{
    if(!isdefined(level.var_ee110db8))
     level.var_ee110db8 = [];
    if(!isdefined(level.var_db0e7b82))
     level.var_db0e7b82 = [];
    if(!isdefined(level.var_ee110db8[stock]))
     level.var_ee110db8[stock] = ours;
    if(!isdefined(level.var_db0e7b82[stock]))
     level.var_db0e7b82[stock] = ours;
}

SummoningKeyIs(weapon)
{
    return isdefined(weapon) && isdefined(level.shield_key_weapon) && weapon.rootweapon == level.shield_key_weapon;
}

SummoningKeyWeaponChange(params)
{
    if(self == level || !isplayer(self))
     return;

    if(SummoningKeyIs(self function_d2c2b168()))
     self thread SummoningKeyHeld(params.localclientnum);
}

// a spawn with it in hand may come without a weapon change
SummoningKeyLocalSpawned(localclientnum)
{
    if(SummoningKeyIs(self function_d2c2b168()))
     self thread SummoningKeyHeld(localclientnum);
}

SummoningKeyHeld(localclientnum)
{
    self notify(#"shield_key_held");
    self endon(#"shield_key_held", #"death");

    weapon = self function_d2c2b168();
    held = spawnstruct();
    held.fx = [];
    held.hum = self playloopsound("shield_key_prj_ball_loop_idle", 0.5);
    if(self function_21c0fa55())
    {
        // (twice: its sprites add up, closer to Revelations' glow)
        held.fx[held.fx.size] = playviewmodelfx(localclientnum, #"shield_key_glow_1p", "tag_weapon");
        held.fx[held.fx.size] = playviewmodelfx(localclientnum, #"shield_key_glow_1p", "tag_weapon");
        self thread SummoningKeyWatchThrow(localclientnum, weapon, held);
    }
    self thread SummoningKeyStop(localclientnum, held);

    while(true)
    {
        self waittill(#"weapon_change");
        if(!SummoningKeyIs(self function_d2c2b168()))
         break;
    }
    self notify(#"shield_key_stop");
}

// the throw: its clip empties at the fire, the key leaves the hand 0.4 s on (the server's release)
SummoningKeyWatchThrow(localclientnum, weapon, held)
{
    self endon(#"shield_key_held", #"shield_key_stop", #"death");

    // (a key just given: its ammo may come a moment later)
    for(i = 0; i < 20 && getweaponammoclip(localclientnum, weapon) == 0; i++)
     wait 0.05;
    while(getweaponammoclip(localclientnum, weapon) > 0)
     wait 0.05;
    wait 0.4;
    SummoningKeyKillFx(localclientnum, held);
}

SummoningKeyKillFx(localclientnum, held)
{
    foreach(fx in held.fx)
     killfx(localclientnum, fx);
    held.fx = [];
}

// its glow and hum off when it's put away, thrown, the player dies or a new hold starts
SummoningKeyStop(localclientnum, held)
{
    self waittill(#"shield_key_stop", #"shield_key_held", #"death");

    SummoningKeyKillFx(localclientnum, held);
    if(isdefined(self) && isdefined(held.hum))
     self stoploopsound(held.hum);
}
