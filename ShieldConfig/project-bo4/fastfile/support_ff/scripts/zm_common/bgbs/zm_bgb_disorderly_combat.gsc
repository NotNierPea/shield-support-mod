#using scripts\core_common\aat_shared;
#using scripts\core_common\array_shared;
#using scripts\core_common\flag_shared;
#using scripts\core_common\laststand_shared;
#using scripts\core_common\perks;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_equipment;
#using scripts\zm_common\zm_laststand;
#using scripts\zm_common\zm_loadout;
#using scripts\zm_common\zm_pack_a_punch_util;
#using scripts\zm_common\zm_utility;
#using scripts\zm_common\zm_weapons;

#namespace zm_bgb_disorderly_combat;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_disorderly_combat", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_disorderly_combat", "time", 300, &enable, &disable, &validation, undefined);
}

function validation()
{
    if (self zm_loadout::has_powerup_weapon())
    {
        return false;
    }

    return get_weapon_pool().size > 0;
}

function enable()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self notify(#"disorderly_combat_start");
    self perks::perk_setperk("specialty_ammodrainsfromstockfirst");
    self.get_player_weapon_limit = &get_weapon_limit;
    self thread watch_bled_out();
    self wait_till_can_swap();

    if (!isdefined(self.w_disorderly_original))
    {
        self.w_disorderly_original = zm_weapons::get_nonalternate_weapon(self getcurrentweapon());
    }

    self thread block_weapon_cycling();
    b_upgraded = zm_weapons::is_weapon_upgraded(self.w_disorderly_original);
    n_repacks = self zm_pap_util::function_83c29ddb(self.w_disorderly_original);
    a_w_pool = array::randomize(get_weapon_pool());
    n_index = 0;

    while (true)
    {
        if (self flag::exists("bgb_weapon_cycling"))
        {
            self bgb::function_303bde69();
        }

        self wait_till_can_swap();
        self take_random_weapon();
        n_index = self give_random_weapon(a_w_pool, n_index, b_upgraded, n_repacks);
        self thread warn_before_swap();
        wait 10;
    }
}

function disable()
{
    self endon(#"disconnect", #"disorderly_combat_start");
    self notify(#"disorderly_combat_end");
    self perks::perk_unsetperk("specialty_ammodrainsfromstockfirst");
    self wait_till_can_swap();
    self take_random_weapon();
    self.get_player_weapon_limit = undefined;
    w_original = self.w_disorderly_original;
    self.w_disorderly_original = undefined;
    self enableweaponcycling();

    if (isalive(self) && isdefined(w_original))
    {
        self zm_weapons::switch_back_primary_weapon(w_original);
    }
}

// every gun of the map but its start weapon, wonder weapons left out
function private get_weapon_pool()
{
    a_w_pool = [];

    if (!isdefined(level.zombie_weapons))
    {
        return a_w_pool;
    }

    foreach (w_gun in zm_weapons::get_guns())
    {
        if (!isdefined(w_gun) || w_gun == level.weaponnone || w_gun === level.start_weapon)
        {
            continue;
        }

        if (isdefined(w_gun.isprimary) && w_gun.isprimary && !w_gun.ismeleeweapon && !w_gun.isriotshield)
        {
            a_w_pool[a_w_pool.size] = w_gun;
        }
    }

    return a_w_pool;
}

function private give_random_weapon(a_w_pool, n_index, b_upgraded, n_repacks)
{
    for (i = 0; i < a_w_pool.size; i++)
    {
        w_gun = a_w_pool[n_index];
        n_index++;

        if (n_index >= a_w_pool.size)
        {
            n_index = 0;
        }

        if (self zm_weapons::has_weapon_or_upgrade(w_gun))
        {
            continue;
        }

        if (b_upgraded && zm_weapons::can_upgrade_weapon(w_gun))
        {
            w_gun = zm_weapons::get_upgrade_weapon(w_gun);
        }

        self give_weapon(w_gun, n_repacks);
        break;
    }

    return n_index;
}

function private give_weapon(w_gun, n_repacks)
{
    self playsoundtoplayer(#"zmb_bgb_disorderly_weap_switch", self);
    w_gun = self zm_weapons::give_build_kit_weapon(w_gun);
    self.w_disorderly = w_gun;
    self shoulddoinitialweaponraise(w_gun, 0);
    self switchtoweaponimmediate(w_gun);

    // a double packed weapon hands its ammo mod on as a random one
    if (n_repacks > 0 && isdefined(level.aat) && level.aat.size > 1 && zm_weapons::weapon_supports_aat(w_gun))
    {
        self thread aat::acquire(w_gun);
        self zm_pap_util::repack_weapon(w_gun, n_repacks);
    }

    self bgb::do_one_shot_use(1);
}

function private take_random_weapon()
{
    if (isdefined(self.w_disorderly) && self hasweapon(self.w_disorderly))
    {
        self takeweapon(self.w_disorderly);
    }

    self.w_disorderly = undefined;
}

// the random weapon must not be in the loadout saved at the bleed out
function watch_bled_out()
{
    self endon(#"disconnect", #"disorderly_combat_end");
    self waittill(#"bled_out");
    self take_random_weapon();
}

function block_weapon_cycling()
{
    self endon(#"disconnect", #"disorderly_combat_end");

    while (true)
    {
        waittillframeend();
        self disableweaponcycling();
        waitframe(1);
    }
}

function warn_before_swap()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    wait 5;
    self playsoundtoplayer(#"zmb_bgb_disorderly_5seconds", self);
}

// one more slot for the random weapon
function get_weapon_limit(e_player)
{
    if (isdefined(level.get_player_weapon_limit))
    {
        return [[level.get_player_weapon_limit]](e_player) + 1;
    }

    n_limit = 2;

    if (e_player hasperk(#"specialty_additionalprimaryweapon") && isdefined(level.additionalprimaryweapon_limit))
    {
        n_limit = level.additionalprimaryweapon_limit;
    }

    return n_limit + 1;
}

function private wait_till_can_swap()
{
    while (isalive(self) && !self can_swap())
    {
        waitframe(1);
    }
}

function private can_swap()
{
    if (self laststand::player_is_in_laststand() || self zm_laststand::is_reviving_any() || self zm_utility::is_drinking())
    {
        return false;
    }

    if (self isusingoffhand() || self isthrowinggrenade() || self ismeleeing() || self isswitchingweapons())
    {
        return false;
    }

    if (self zm_loadout::has_powerup_weapon() || !self zm_laststand::laststand_has_players_weapons_returned())
    {
        return false;
    }

    w_current = self getcurrentweapon();

    if (w_current == level.weaponnone || w_current.isheroweapon || w_current.isgadget || w_current.isperkbottle || w_current.isflourishweapon)
    {
        return false;
    }

    if (zm_loadout::is_placeable_mine(w_current) || zm_equipment::is_equipment(w_current) || self zm_utility::is_player_revive_tool(w_current))
    {
        return false;
    }

    return true;
}
