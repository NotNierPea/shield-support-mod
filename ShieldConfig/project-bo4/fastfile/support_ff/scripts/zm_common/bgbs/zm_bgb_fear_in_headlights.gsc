#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_fear_in_headlights;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_fear_in_headlights", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_fear_in_headlights", "activated", 1, undefined, undefined, &validation, &activation);
    bgb::function_57eb02e(#"zm_bgb_fear_in_headlights");
}

function validation()
{
    return !bgb::is_team_active(#"zm_bgb_fear_in_headlights");
}

function activation()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    s_fear = spawnstruct();
    s_fear.b_running = 1;
    s_fear.a_ai = [];
    level thread freeze_seen_zombies(self, s_fear);
    self thread watch_end(s_fear);
    self playsound(#"zmb_bgb_fearinheadlights_start");
    self playloopsound(#"zmb_bgb_fearinheadlights_loop");
    self bgb::run_timer(120);
    self notify(#"fear_in_headlights_done");
}

function watch_end(s_fear)
{
    self waittill(#"disconnect", #"bled_out", #"bgb_update", #"fear_in_headlights_done");
    s_fear.b_running = 0;

    if (isdefined(self))
    {
        self stoploopsound();
        self playsound(#"zmb_bgb_fearinheadlights_end");
    }
}

// zombies stand still as long as a player sees them
function freeze_seen_zombies(e_owner, s_fear)
{
    while (s_fear.b_running && isdefined(e_owner))
    {
        a_players = getplayers();

        foreach (ai in getaiteamarray(level.zombie_team))
        {
            if (is_valid_target(ai) && is_seen(ai, a_players, e_owner.origin))
            {
                pause_ai(ai, "fear");

                if (!isinarray(s_fear.a_ai, ai))
                {
                    s_fear.a_ai[s_fear.a_ai.size] = ai;
                }
            }
            else
            {
                unpause_ai(ai, "fear");
            }
        }

        release_turned_zombies(s_fear);
        wait 0.05;
    }

    foreach (ai in s_fear.a_ai)
    {
        if (isdefined(ai))
        {
            unpause_ai(ai, "fear");
        }
    }
}

function private release_turned_zombies(s_fear)
{
    foreach (ai in s_fear.a_ai)
    {
        if (isdefined(ai) && ai.team !== level.zombie_team)
        {
            unpause_ai(ai, "fear");
        }
    }
}

// far from the gum's owner only a clear view counts, as in BO3
function private is_seen(ai, a_players, v_owner)
{
    b_far = distance2dsquared(ai.origin, v_owner) >= 1200 * 1200;
    n_dot = b_far ? 0.707 : 0.259;

    foreach (player in a_players)
    {
        if (isalive(player) && player.sessionstate == "playing" && !player function_80d68e4d(ai, n_dot, b_far))
        {
            return true;
        }
    }

    return false;
}

function is_valid_target(ai)
{
    if (!isdefined(ai) || !isactor(ai) || !isalive(ai) || ai.team !== level.zombie_team)
    {
        return false;
    }

    if (isdefined(ai.marked_for_death) && ai.marked_for_death || isdefined(ai.aat_turned) && ai.aat_turned)
    {
        return false;
    }

    if (isdefined(ai.zm_ai_category))
    {
        return ai.zm_ai_category === #"basic" || ai.zm_ai_category === #"enhanced" || ai.zm_ai_category === #"popcorn";
    }

    return ai.archetype === #"zombie";
}

// counted by id, killing time may hold the same zombie
function pause_ai(ai, str_id)
{
    if (!isdefined(ai.a_bgb_pause))
    {
        ai.a_bgb_pause = [];
    }

    if (isdefined(ai.a_bgb_pause[str_id]))
    {
        return;
    }

    b_first = ai.a_bgb_pause.size == 0;
    ai.a_bgb_pause[str_id] = 1;

    if (!b_first)
    {
        return;
    }

    ai.b_bgb_pause_cleanup = ai.b_ignore_cleanup;
    ai.b_bgb_pause_inert = ai.is_inert;
    ai.b_ignore_cleanup = 1;
    ai.is_inert = 1;
    ai setentitypaused(1);
    ai thread watch_paused_death();
}

function unpause_ai(ai, str_id)
{
    if (!isdefined(ai.a_bgb_pause) || !isdefined(ai.a_bgb_pause[str_id]))
    {
        return;
    }

    ai.a_bgb_pause[str_id] = undefined;

    if (ai.a_bgb_pause.size > 0)
    {
        return;
    }

    ai notify(#"bgb_unpaused");
    ai setentitypaused(0);
    ai.b_ignore_cleanup = ai.b_bgb_pause_cleanup;
    ai.is_inert = ai.b_bgb_pause_inert;
}

function watch_paused_death()
{
    self endon(#"bgb_unpaused");
    self waittill(#"death");

    if (isdefined(self))
    {
        self setentitypaused(0);

        if (!self isragdoll())
        {
            self startragdoll();
        }
    }
}
