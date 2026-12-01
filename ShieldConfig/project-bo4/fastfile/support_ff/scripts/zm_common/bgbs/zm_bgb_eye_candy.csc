#using scripts\core_common\array_shared;
#using scripts\core_common\callbacks_shared;
#using scripts\core_common\math_shared;
#using scripts\core_common\postfx_shared;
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

    bgb::register(#"zm_bgb_eye_candy", "activated");
    level.a_eye_candy = [];
    add_look("yellow", #"pstfx_zm_bgb_eye_candy_yellow");
    add_look("green", #"pstfx_zm_bgb_eye_candy_green");
    add_look("purple", #"pstfx_zm_bgb_eye_candy_purple");
    add_look("blue", #"pstfx_zm_bgb_eye_candy_blue");
    callback::on_localplayer_spawned(&on_localplayer_spawned);
}

function private add_look(str_color, str_postfx)
{
    s_look = spawnstruct();
    s_look.str_vision = "zm_bgb_candy_" + str_color + "z";
    s_look.str_postfx = str_postfx;
    s_look.str_rob = "rob_zm_bgb_eye_candy_" + str_color;
    level.a_eye_candy[level.a_eye_candy.size] = s_look;
}

function on_localplayer_spawned(localclientnum)
{
    self notify(#"eye_candy_watch");
    self thread watch_looks(localclientnum);
}

// no field of its own: the gum's HUD models say if and how far it has run
function watch_looks(localclientnum)
{
    self endon(#"death", #"eye_candy_watch");
    s_current = undefined;

    while (true)
    {
        wait 0.2;
        s_look = self get_look(localclientnum);

        if (s_look !== s_current)
        {
            self thread show_look(localclientnum, s_look, s_current);
            s_current = s_look;
        }

        if (isdefined(s_look))
        {
            coat_zombies(localclientnum, s_look.str_rob);
        }
    }
}

function private show_look(localclientnum, s_look, s_last)
{
    self notify(#"eye_candy_shown");
    self endon(#"eye_candy_shown");

    if (isdefined(s_last))
    {
        self postfx::stoppostfxbundle(s_last.str_postfx);
    }

    if (!isdefined(s_look))
    {
        end_looks(localclientnum);
        return;
    }

    self thread postfx::playpostfxbundle(s_look.str_postfx);
    visionsetnaked(localclientnum, s_look.str_vision, 0.5);
    self waittill(#"death", #"eye_candy_watch");
    end_looks(localclientnum);
}

function private end_looks(localclientnum)
{
    reset_vision(localclientnum);
    coat_zombies(localclientnum, undefined);
}

// the vision set the visionset manager goes back to
function reset_vision(localclientnum)
{
    str_vision = "default";

    if (isdefined(level._fv2vs_prev_visionsets) && isdefined(level._fv2vs_prev_visionsets[localclientnum]))
    {
        str_vision = level._fv2vs_prev_visionsets[localclientnum];
    }

    visionsetnaked(localclientnum, str_vision, 0.5);
}

function is_running(localclientnum, str_bgb)
{
    return self.bgb === str_bgb && get_hud_value(localclientnum, "zmhud.bgb_activations_remaining") > 0;
}

function private get_look(localclientnum)
{
    if (!self is_running(localclientnum, #"zm_bgb_eye_candy"))
    {
        self.a_eye_candy = undefined;
        return undefined;
    }

    // another order each use, as BO3's
    if (!isdefined(self.a_eye_candy))
    {
        self.a_eye_candy = array::randomize(arraycopy(level.a_eye_candy));
    }

    n_look = int((1 - get_hud_value(localclientnum, "zmhud.bgb_timer")) * 4);
    return self.a_eye_candy[int(math::clamp(n_look, 0, 3))];
}

function private get_hud_value(localclientnum, str_model)
{
    model = getuimodel(getuimodelforcontroller(localclientnum), str_model);

    if (!isdefined(model))
    {
        return 0;
    }

    n_value = getuimodelvalue(model);
    return isdefined(n_value) ? n_value : 0;
}

// every zombie in the look's candy, or none
function private coat_zombies(localclientnum, str_rob)
{
    foreach (ai in getentarraybytype(localclientnum, 15))
    {
        if (!isdefined(ai) || ai.str_eye_candy === str_rob || isdefined(str_rob) && ai.team !== #"axis")
        {
            continue;
        }

        if (isdefined(ai.str_eye_candy))
        {
            ai stoprenderoverridebundle(ai.str_eye_candy);
        }

        ai.str_eye_candy = str_rob;

        if (isdefined(str_rob))
        {
            ai playrenderoverridebundle(str_rob);
        }
    }
}
