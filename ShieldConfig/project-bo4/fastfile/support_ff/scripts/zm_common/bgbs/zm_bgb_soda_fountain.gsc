#using scripts\core_common\system_shared;
#using scripts\zm_common\trials\zm_trial_disable_perks;
#using scripts\zm_common\trials\zm_trial_randomize_perks;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_perks;

#namespace zm_bgb_soda_fountain;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_soda_fountain", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_soda_fountain", "event", &event, undefined, undefined, &validation);
}

function validation()
{
    if (zm_trial_disable_perks::is_active() || zm_trial_randomize_perks::is_active())
    {
        return false;
    }

    return !self zm_perks::function_80cb4982();
}

function event()
{
    self endon(#"disconnect", #"bgb_update");
    self.n_soda_fountain_left = 5;

    while (self.n_soda_fountain_left > 0)
    {
        s_result = self waittill(#"perk_purchased");
        self bgb::do_one_shot_use();
        a_exclude = [];

        if (isdefined(s_result.perk))
        {
            a_exclude[0] = s_result.perk;
        }

        self zm_perks::function_b2cba45a(a_exclude);
        self.n_soda_fountain_left--;
        self bgb::set_timer(self.n_soda_fountain_left, 5);
    }
}
