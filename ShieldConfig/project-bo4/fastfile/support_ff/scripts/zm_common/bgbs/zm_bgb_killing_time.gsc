#using scripts\core_common\ai\systems\gib;
#using scripts\core_common\ai\zombie_utility;
#using scripts\core_common\flag_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\bgbs\zm_bgb_fear_in_headlights;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_killing_time;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_killing_time", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    // zm_round_logic holds the zombie spawns while this flag is set
    if (!level flag::exists("world_is_paused"))
    {
        level flag::init("world_is_paused");
    }

    // a match restarted while it was held
    setpauseworld(0);
    bgb::register(#"zm_bgb_killing_time", "activated", 1, undefined, undefined, &validation, &activation);
    bgb::register_actor_damage_override(#"zm_bgb_killing_time", &actor_damage_override);
    bgb::function_57eb02e(#"zm_bgb_killing_time");
}

function validation()
{
    if (bgb::is_team_active(#"zm_bgb_killing_time") || level flag::get("world_is_paused"))
    {
        return false;
    }

    return true;
}

function activation()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    s_time = spawnstruct();
    s_time.b_running = 1;
    s_time.a_marked = [];
    self.s_killing_time = s_time;
    level thread pause_world(self, s_time);
    self thread watch_end(s_time);
    self playsound(#"zmb_bgb_killingtime_start");
    self playloopsound(#"zmb_bgb_killingtime_loop", 1);
    self bgb::run_timer(20);
    self notify(#"killing_time_done");
}

function watch_end(s_time)
{
    s_result = self waittill(#"disconnect", #"bled_out", #"bgb_update", #"killing_time_done");

    if (s_result._notify == #"killing_time_done")
    {
        s_time.e_killer = self;
    }

    s_time.b_running = 0;

    if (!isdefined(self))
    {
        return;
    }

    self.s_killing_time = undefined;
    self stoploopsound(0.5);
    self playsound(#"zmb_bgb_killingtime_end");
}

// the whole world but the players stands still: zombies, bullets, grenades, effects
function pause_world(e_owner, s_time)
{
    level thread watch_end_game(s_time);
    level.bzm_worldpaused = 1;
    level flag::set("world_is_paused");
    setpauseworld(1);

    while (s_time.b_running && isdefined(e_owner))
    {
        waitframe(1);
    }

    s_time notify(#"killing_time_over");

    foreach (ai in s_time.a_marked)
    {
        if (isdefined(ai) && isalive(ai))
        {
            ai thread finish_marked_zombie(s_time.e_killer);
        }
    }

    setpauseworld(0);
    level.bzm_worldpaused = 0;
    level flag::clear("world_is_paused");
}

function watch_end_game(s_time)
{
    s_time endon(#"killing_time_over");
    level waittill(#"end_game");
    s_time.b_running = 0;
}

// every zombie the owner hit goes down when time starts again
function private finish_marked_zombie(e_killer)
{
    self endon(#"death");

    if (!isdefined(e_killer))
    {
        self zombie_utility::zombie_eye_glow();
        return;
    }

    if (self.archetype === #"zombie")
    {
        self zombie_utility::gib_random_parts();
        gibserverutils::annihilate(self);
    }

    self dodamage(self.health + 666, e_killer.origin, e_killer);
}

function actor_damage_override(inflictor, attacker, damage, flags, meansofdeath, weapon, vpoint, vdir, shitloc, psoffsettime, boneindex, surfacetype)
{
    if (!isdefined(attacker.s_killing_time) || !attacker.s_killing_time.b_running || !zm_bgb_fear_in_headlights::is_valid_target(self))
    {
        return damage;
    }

    if (!isinarray(attacker.s_killing_time.a_marked, self))
    {
        attacker.s_killing_time.a_marked[attacker.s_killing_time.a_marked.size] = self;
        self zombie_utility::zombie_eye_glow_stop();
    }

    return 0;
}
