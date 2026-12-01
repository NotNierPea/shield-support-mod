#using scripts\core_common\system_shared;
#using scripts\zm_common\trials\zm_trial_disable_perks;
#using scripts\zm_common\trials\zm_trial_randomize_perks;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_perks;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_unquenchable;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_unquenchable", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_unquenchable", "event", &event, undefined, undefined, &validation);
}

function validation()
{
    if (zm_trial_disable_perks::is_active() || zm_trial_randomize_perks::is_active())
    {
        return false;
    }

    return !self zm_perks::function_9a0e9d65() && !self zm_perks::function_80cb4982();
}

function event()
{
    self endon(#"disconnect", #"bgb_update");

    while (true)
    {
        self waittill(#"perk_purchased");

        // perk machines: zm_utility::can_player_purchase_perk lets the purchase over the limit through
        if (self is_at_purchase_limit())
        {
            break;
        }

        self waittilltimeout(6, #"perk_acquired", #"player_downed");
        waittillframeend();

        // altars sell each perk once, so the one that fills the last slot brings the extra perk
        if (self zm_perks::function_9a0e9d65())
        {
            self zm_perks::function_b2cba45a();
            break;
        }
    }

    self bgb::do_one_shot_use(1);
}

function private is_at_purchase_limit()
{
    n_limit = self zm_utility::get_player_perk_purchase_limit();
    return isdefined(n_limit) && isdefined(self.num_perks) && self.num_perks >= n_limit;
}
