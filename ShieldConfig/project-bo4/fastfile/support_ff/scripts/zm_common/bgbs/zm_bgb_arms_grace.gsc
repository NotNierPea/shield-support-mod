#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_weapons;

#namespace zm_bgb_arms_grace;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_arms_grace", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_arms_grace", "event", &event, undefined, undefined, undefined);
    level.func_arms_grace_loadout = level.givestartloadout;
    level.givestartloadout = &give_start_loadout;
}

function event()
{
    self endon(#"disconnect", #"bgb_update");
    self waittill(#"bgb_about_to_take_on_bled_out");
    self bgb::do_one_shot_use(1);
    self.b_arms_grace = 1;
}

// zm_laststand saved the weapons in s_loadout when the player bled out
function give_start_loadout()
{
    b_arms_grace = isdefined(self.b_arms_grace) && self.b_arms_grace;
    self.b_arms_grace = undefined;

    if (b_arms_grace && isdefined(self.s_loadout))
    {
        b_ray_gun = remove_limited_weapons(self, self.s_loadout);
        self zm_weapons::player_give_loadout(self.s_loadout, 1, 0);
        self.s_loadout = undefined;

        if (b_ray_gun)
        {
            self give_ray_gun();
        }

        return;
    }

    if (isdefined(level.func_arms_grace_loadout))
    {
        self [[level.func_arms_grace_loadout]]();
        return;
    }

    if (isdefined(level.givecustomloadout))
    {
        self [[level.givecustomloadout]]();
    }
}

// limited weapons someone else got in the meantime are not given back
function private remove_limited_weapons(player, s_loadout)
{
    if (!isdefined(level.limited_weapons) || !isarray(level.chests))
    {
        return false;
    }

    b_removed = 0;

    foreach (str_weapon in getarraykeys(s_loadout.weapons))
    {
        w_weapon = s_loadout.weapons[str_weapon][#"weapon"];

        if (!isdefined(w_weapon) || !(isdefined(w_weapon.isprimary) && w_weapon.isprimary))
        {
            continue;
        }

        if (!zm_weapons::limited_weapon_below_quota(zm_weapons::get_base_weapon(w_weapon), player))
        {
            arrayremoveindex(s_loadout.weapons, str_weapon, 1);
            b_removed = 1;
        }
    }

    return b_removed;
}

// like BO3, a Ray Gun replaces a lost limited weapon where the map has one
function private give_ray_gun()
{
    w_ray_gun = getweapon(#"ray_gun");

    if (!isdefined(level.zombie_weapons) || !isdefined(level.zombie_weapons[w_ray_gun]))
    {
        return;
    }

    if (self zm_weapons::has_weapon_or_upgrade(w_ray_gun) || !zm_weapons::limited_weapon_below_quota(w_ray_gun, self))
    {
        return;
    }

    self zm_weapons::weapon_give(w_ray_gun, 1);
}
