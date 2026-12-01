#using scripts\core_common\ai\zombie_utility;
#using scripts\core_common\ai_shared;
#using scripts\core_common\system_shared;
#using scripts\core_common\util_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_mind_blown;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_mind_blown", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    level._effect[#"bgb_mind_ray"] = #"zombie/fx_bgb_head_pop_ray";
    level._effect[#"bgb_mind_heat"] = #"dlc4/genesis/fx_bgb_mindblown_heatup";
    level._effect[#"bgb_mind_pop"] = #"zombie/fx_bgb_head_pop";
    bgb::register(#"zm_bgb_mind_blown", "activated", 1, undefined, undefined, &validation, &activation);
}

function validation()
{
    if (isdefined(level.b_mind_blown) && level.b_mind_blown)
    {
        return false;
    }

    a_targets = self get_targets();
    return a_targets.size > 0;
}

function activation()
{
    level thread block_others();

    a_targets = self get_targets();

    foreach (ai in a_targets)
    {
        ai.marked_for_death = 1;
        ai.no_powerups = 1;
        ai.deathpoints_already_given = 1;
        ai thread blow_mind(self);
    }
}

function block_others()
{
    level.b_mind_blown = 1;
    wait 5;
    level.b_mind_blown = 0;
}

// BO3 only took the ones in view, the single use takes all within 1200
function private get_targets()
{
    a_ai = getaiteamarray(level.zombie_team);
    a_targets = [];

    foreach (ai in a_ai)
    {
        if (is_valid_target(ai) && distancesquared(ai.origin, self.origin) < 1200 * 1200)
        {
            a_targets[a_targets.size] = ai;
        }
    }

    return a_targets;
}

function private is_valid_target(ai)
{
    if (!isdefined(ai) || !isactor(ai) || !isalive(ai) || zm_utility::is_magic_bullet_shield_enabled(ai))
    {
        return false;
    }

    if (isdefined(ai.marked_for_death) && ai.marked_for_death || ai.archetype !== #"zombie")
    {
        return false;
    }

    return !isdefined(ai.zm_ai_category) || ai.zm_ai_category === #"basic" || ai.zm_ai_category === #"enhanced";
}

// the ray and the heat loop until the head pops, on a model that goes with them
function play_ray()
{
    e_fx = util::spawn_model("tag_origin", self gettagorigin("j_neck"), self gettagangles("j_neck"));

    if (!isdefined(e_fx))
    {
        return;
    }

    e_fx linkto(self, "j_neck");
    playfxontag(level._effect[#"bgb_mind_ray"], e_fx, "tag_origin");
    playfxontag(level._effect[#"bgb_mind_heat"], e_fx, "tag_origin");
    self waittill(#"mind_popped", #"death");

    if (isdefined(e_fx))
    {
        e_fx delete();
    }
}

function blow_mind(e_player)
{
    self endon(#"death");
    self playsound(#"zmb_bgb_mindblown_start");
    self thread play_ray();
    n_delay = randomfloatrange(0.65, 2.5);
    self ai::stun(n_delay);
    wait n_delay;
    self notify(#"mind_popped");
    playfxontag(level._effect[#"bgb_mind_pop"], self, "j_neck");
    self playsound(#"zmb_bgb_mindblown_pop");
    self zombie_utility::zombie_head_gib(e_player);

    if (isdefined(e_player))
    {
        self dodamage(self.health + 666, self.origin, e_player);
        return;
    }

    self dodamage(self.health + 666, self.origin);
}
