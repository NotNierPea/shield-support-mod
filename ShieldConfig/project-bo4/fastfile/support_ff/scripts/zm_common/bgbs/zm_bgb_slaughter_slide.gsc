#using scripts\core_common\system_shared;
#using scripts\core_common\util_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_player;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_slaughter_slide;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_slaughter_slide", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    level.w_slaughter_slide = getweapon(#"frag_grenade_slaughter_slide");
    bgb::register(#"zm_bgb_slaughter_slide", "event", &event, undefined, undefined, undefined);
    bgb::register_actor_damage_override(#"zm_bgb_slaughter_slide", &actor_damage_override);
    bgb::register_vehicle_damage_override(#"zm_bgb_slaughter_slide", &vehicle_damage_override);
    zm_player::register_player_damage_callback(&player_damage_override);
}

function event()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self.n_slaughter_slides = 6;

    while (self.n_slaughter_slides > 0)
    {
        if (self is_sliding(2))
        {
            self slide_explosions();

            while (self issliding())
            {
                wait 0.2;
            }
        }

        wait 0.05;
    }
}

function is_sliding(n_count)
{
    b_sliding = 0;

    for (i = 0; i < n_count; i++)
    {
        b_sliding = self issliding();
        wait 0.05;
    }

    return b_sliding;
}

// one grenade thrown ahead, one dropped behind
function slide_explosions()
{
    v_start = self.origin + (0, 0, 48);
    v_facing = anglestoforward(self.angles);
    self magicgrenadetype(level.w_slaughter_slide, v_start, v_facing * 1000, 0.5);
    util::wait_network_frame();
    self magicgrenadetype(level.w_slaughter_slide, v_start, v_facing * -100, 0.05);
    self bgb::do_one_shot_use();
    self.n_slaughter_slides--;
    self bgb::set_timer(self.n_slaughter_slides, 6);
}

function actor_damage_override(inflictor, attacker, damage, flags, meansofdeath, weapon, vpoint, vdir, shitloc, psoffsettime, boneindex, surfacetype)
{
    return weapon === level.w_slaughter_slide && is_valid_target(self) ? self.health + 666 : damage;
}

function vehicle_damage_override(inflictor, attacker, damage, flags, meansofdeath, weapon, vpoint, vdir, shitloc, vdamageorigin, psoffsettime, damagefromunderneath, modelindex, partname, vsurfacenormal)
{
    return weapon === level.w_slaughter_slide && is_valid_target(self) ? self.health + 666 : damage;
}

// the player's own grenades do not hurt players
function player_damage_override(inflictor, attacker, damage, flags, meansofdeath, weapon, vpoint, vdir, shitloc, psoffsettime)
{
    return weapon === level.w_slaughter_slide ? 0 : -1;
}

function private is_valid_target(ai)
{
    if (!isdefined(ai) || !isalive(ai) || zm_utility::is_magic_bullet_shield_enabled(ai))
    {
        return false;
    }

    if (isdefined(ai.marked_for_death) && ai.marked_for_death || isdefined(ai.ignore_nuke) && ai.ignore_nuke)
    {
        return false;
    }

    if (isdefined(ai.zm_ai_category))
    {
        return ai.zm_ai_category === #"basic" || ai.zm_ai_category === #"enhanced" || ai.zm_ai_category === #"popcorn";
    }

    return ai.archetype === #"zombie";
}
