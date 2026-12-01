#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_weapons;

#namespace zm_bgb_crate_power;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_crate_power", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_crate_power", "event", &event, undefined, undefined, &validation);
    level.magicbox_should_upgrade_weapon_override = &should_upgrade_weapon;
}

// zm_magicbox asks is_tactical_rifle() of the upgraded rifle, an error: the list has the base weapons only. It's in the list for that frame
function should_upgrade_weapon(e_player, w_weapon)
{
    if (!e_player bgb::is_enabled(#"zm_bgb_crate_power"))
    {
        return 0;
    }

    if (e_player zm_weapons::can_upgrade_weapon(w_weapon))
    {
        level thread list_upgraded_weapon(zm_weapons::get_upgrade_weapon(w_weapon), level.zombie_weapons[zm_weapons::function_386dacbc(w_weapon)]);
    }

    return 1;
}

function private list_upgraded_weapon(w_upgraded, s_weapon)
{
    if (isdefined(level.zombie_weapons[w_upgraded]))
    {
        return;
    }

    level.zombie_weapons[w_upgraded] = s_weapon;
    waittillframeend();
    a_weapons = [];

    foreach (w_key, s_listed in level.zombie_weapons)
    {
        if (w_key != w_upgraded)
        {
            a_weapons[w_key] = s_listed;
        }
    }

    level.zombie_weapons = a_weapons;
}

// zm_magicbox upgrades the next grabbed weapon and sends this while the gum is held
function event()
{
    self endon(#"disconnect", #"bgb_update");
    self waittill(#"zm_bgb_crate_power_used");
    self playsoundtoplayer(#"zmb_bgb_crate_power", self);
    self bgb::do_one_shot_use();
}

function validation()
{
    if (!isarray(level.chests) || !level.chests.size)
    {
        return false;
    }

    if (zm_custom::function_901b751c(#"zmmysteryboxstate") === 0 || zm_custom::function_901b751c(#"zmpapenabled") === 0)
    {
        return false;
    }

    return true;
}
