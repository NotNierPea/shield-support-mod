#using scripts\core_common\array_shared;
#using scripts\core_common\clientfield_shared;
#using scripts\core_common\system_shared;
#using scripts\core_common\util_shared;
#using scripts\zm_common\bgbs\zm_bgb_dividend_yield;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_score;

#namespace zm_bgb_profit_sharing;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_profit_sharing", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_profit_sharing", "time", 600, &enable, &disable, undefined, undefined);
    bgb::register_add_to_player_score_override(#"zm_bgb_profit_sharing", &add_to_player_score_override, 1);
}

function enable()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self thread bgb::function_f51e3503(720, &on_player_near, &on_player_left);
    self thread glow_until_end();
}

function disable()
{

}

// dividend yield's 3rd person glow field plays BO3's profit sharing effect
function glow_until_end()
{
    self endon(#"disconnect");
    self clientfield::set("" + #"hash_11a25fb3db96fc2d", 1);
    self waittill(#"bled_out", #"bgb_update");
    self clientfield::set("" + #"hash_11a25fb3db96fc2d", 0);
    self notify(#"profit_sharing_complete");
}

function add_to_player_score_override(n_points, str_awarded_by, b_is_owner)
{
    if (n_points == 0 || str_awarded_by == #"zm_bgb_profit_sharing" || str_awarded_by == #"zm_bgb_dividend_yield")
    {
        return n_points;
    }

    switch (str_awarded_by)
    {
        case #"reviver":
        case #"magicbox_bear":
        case #"bonus_points_powerup_shared":
            return n_points;
        default:
            break;
    }

    if (b_is_owner)
    {
        self share_points(n_points);
        return n_points;
    }

    foreach (e_player in level.players)
    {
        if (!isdefined(e_player) || e_player == self || e_player bgb::get_enabled() !== #"zm_bgb_profit_sharing")
        {
            continue;
        }

        if (isarray(e_player.var_9c42f3fe) && array::contains(e_player.var_9c42f3fe, self))
        {
            e_player thread zm_score::add_to_player_score(n_points, 1, #"zm_bgb_profit_sharing");
        }
    }

    return n_points;
}

function private share_points(n_points)
{
    if (!isarray(self.var_9c42f3fe))
    {
        return;
    }

    foreach (e_player in self.var_9c42f3fe)
    {
        if (isdefined(e_player))
        {
            e_player thread zm_score::add_to_player_score(n_points, 1, #"zm_bgb_profit_sharing");
        }
    }
}

function on_player_near(e_player)
{
    self zm_bgb_dividend_yield::function_51e0947e();
    e_player zm_bgb_dividend_yield::function_51e0947e();
    str_notify = "profit_sharing_fx_stop_" + self getentitynumber();
    level util::waittill_any_ents(e_player, "disconnect", e_player, str_notify, self, "disconnect", self, "profit_sharing_complete");

    if (isdefined(self))
    {
        self zm_bgb_dividend_yield::function_68790c5a();
    }

    if (isdefined(e_player))
    {
        e_player zm_bgb_dividend_yield::function_68790c5a();
    }
}

function on_player_left(e_player)
{
    str_notify = "profit_sharing_fx_stop_" + self getentitynumber();
    e_player notify(str_notify);
}
