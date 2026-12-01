#using scripts\core_common\system_shared;
#using scripts\core_common\values_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_player;

#namespace zm_bgb_impatient;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_impatient", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_impatient", "event", &event, undefined, undefined, undefined);
}

function event()
{
    self endon(#"disconnect", #"bgb_update");
    self waittill(#"bgb_about_to_take_on_bled_out");
    self thread special_revive();
}

// back in the game once the round's last zombie has spawned
function special_revive()
{
    self endon(#"disconnect");
    level endon(#"end_game");
    wait 1;

    while (level.zombie_total > 0)
    {
        wait 0.05;
    }

    if (self.sessionstate !== "spectator")
    {
        return;
    }

    self zm_player::spectator_respawn_player();
    self bgb::do_one_shot_use();
    self val::set(#"zm_bgb_impatient", "ignoreme");
    wait 5;
    self val::reset(#"zm_bgb_impatient", "ignoreme");
}
