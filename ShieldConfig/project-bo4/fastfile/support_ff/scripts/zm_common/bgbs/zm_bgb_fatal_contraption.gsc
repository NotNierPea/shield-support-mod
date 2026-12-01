#using scripts\core_common\callbacks_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_powerups;

#namespace zm_bgb_fatal_contraption;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_fatal_contraption", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_fatal_contraption", "activated", 1, undefined, undefined, &validation, &activation);
    callback::on_connect(&init_player_zombie_vars);
    register_minigun();
}

// the stock minigun powerup script is in no map, its weapon and model are in zm_common. The .csc registers the same HUD field
function private register_minigun()
{
    if (isdefined(level.zombie_powerups) && isdefined(level.zombie_powerups[#"minigun"]))
    {
        return;
    }

    if (isdefined(level.zombie_include_powerups))
    {
        zm_powerups::include_zombie_powerup("minigun");
    }

    zm_powerups::register_powerup("minigun", &grab_minigun);
    zm_powerups::register_powerup_weapon("minigun", &minigun_countdown);
    zm_powerups::powerup_set_prevent_pick_up_if_drinking("minigun", 1);
    zm_powerups::set_weapon_ignore_max_ammo("minigun");
    zm_powerups::add_zombie_powerup("minigun", "zombie_pickup_minigun", undefined, &zm_powerups::func_should_never_drop, 1, 0, 0, undefined, "powerup_mini_gun", "zombie_powerup_minigun_time", "zombie_powerup_minigun_on");
    zm_powerups::powerup_set_statless_powerup("minigun");
    level.zombie_powerup_weapon[#"minigun"] = getweapon(#"minigun");
    zm::register_actor_damage_callback(&minigun_damage_adjust);
}

function init_player_zombie_vars()
{
    self.zombie_vars[#"zombie_powerup_minigun_on"] = 0;
    self.zombie_vars[#"zombie_powerup_minigun_time"] = 0;
}

function validation()
{
    if (!zm_custom::function_901b751c(#"zmpowerupsactive") || !isdefined(get_powerup_name()))
    {
        return false;
    }

    return self bgb::function_9d8118f5();
}

function activation()
{
    self thread bgb::function_c6cd71d5(get_powerup_name(), undefined, 96);
}

// the special weapon refill stands in on a map without the minigun
function private get_powerup_name()
{
    if (!isdefined(level.zombie_powerups))
    {
        return undefined;
    }

    if (isdefined(level.zombie_powerups[#"minigun"]))
    {
        return "minigun";
    }

    if (isdefined(level.zombie_powerups[#"hero_weapon_power"]))
    {
        return "hero_weapon_power";
    }

    return undefined;
}

function grab_minigun(player)
{
    level thread minigun_weapon_powerup(player);
    player thread zm_powerups::powerup_vo("minigun");
}

function minigun_weapon_powerup(player)
{
    player endon(#"disconnect", #"death", #"player_downed");
    n_time = 30;

    if (player.zombie_vars[#"zombie_powerup_minigun_on"])
    {
        player.zombie_vars[#"zombie_powerup_minigun_time"] = n_time;
        return;
    }

    level._zombie_minigun_powerup_last_stand_func = &minigun_powerup_last_stand;
    b_stance_disabled = 0;

    if (player getstance() === "prone")
    {
        player allowcrouch(0);
        player allowprone(0);
        b_stance_disabled = 1;

        while (player getstance() != "stand")
        {
            waitframe(1);
        }
    }

    zm_powerups::weapon_powerup(player, n_time, "minigun", 1);
    player thread show_timer();

    if (b_stance_disabled)
    {
        player allowcrouch(1);
        player allowprone(1);
    }
}

// the Enhancement mod's powerup timers (its PowerUpsTimer.Lua, 6 is the minigun's)
function private show_timer()
{
    self notify(#"minigun_timer");
    self endon(#"disconnect", #"minigun_timer");

    if (!getdvarint(#"shield_enh_powerupstimer", 0))
    {
        return;
    }

    wait 0.1;

    while (self.zombie_vars[#"zombie_powerup_minigun_on"] && self.zombie_vars[#"zombie_powerup_minigun_time"] > 0)
    {
        self luinotifyevent(#"shield_enh_powerup_timer", 2, 6, int(ceil(self.zombie_vars[#"zombie_powerup_minigun_time"])));
        wait 1;
    }
}

function minigun_powerup_last_stand()
{
    self zm_powerups::weapon_watch_gunner_downed("minigun");
}

function minigun_countdown(player, str_weapon_time)
{
    while (player.zombie_vars[str_weapon_time] > 0)
    {
        waitframe(1);
        player.zombie_vars[str_weapon_time] -= 0.05;
    }
}

// each hit takes a third to three quarters of a zombie's health
function minigun_damage_adjust(inflictor, attacker, damage, flags, meansofdeath, weapon, vpoint, vdir, shitloc, psoffsettime, boneindex, surfacetype)
{
    if (!isdefined(weapon) || weapon.name !== #"minigun")
    {
        return -1;
    }

    if (self.archetype === #"zombie" || self.archetype === #"zombie_dog")
    {
        damage += self.health * randomfloatrange(0.34, 0.75);
    }

    return damage;
}
