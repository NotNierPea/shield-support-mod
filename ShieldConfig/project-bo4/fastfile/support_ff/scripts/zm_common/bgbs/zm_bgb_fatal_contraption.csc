#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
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

    bgb::register(#"zm_bgb_fatal_contraption", "activated");
    register_minigun();
}

// the stock minigun powerup's HUD field, its own script is in no map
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

    zm_powerups::add_zombie_powerup("minigun", "powerup_mini_gun");
}
