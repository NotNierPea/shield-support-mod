#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_board_to_death;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_board_to_death", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_board_to_death", "time", 300, &enable, &disable, undefined);
}

function enable()
{
    self thread watch_boarding();
}

function disable()
{

}

function watch_boarding()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");

    while (true)
    {
        s_window = self waittill(#"boarding_window");

        if (!isdefined(s_window.origin))
        {
            continue;
        }

        self bgb::do_one_shot_use();
        level thread kill_at_window(s_window.origin);
    }
}

function kill_at_window(v_window)
{
    level endon(#"end_game");
    wait 0.3;
    a_ai = getaiteamarray(level.zombie_team);
    a_closest = arraysortclosest(a_ai, v_window, a_ai.size, 0, 180);

    foreach (ai in a_closest)
    {
        if (!is_valid_target(ai))
        {
            continue;
        }

        ai playsound(#"zmb_bgb_boardtodeath_imp");
        ai dodamage(ai.health + 100, ai.origin);
        wait randomfloatrange(0.05, 0.2);
    }
}

function private is_valid_target(ai)
{
    if (!isdefined(ai) || !isactor(ai) || !isalive(ai) || zm_utility::is_magic_bullet_shield_enabled(ai))
    {
        return false;
    }

    if (isdefined(ai.zm_ai_category))
    {
        return ai.zm_ai_category === #"basic" || ai.zm_ai_category === #"enhanced";
    }

    return ai.archetype === #"zombie";
}
