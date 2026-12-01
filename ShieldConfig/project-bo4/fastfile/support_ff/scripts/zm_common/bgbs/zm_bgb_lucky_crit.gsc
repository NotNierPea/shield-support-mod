#using scripts\core_common\aat_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_lucky_crit;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_lucky_crit", &__init__, undefined, array(#"aat", #"bgb"));
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_lucky_crit", "rounds", 1, undefined, undefined, &validation);

    if (isdefined(level.aat_in_use) && level.aat_in_use)
    {
        aat::register_reroll(#"zm_bgb_lucky_crit", 2, &active, "t7_hud_zm_aat_bgb");
    }
}

function validation()
{
    return isdefined(level.aat_in_use) && level.aat_in_use;
}

function active()
{
    return self bgb::is_enabled(#"zm_bgb_lucky_crit");
}
