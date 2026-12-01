#using scripts\core_common\system_shared;
#using scripts\zm_common\zm_bgb;

#namespace zm_bgb_eye_candy;

function autoexec __init__system__()
{
    system::register(#"zm_bgb_eye_candy", &__init__, undefined, #"bgb");
}

function __init__()
{
    if (!(isdefined(level.bgb_in_use) && level.bgb_in_use))
    {
        return;
    }

    bgb::register(#"zm_bgb_eye_candy", "activated", 1, undefined, undefined, &validation, &activation);
    bgb::function_57eb02e(#"zm_bgb_eye_candy");
}

function validation()
{
    return !self bgb::get_active();
}

// one look after the other, the client follows the gum's timer
function activation()
{
    self endon(#"disconnect");
    self thread play_look_sounds();
    self bgb::run_timer(240);
    self notify(#"eye_candy_done");
    self playsoundtoplayer(#"zmb_bgb_eyecandy_deactivate", self);
}

function play_look_sounds()
{
    self endon(#"disconnect", #"bled_out", #"bgb_update", #"eye_candy_done");
    a_str_sounds = array(#"zmb_bgb_eyecandy_0", #"zmb_bgb_eyecandy_1", #"zmb_bgb_eyecandy_2", #"zmb_bgb_eyecandy_3");

    foreach (str_sound in a_str_sounds)
    {
        self playsoundtoplayer(str_sound, self);
        wait 60;
    }
}
