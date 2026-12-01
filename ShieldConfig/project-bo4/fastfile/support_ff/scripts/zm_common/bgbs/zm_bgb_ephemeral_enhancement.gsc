#using scripts\core_common\laststand_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\trials\zm_trial_disable_upgraded_weapons;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_loadout;
#using scripts\zm_common\zm_weapons;

#namespace zm_bgb_ephemeral_enhancement;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_ephemeral_enhancement", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_ephemeral_enhancement", "activated", 1, undefined, undefined, &validation, &activation);
    bgb::function_57eb02e(#"zm_bgb_ephemeral_enhancement");
}

function validation()
{
    if (self bgb::get_active() || zm_trial_disable_upgraded_weapons::is_active())
    {
        return false;
    }

    if (zm_custom::function_901b751c(#"zmpapenabled") === 0)
    {
        return false;
    }

    return self can_enhance(self getcurrentweapon());
}

function private can_enhance(w_weapon)
{
    if (!isdefined(w_weapon) || self laststand::player_is_in_laststand() || self zm_loadout::has_powerup_weapon())
    {
        return false;
    }

    return zm_weapons::can_upgrade_weapon(w_weapon);
}

function activation()
{
    self endon(#"disconnect", #"bled_out");
    n_tries = 0;

    while ((self isswitchingweapons() || self isusingoffhand()) && n_tries < 20)
    {
        n_tries++;
        wait 0.1;
    }

    w_original = zm_weapons::get_nonalternate_weapon(self getcurrentweapon());

    if (!self can_enhance(w_original))
    {
        return;
    }

    a_saved = self zm_weapons::get_player_weapondata(w_original);
    self zm_weapons::weapon_take(w_original);
    w_upgraded = self zm_weapons::give_build_kit_weapon(zm_weapons::get_upgrade_weapon(w_original));
    self zm_weapons::function_7c5dd4bd(w_upgraded);
    self switchtoweaponimmediate(w_upgraded);
    self thread watch_lost(w_upgraded);
    self thread watch_bled_out(a_saved, w_upgraded);
    self bgb::run_timer(60);

    while (self laststand::player_is_in_laststand())
    {
        waitframe(1);
    }

    self notify(#"ephemeral_enhancement_done");
    self restore_weapon(a_saved, w_upgraded);
}

// another weapon took its place: the gum ends with nothing to give back
function watch_lost(w_upgraded)
{
    self endon(#"disconnect", #"bled_out", #"ephemeral_enhancement_done");

    while (true)
    {
        self waittill(#"weapon_change_complete");

        if (!self laststand::player_is_in_laststand() && !self hasweapon(w_upgraded, 1))
        {
            self bgb::clear_timer();
            return;
        }
    }
}

// the loadout saved at the bleed out must hold the original weapon
function watch_bled_out(a_saved, w_upgraded)
{
    self endon(#"disconnect", #"ephemeral_enhancement_done");
    self waittill(#"bled_out");
    self restore_weapon(a_saved, w_upgraded);
}

function private restore_weapon(a_saved, w_upgraded)
{
    if (!self hasweapon(w_upgraded, 1))
    {
        return;
    }

    b_held = zm_weapons::get_nonalternate_weapon(self getcurrentweapon()) === w_upgraded;
    n_total = self getweaponammoclip(w_upgraded) + self getweaponammostock(w_upgraded);
    self zm_weapons::weapon_take(w_upgraded);
    w_original = self zm_weapons::weapondata_give(a_saved);

    if (n_total > a_saved[#"clip"] + a_saved[#"stock"])
    {
        self zm_weapons::function_7c5dd4bd(w_original);

        if (n_total < self getweaponammoclip(w_original) + self getweaponammostock(w_original))
        {
            n_clip = n_total;

            if (n_clip > w_original.clipsize)
            {
                n_clip = w_original.clipsize;
            }

            self setweaponammoclip(w_original, n_clip);
            self setweaponammostock(w_original, n_total - n_clip);
        }
    }

    if (b_held)
    {
        self switchtoweaponimmediate(w_original);
    }
}
