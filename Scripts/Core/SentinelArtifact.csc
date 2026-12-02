// the Sentinel Artifact (BO4 Custom Maps/Sentinel Artifact (BO4)/tools/build_sentinel.py: an MP / Blackout melee weapon) while held
// its hum (zm_zodt8's artifact loop) on the player and its aura (zm_zodt8's sentinel_aura) on others' artifact's disc, as the Spectre blade's loop
// the weapon's tag_flash is on the disc; support.ff caches the aura (client_fx) and the hum (soundalias)

SentinelArtifactInit()
{
    if(SessionModeIsZombiesGame())
     return;

    // Voyage's trials' effects for its Mastercrafts by variant (build_sentinel_mc.py's list order: 7 earth, 8 water, 9 electric, 10 fire)
    level.sentinel_trial_fx = [];
    level.sentinel_trial_fx[7] = #"hash_7b0d80c48289dd0b";
    level.sentinel_trial_fx[8] = #"zm_ai/fx8_cata_water_purify_trail";
    level.sentinel_trial_fx[9] = #"zm_ai/fx8_cata_elec_aura";
    level.sentinel_trial_fx[10] = #"hash_641c2257723638c2";

    callback::on_weapon_change(&SentinelWeaponChange);
    callback::on_localplayer_spawned(&SentinelLocalSpawned);
}

// the effect on a player's artifact: its trial's for a trial Mastercraft, else the sentinel aura
SentinelAuraFx()
{
    slot = getweaponmodelslot(self getweaponoptions());
    if(isdefined(slot) && isdefined(level.sentinel_trial_fx[slot]))
     return level.sentinel_trial_fx[slot];
    return #"hash_3def678deb7f4078";
}

SentinelIsArtifact(weapon)
{
    if(!isdefined(weapon))
     return false;
    return weapon.name == #"melee_sentinel_t8" || (isdefined(weapon.rootweapon) && weapon.rootweapon.name == #"melee_sentinel_t8");
}

SentinelWeaponChange(params)
{
    if(self == level || !isplayer(self))
     return;

    if(SentinelIsArtifact(self function_d2c2b168()))
     self thread SentinelHeld(params.localclientnum);
}

// a spawn with it in hand may come without a weapon change
SentinelLocalSpawned(localclientnum)
{
    if(SentinelIsArtifact(self function_d2c2b168()))
     self thread SentinelHeld(localclientnum);
}

SentinelHeld(localclientnum)
{
    self notify(#"shield_sentinel_held");
    self endon(#"shield_sentinel_held", #"death");

    handle = self playloopsound("zmb_sentinel_artifact_ghosted_lp", 0.5);
    // the aura on the others' artifact only: in first person its glow and flare sat in front of the camera (its glow shell shows there)
    fx = undefined;
    if(self != function_5c10bd79(localclientnum))
     fx = util::playfxontag(localclientnum, self SentinelAuraFx(), self, "tag_flash");

    self thread SentinelStop(localclientnum, handle, fx);

    while(true)
    {
        self waittill(#"weapon_change");
        if(!SentinelIsArtifact(self function_d2c2b168()))
         break;
    }

    self notify(#"shield_sentinel_stop");
}

// the hum and aura off when it's put away, the player dies or a new hold starts
SentinelStop(localclientnum, handle, fx)
{
    self waittill(#"shield_sentinel_stop", #"shield_sentinel_held", #"death");

    if(isdefined(fx))
     stopfx(localclientnum, fx);
    if(isdefined(self) && isdefined(handle))
     self stoploopsound(handle);
}
