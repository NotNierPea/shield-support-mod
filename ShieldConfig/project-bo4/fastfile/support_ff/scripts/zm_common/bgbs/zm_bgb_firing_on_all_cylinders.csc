#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_firing_on_all_cylinders;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_firing_on_all_cylinders", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_firing_on_all_cylinders", "rounds");
}
