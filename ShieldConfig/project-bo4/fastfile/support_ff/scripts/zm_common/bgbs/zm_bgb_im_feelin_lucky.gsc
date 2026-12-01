#using scripts\core_common\array_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_powerups;

#namespace zm_bgb_im_feelin_lucky;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_im_feelin_lucky", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_im_feelin_lucky", "activated", 1, undefined, undefined, &validation, &activation);
}

function validation()
{
    if (!zm_custom::function_901b751c(#"zmpowerupsactive") || !isarray(level.zombie_powerups) || !level.zombie_powerups.size)
    {
        return false;
    }

    return self bgb::function_9d8118f5();
}

// BO3's two activations as two powerups side by side
function activation()
{
    v_origin = self bgb::get_player_dropped_powerup_origin();
    v_right = anglestoright((0, self.angles[1], 0)) * 40;
    self drop_random_powerup(v_origin - v_right);
    self drop_random_powerup(v_origin + v_right);
}

function drop_random_powerup(v_origin)
{
    if (randomfloat(1) < 0.75)
    {
        str_powerup = zm_powerups::get_regular_random_powerup_name();
    }
    else
    {
        str_powerup = get_any_powerup_name();

        // one more roll before a free perk is handed out
        if (str_powerup === #"free_perk")
        {
            str_powerup = get_any_powerup_name();
        }
    }

    if (!isdefined(str_powerup))
    {
        return;
    }

    e_powerup = zm_powerups::specific_powerup_drop(str_powerup, v_origin, undefined, 0.1, undefined, undefined, 1, 1, 1, 1);

    if (isdefined(e_powerup))
    {
        e_powerup.e_player_owner = self;
    }
}

function private get_any_powerup_name()
{
    a_str_powerups = [];

    foreach (str_powerup, s_powerup in level.zombie_powerups)
    {
        if (s_powerup.player_specific === 1 || str_powerup === #"insta_kill_ug")
        {
            continue;
        }

        a_str_powerups[a_str_powerups.size] = str_powerup;
    }

    if (!a_str_powerups.size)
    {
        return undefined;
    }

    return array::random(a_str_powerups);
}
