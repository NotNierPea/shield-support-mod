#using scripts\core_common\system_shared;
#using scripts\core_common\values_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_idle_eyes;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_idle_eyes", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_idle_eyes", "activated", 1, undefined, undefined, &validation, &activation);
    bgb::register_invulnerable_during_activation(#"zm_bgb_idle_eyes", 1);
    bgb::function_8a5d8cfb(#"zm_bgb_idle_eyes", 1);
    bgb::function_57eb02e(#"zm_bgb_idle_eyes");
}

function validation()
{
    return !self bgb::get_active();
}

// zombies lose every player for 30 seconds and stay where they are
function activation()
{
    self endon(#"disconnect");
    str_id = "zm_bgb_idle_eyes_" + self getentitynumber();
    a_players = arraycopy(level.activeplayers);

    foreach (player in a_players)
    {
        if (isdefined(player))
        {
            player val::set(str_id, "ignoreme");
        }
    }

    if (!bgb::increment_ref_count(#"zm_bgb_idle_eyes") && isdefined(level.no_target_override))
    {
        level.func_idle_eyes_no_target = level.no_target_override;
        level.no_target_override = undefined;
    }

    level thread watch_disconnect(self, a_players, str_id);
    self playsound(#"zmb_bgb_idleeyes_start");
    self playloopsound(#"zmb_bgb_idleeyes_loop", 1);
    self thread bgb::run_timer(31);
    self waittilltimeout(30.5, #"bgb_about_to_take_on_bled_out", #"end_game", #"bgb_update");
    self stoploopsound(1);
    self playsound(#"zmb_bgb_idleeyes_end");
    self notify(#"idle_eyes_done");
    deactivate(a_players, str_id);
}

function watch_disconnect(e_owner, a_players, str_id)
{
    e_owner endon(#"idle_eyes_done");
    e_owner waittill(#"disconnect");
    deactivate(a_players, str_id);
}

function deactivate(a_players, str_id)
{
    foreach (player in a_players)
    {
        if (isdefined(player))
        {
            player val::reset(str_id, "ignoreme");
        }
    }

    if (!bgb::decrement_ref_count(#"zm_bgb_idle_eyes") && isdefined(level.func_idle_eyes_no_target))
    {
        level.no_target_override = level.func_idle_eyes_no_target;
        level.func_idle_eyes_no_target = undefined;
    }
}
