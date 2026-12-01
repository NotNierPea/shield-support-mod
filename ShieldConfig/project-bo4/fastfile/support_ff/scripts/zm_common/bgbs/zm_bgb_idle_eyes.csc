#using scripts\core_common\callbacks_shared;
#using scripts\core_common\postfx_shared;
#using scripts\core_common\system_shared;
#using scripts\zm_common\bgbs\zm_bgb_eye_candy;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_idle_eyes;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_idle_eyes", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_idle_eyes", "activated");
    callback::on_localplayer_spawned(&on_localplayer_spawned);
}

function on_localplayer_spawned(localclientnum)
{
    self notify(#"idle_eyes_watch");
    self thread watch_screen(localclientnum);
}

// no field of its own, as eye candy's: the world in grey, bent
function watch_screen(localclientnum)
{
    self endon(#"death", #"idle_eyes_watch");
    b_shown = 0;

    while (true)
    {
        wait 0.1;
        b_active = self zm_bgb_eye_candy::is_running(localclientnum, #"zm_bgb_idle_eyes") ? 1 : 0;

        if (b_active == b_shown)
        {
            continue;
        }

        b_shown = b_active;

        if (b_active)
        {
            self thread postfx::playpostfxbundle(#"pstfx_zm_screen_warp");
            visionsetnaked(localclientnum, "zombie_noire", 0.5);
            self thread watch_death(localclientnum);
        }
        else
        {
            self notify(#"idle_eyes_shown");
            self postfx::stoppostfxbundle(#"pstfx_zm_screen_warp");
            zm_bgb_eye_candy::reset_vision(localclientnum);
        }
    }
}

function watch_death(localclientnum)
{
    self endon(#"idle_eyes_shown");
    self waittill(#"death");
    zm_bgb_eye_candy::reset_vision(localclientnum);
}
