#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_coagulant;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_coagulant", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_coagulant", "time", 1200, &enable, &disable, undefined, undefined);
}

function enable()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self.n_bleedout_time_multiplier = 3;

    while (true)
    {
        self waittill(#"player_downed");
        self bgb::do_one_shot_use(1);
    }
}

function disable()
{
    self.n_bleedout_time_multiplier = undefined;
}
