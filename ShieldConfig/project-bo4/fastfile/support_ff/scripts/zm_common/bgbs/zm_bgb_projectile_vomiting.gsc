#using scripts\core_common\ai\systems\gib;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_projectile_vomiting;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_projectile_vomiting", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    level._effect[#"bgb_puke_reaction"] = #"zombie/fx_liquid_vomit_stream_zmb";
    level._effect[#"bgb_puke_reaction_no_head"] = #"zombie/fx_liquid_vomit_stream_neck_zmb";
    level.n_bgb_pukes = 0;
    bgb::register(#"zm_bgb_projectile_vomiting", "rounds", 5, &enable, &disable, undefined);
    bgb::register_actor_death_override(#"zm_bgb_projectile_vomiting", &actor_death_override);
}

function enable()
{

}

function disable()
{

}

function actor_death_override(e_attacker)
{
    if (self.archetype !== #"zombie" || !isdefined(self.damagemod) || level.n_bgb_pukes >= 10)
    {
        return;
    }

    switch (self.damagemod)
    {
        case #"mod_grenade":
        case #"mod_grenade_splash":
        case #"mod_projectile":
        case #"mod_projectile_splash":
        case #"mod_explosive":
            self puke();
            break;
        default:
            break;
    }
}

function puke()
{
    str_fx = gibserverutils::isgibbed(self, 8) ? #"bgb_puke_reaction_no_head" : #"bgb_puke_reaction";
    playfxontag(level._effect[str_fx], self, "j_neck");
    self playsound(#"zmb_bgb_vomit_vox");
    level thread count_puke();
}

// at most 10 pukes a second, like BO3
function count_puke()
{
    level.n_bgb_pukes++;
    wait 1;
    level.n_bgb_pukes--;
}
