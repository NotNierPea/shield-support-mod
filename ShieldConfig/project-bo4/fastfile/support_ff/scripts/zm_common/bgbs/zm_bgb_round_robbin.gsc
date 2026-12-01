#using scripts\core_common\flag_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_score;
#using scripts\zm_common\zm_trial;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_round_robbin;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_round_robbin", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_round_robbin", "activated", 1, undefined, undefined, &validation, &activation);
}

function validation()
{
    if (isdefined(level.b_round_robbin) && level.b_round_robbin || zm_trial::is_trial_mode())
    {
        return false;
    }

    if (!is_flag_set("spawn_zombies") || !is_flag_set("round_active"))
    {
        return false;
    }

    // a quest or boss fight holds the round
    if (is_flag_set(#"infinite_round_spawning") || is_flag_set(#"hold_round_end") || is_flag_set("round_reset"))
    {
        return false;
    }

    return getaiteamarray(level.zombie_team).size > 0;
}

function private is_flag_set(str_flag)
{
    return level flag::exists(str_flag) && level flag::get(str_flag);
}

function activation()
{
    level.b_round_robbin = 1;
    level.zombie_total = 0;
    playsoundatposition(#"zmb_bgb_round_robbin", (0, 0, 0));
    level notify(#"kill_round");
    wait 0.1;

    foreach (ai in getaiteamarray(level.zombie_team))
    {
        if (is_valid_target(ai))
        {
            ai dodamage(ai.health + 666, ai.origin);
        }
    }

    foreach (player in getplayers())
    {
        if (zm_utility::is_player_valid(player))
        {
            n_multiplier = zm_score::get_points_multiplier(player);
            player zm_score::add_to_player_score(int(n_multiplier * 1600));
        }
    }

    level thread unlock_round_robbin();
}

function unlock_round_robbin()
{
    level waittilltimeout(10, #"end_of_round");
    level.b_round_robbin = undefined;
}

function private is_valid_target(ai)
{
    if (!isdefined(ai) || !isalive(ai) || ai.zm_ai_category === #"boss" || zm_utility::is_magic_bullet_shield_enabled(ai))
    {
        return false;
    }

    return !(isdefined(ai.marked_for_death) && ai.marked_for_death) && !(isdefined(ai.var_d45ca662) && ai.var_d45ca662);
}
