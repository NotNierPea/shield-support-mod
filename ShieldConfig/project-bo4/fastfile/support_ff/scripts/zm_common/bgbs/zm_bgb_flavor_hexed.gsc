#using scripts\core_common\array_shared;
#using scripts\core_common\laststand_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;

#namespace zm_bgb_flavor_hexed;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_flavor_hexed", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_flavor_hexed", "event", &event, undefined, undefined, undefined);
}

// held until the first hexed gum takes its place: its slot waits for it to be taken, from just after the drink
function event()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update");
    self thread give_hexed_bgbs(self get_hexed_bgbs());
    self waittill(#"flavor_hexed_empty");
}

// every consumable gum that is not in the player's pack
function private get_hexed_bgbs()
{
    a_str_pack = isarray(self.bgb_pack) ? self.bgb_pack : [];
    a_str_bgbs = [];

    foreach (s_bgb in level.bgb)
    {
        str_bgb = s_bgb.name;

        if (str_bgb === #"zm_bgb_flavor_hexed" || isinarray(a_str_pack, str_bgb))
        {
            continue;
        }

        if (isdefined(s_bgb.consumable) && s_bgb.consumable && zm_custom::function_3ac936c6(str_bgb))
        {
            a_str_bgbs[a_str_bgbs.size] = str_bgb;
        }
    }

    return array::randomize(a_str_bgbs);
}

// two random gums, one after the other
function give_hexed_bgbs(a_str_bgbs)
{
    self endon(#"disconnect", #"bled_out", #"bgb_gumball_anim_give");
    level endon(#"end_game");

    for (i = 0; i < 2; i++)
    {
        wait 1;

        while (self laststand::player_is_in_laststand())
        {
            waitframe(1);
        }

        str_bgb = self pick_bgb(a_str_bgbs);

        if (!isdefined(str_bgb))
        {
            self notify(#"flavor_hexed_empty");
            return;
        }

        arrayremovevalue(a_str_bgbs, str_bgb);
        self playsoundtoplayer(#"zmb_bgb_flavorhex", self);
        self bgb::give(str_bgb);

        if (level.bgb[str_bgb].limit_type === "activated")
        {
            self activate_bgb(str_bgb);
        }

        while (self bgb::is_enabled(str_bgb))
        {
            waitframe(1);
        }
    }
}

function private pick_bgb(a_str_bgbs)
{
    foreach (str_bgb in a_str_bgbs)
    {
        if (self can_use_bgb(str_bgb))
        {
            return str_bgb;
        }
    }

    return undefined;
}

function private can_use_bgb(str_bgb)
{
    if (str_bgb === #"zm_bgb_respin_cycle" && !isarray(level.chests))
    {
        return false;
    }

    if (!isdefined(level.bgb[str_bgb].validation_func))
    {
        return true;
    }

    b_valid = self [[level.bgb[str_bgb].validation_func]]();
    return isdefined(b_valid) && b_valid;
}

// an activated gum fires as soon as it can, as a drunk one does
function activate_bgb(str_bgb)
{
    while (self bgb::is_enabled(str_bgb))
    {
        if (!self laststand::player_is_in_laststand() && self can_use_bgb(str_bgb) && self bgb::function_a6c704c(str_bgb))
        {
            self notify(#"bgb_activation", str_bgb);
            return;
        }

        wait 0.25;
    }
}
