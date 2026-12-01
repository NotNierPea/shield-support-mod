#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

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

    bgb::register(#"zm_bgb_disorderly_combat", "time");
}
