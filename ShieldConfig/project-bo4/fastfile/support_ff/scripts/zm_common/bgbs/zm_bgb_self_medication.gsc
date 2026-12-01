#using scripts\core_common\laststand_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_laststand;
#using scripts\zm_common\zm_perks;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_self_medication;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_self_medication", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_self_medication", "event", &event, undefined, undefined, &validation);
    bgb::register_actor_death_override(#"zm_bgb_self_medication", &actor_death_override);
    bgb::register_lost_perk_override(#"zm_bgb_self_medication", &lost_perk_override, 0);
}

function validation()
{
    return !(isdefined(self.var_bdeb0f02) && self.var_bdeb0f02);
}

function event()
{
    self endon(#"disconnect", #"bgb_update");
    self.n_self_medication_left = 3;
    self.w_min_last_stand_pistol_override = get_ray_gun();
    self thread hold_end_game();

    while (self.n_self_medication_left > 0)
    {
        self waittill(#"self_medication_kill");
        self self_revive();
    }

    self notify(#"self_medication_complete");
}

// everyone being down does not end the game while the gum is held
function hold_end_game()
{
    level zm_utility::function_3e549e65();
    self waittill(#"disconnect", #"bgb_update", #"self_medication_complete");

    if (isdefined(self))
    {
        self.w_min_last_stand_pistol_override = undefined;
    }

    wait 0.2;
    level zm_utility::function_b7e5029f();
}

// the last stand pistol while the gum is held, where the map has a Ray Gun
function private get_ray_gun()
{
    w_ray_gun = getweapon(#"ray_gun");
    return isdefined(level.zombie_weapons) && isdefined(level.zombie_weapons[w_ray_gun]) ? w_ray_gun : undefined;
}

function actor_death_override(e_attacker)
{
    if (!isplayer(e_attacker) || !isdefined(e_attacker.n_self_medication_left) || !e_attacker laststand::player_is_in_laststand())
    {
        return;
    }

    if (isdefined(e_attacker.var_bdeb0f02) && e_attacker.var_bdeb0f02)
    {
        return;
    }

    e_attacker thread bgb::bgb_revive_watcher();
    e_attacker notify(#"self_medication_kill");
}

function self_revive()
{
    self bgb::do_one_shot_use();
    self playsoundtoplayer(#"zmb_bgb_self_medication", self);

    if (isdefined(self.revivetrigger) && isdefined(self.revivetrigger.beingrevived))
    {
        self.revivetrigger setinvisibletoall();
        self.revivetrigger.beingrevived = 0;
    }

    self thread zm_laststand::auto_revive(self, 0);
    self.n_self_medication_left--;
    self bgb::set_timer(self.n_self_medication_left, 3);
}

// the perks come back with the revive, bgb_revive_watcher marks it
function lost_perk_override(perk, e_loser = undefined, e_owner = undefined)
{
    if (isdefined(e_loser) && isdefined(e_owner) && e_loser == e_owner)
    {
        self thread zm_perks::function_b2dfd295(perk, &bgb::function_bd839f2c);
    }

    return false;
}
