#using scripts\core_common\flag_shared;
#using scripts\core_common\system_shared;
#using scripts\core_common\util_shared;
#using scripts\zm_common\zm_bgb;
#using scripts\zm_common\zm_customgame;
#using scripts\zm_common\zm_magicbox;
#using scripts\zm_common\zm_unitrigger;
#using scripts\zm_common\zm_utility;

#namespace zm_bgb_unbearable;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_unbearable", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    level._effect[#"zm_bgb_unbearable"] = #"zombie/fx_bgb_unbearable_box_flash_zmb";
    bgb::register(#"zm_bgb_unbearable", "event", &event, undefined, undefined, &validation);
}

function validation()
{
    if (!isarray(level.chests) || !level.chests.size || zm_custom::function_901b751c(#"zmmysteryboxstate") === 0)
    {
        return false;
    }

    return true;
}

// zm_magicbox holds the bear spin and sends this while the gum is held
function event()
{
    self endon(#"disconnect", #"bgb_update");
    s_result = self waittill(#"zm_bgb_unbearable");
    self bgb::do_one_shot_use(1);

    if (isdefined(s_result.chest))
    {
        s_result.chest thread respin(self);
    }
}

function respin(player)
{
    self.zbarrier notify(#"randomization_done");
    self.zbarrier remove_bear();
    self.zbarrier notify(#"box_hacked_respin");

    // the opener left during the bear: let the box close
    if (!isdefined(player))
    {
        self notify(#"trigger", {#activator:level});
        return;
    }

    playfx(level._effect[#"zm_bgb_unbearable"], self.zbarrier.origin, anglestoforward(self.zbarrier.angles), anglestoup(self.zbarrier.angles));
    self.no_fly_away = 1;
    self.zbarrier playsound(#"zmb_bgb_powerup_respin");
    self thread zm_unitrigger::unregister_unitrigger(self.unitrigger_stub);
    zm_utility::play_sound_at_pos("open_chest", self.zbarrier.origin);
    zm_utility::play_sound_at_pos("music_chest", self.zbarrier.origin);
    self.zbarrier thread zm_magicbox::treasure_chest_weapon_spawn(self, player);
    self.zbarrier waittill(#"randomization_done");
    self.no_fly_away = undefined;

    if (!level flag::get("moving_chest_now"))
    {
        self.grab_weapon_hint = 1;
        self.grab_weapon = self.zbarrier.weapon;
        self thread zm_unitrigger::register_static_unitrigger(self.unitrigger_stub, &zm_magicbox::magicbox_unitrigger_think);
        self thread zm_magicbox::treasure_chest_timeout(player);
    }
}

function remove_bear()
{
    if (isdefined(self.weapon_model))
    {
        v_origin = self.weapon_model.origin;
        self.weapon_model delete();
    }
    else
    {
        v_origin = self.origin + (0, 0, 40);
    }

    if (isdefined(level.chest_joker_model))
    {
        self.weapon_model = util::spawn_model(level.chest_joker_model, v_origin, self.angles + (0, 180, 0));
    }

    if (!isdefined(self.weapon_model))
    {
        return;
    }

    self.weapon_model playsound(#"zmb_bgb_unbearable_activate");
    wait 0.35;
    self.weapon_model moveto(self.origin, 1, 0.5);
    self.weapon_model waittill(#"movedone");
    self.weapon_model delete();
    self.weapon_model = undefined;
}
