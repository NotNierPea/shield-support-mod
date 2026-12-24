// getcharactercustomizationforxuid gives a bot the host's look, they all stood in the lobby as clones of the host
detour frontend<scripts\core\gametypes\frontend.csc>::function_f00765ad(localclientnum, xuid, ccobject, index, var_3f0e790b)
{
    level endon(#"lobby_change");

    scenes = undefined;
    role = (sessionmodeismultiplayergame() && LobbyIsBotXuid(xuid)) ? LobbyBotRole(xuid) : undefined;
    if(isdefined(role))
     scenes = [[ @frontend<scripts\core\gametypes\frontend.csc>::function_b7d4bfd9 ]](getcharacterfields(role, 1), var_3f0e790b);

    if(!isdefined(scenes) || scenes.size == 0)
    {
        self.shield_bot_role = undefined;
        self [[ @frontend<scripts\core\gametypes\frontend.csc>::function_f00765ad ]](localclientnum, xuid, ccobject, index, var_3f0e790b);
        return;
    }

    ccobject [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::show_model ]]();
    ccobject [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::set_xuid ]](xuid);
    ccobject [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::set_character_mode ]](1);

    // every lobby change runs this again, and an update restarts the pose
    if(self.shield_bot_role !== role)
    {
        self.shield_bot_role = role;
        ccobject [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::function_15a8906a ]]([[ @character_customization<scripts\core_common\character_customization.csc>::function_3f5625f1 ]](1, role));

        // the same params as the original
        params = spawnstruct();
        params.scene = scenes[index % scenes.size].scene;
        params.scene_target = self;
        params.var_a34c858c = 1;
        params.var_c76f3e47 = 1;
        params.var_401d9a1 = 1;
        ccobject [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::update ]](params);
    }

    [[ @draft<scripts\core\gametypes\frontend_draft.csc>::function_e1f85a64 ]](ccobject, index, var_3f0e790b);
}

// xuids are strings here, a bot's starts with b070
LobbyIsBotXuid(xuid)
{
    return isstring(xuid) && xuid.size == 16 && getsubstr(xuid, 0, 4) == "b070";
}

// shield_bots_custom off: stock roles only, ours start at 15
LobbyBotRole(xuid)
{
    if(!isdefined(level.shield_lobby_bots))
     level.shield_lobby_bots = [];

    custom = getdvarint(#"shield_bots_custom", 1);
    role = level.shield_lobby_bots[xuid];
    if(isdefined(role) && (custom || role < 15))
     return role;

    roles = [];
    count = custom ? getplayerroletemplatecount(1) : 15;
    for(i = 0; i < count; i++)
    {
        fields = getplayerrolefields(i, 1);
        if(isdefined(fields) && isdefined(fields.var_422e172f) && fields.var_422e172f && [[ @frontend<scripts\core\gametypes\frontend.csc>::function_8d1cae0b ]](i, 1))
         roles[roles.size] = i;
    }
    if(roles.size == 0)
     return undefined;

    role = roles[randomint(roles.size)];
    level.shield_lobby_bots[xuid] = role;
    return role;
}
