#using scripts\core_common\system_shared;
#using scripts\zm_common\trials\zm_trial_disable_perks;
#using scripts\zm_common\trials\zm_trial_randomize_perks;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_perks;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_on_the_house;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_on_the_house", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_on_the_house", "activated", 1, undefined, undefined, &validation, &activation);
}

function validation()
{
    if (zm_trial_disable_perks::is_active() || zm_trial_randomize_perks::is_active())
    {
        return false;
    }

    if (!zm_custom::function_901b751c(#"zmperksactive"))
    {
        return false;
    }

    if (has_free_perk_powerup())
    {
        return self bgb::function_9d8118f5();
    }

    return true;
}

function activation()
{
    if (has_free_perk_powerup())
    {
        self thread bgb::function_c6cd71d5("free_perk", undefined, 96);
        return;
    }

    // maps without the free perk powerup give the perk to everyone
    foreach (player in getplayers())
    {
        if (zm_utility::is_player_valid(player))
        {
            player zm_perks::function_b2cba45a();
        }
    }
}

function private has_free_perk_powerup()
{
    return isdefined(level.zombie_powerups) && isdefined(level.zombie_powerups[#"free_perk"]) && zm_custom::function_901b751c(#"zmpowerupsactive");
}
