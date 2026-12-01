#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_tone_death;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_tone_death", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_tone_death", "event", &event, undefined, undefined, undefined);
    bgb::register_actor_death_override(#"zm_bgb_tone_death", &actor_death_override);
}

function event()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self.n_bgb_tone_death_count = 25;
    self waittill(#"bgb_tone_death_maxed");
}

// zm_audio plays the whimsical death vox when the zombie has bgb_tone_death
function actor_death_override(e_attacker)
{
    if (self.archetype !== #"zombie" || !isplayer(e_attacker) || !isdefined(e_attacker.n_bgb_tone_death_count))
    {
        return;
    }

    self.bgb_tone_death = 1;
    e_attacker.n_bgb_tone_death_count--;

    if (e_attacker.n_bgb_tone_death_count <= 0)
    {
        e_attacker.n_bgb_tone_death_count = undefined;
        e_attacker notify(#"bgb_tone_death_maxed");
        return;
    }

    e_attacker bgb::set_timer(e_attacker.n_bgb_tone_death_count, 25);
}
