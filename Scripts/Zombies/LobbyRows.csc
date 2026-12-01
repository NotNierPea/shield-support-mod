/*
    The zombies ready-up screen has four spots (frontend_draft.csc: zm_lobby_player_0 to 3, level.draftcharacters). With
    more players in the lobby the others stand in rows behind them, in the gaps: characters of the same class, their
    player's lobby character and outfit, playing the menus' standing idle at their place instead of a role's scene (those
    all stand at the four spots). Their name tags are the lobby's own (DirectorTagsUI3D has 16, by LobbyClients.<n>.entNum).

    shield_zm_rows_side / shield_zm_rows_depth / shield_zm_rows_up: how far apart, how far behind each row, how much higher
    (units), followed while the screen is open.
*/
ZombiesRows(localclientnum)
{
    level notify(#"shield_zm_rows");
    level endon(#"shield_zm_rows", #"disconnect", #"draft_closed");

    // (the four first, and the screen's camera)
    wait 0.15;
    last = undefined;

    while(isdefined(level.draftactive) && level.draftactive)
    {
        key = getdvarint(#"shield_zm_rows_side", 44) + " " + getdvarint(#"shield_zm_rows_depth", 50) + " " + getdvarint(#"shield_zm_rows_up", 0);
        if(last !== key)
        {
            last = key;
            ZombiesRowsPlace(localclientnum);
        }
        wait 0.5;
    }
}

ZombiesRowsPlace(localclientnum)
{
    if(!isdefined(level.shield_zm_rows))
     level.shield_zm_rows = [];
    if(!isdefined(level.shield_zm_rows_xuids))
     level.shield_zm_rows_xuids = [];

    players = [];
    all = function_664bca26(localclientnum, 1);
    if(isdefined(all))
    {
        for(i = 4; i < all.size && players.size < 13; i++)
        {
            if(isdefined(all[i]) && all[i] != 0)
             players[players.size] = {#xuid:all[i], #index:i};
        }
    }

    ZombiesRowsSlots(players);
    places = ZombiesRowsPlaces(localclientnum, players.size);
    shown = 0;
    own = 0;
    foreach(player in players)
    {
        if(isdefined(player.slot) && isdefined(places))
        {
            result = ZombiesRowsCharacter(localclientnum, player.slot, player, places[player.slot]);
            if(result > 0)
             shown++;
            if(result == 2)
             own++;
        }
    }

    line = "zm lobby rows: " + players.size + " more players, " + shown + " shown, " + own + " with a character of their own";
    if(level.shield_zm_rows_log !== line)
    {
        level.shield_zm_rows_log = line;
        ShieldLog("^3" + line);
    }
}

// who stands where: a player keeps their place while there (the others don't move when one joins), a place left is filled
ZombiesRowsSlots(players)
{
    for(i = 0; i < 13; i++)
    {
        if(!isdefined(level.shield_zm_rows_xuids[i]))
         continue;
        here = 0;
        foreach(player in players)
        {
            if(level.shield_zm_rows_xuids[i] == player.xuid)
            {
                player.slot = i;
                here = 1;
            }
        }
        if(!here)
        {
            level.shield_zm_rows_xuids[i] = undefined;
            ZombiesRowsDelete(i);
        }
    }

    foreach(player in players)
    {
        for(i = 0; i < 13 && !isdefined(player.slot); i++)
        {
            if(!isdefined(level.shield_zm_rows_xuids[i]))
            {
                level.shield_zm_rows_xuids[i] = player.xuid;
                player.slot = i;
            }
        }
    }

    // (more places than players: the last ones move into the ones left)
    foreach(player in players)
    {
        if(!isdefined(player.slot) || player.slot < players.size)
         continue;
        for(i = 0; i < players.size; i++)
        {
            if(isdefined(level.shield_zm_rows_xuids[i]))
             continue;
            level.shield_zm_rows_xuids[i] = player.xuid;
            level.shield_zm_rows_xuids[player.slot] = undefined;
            level.shield_zm_rows[i] = level.shield_zm_rows[player.slot];
            level.shield_zm_rows[player.slot] = undefined;
            player.slot = i;
            break;
        }
    }
}

// where more players stand: rows of 5, 6 and 5 behind the four spots' line, the middle first, away from the camera, facing it
ZombiesRowsPlaces(localclientnum, count)
{
    spots = [];
    foreach(name in array(#"zm_lobby_player_0", #"zm_lobby_player_1", #"zm_lobby_player_2", #"zm_lobby_player_3"))
    {
        spot = struct::get(name);
        if(isdefined(spot))
         spots[spots.size] = spot;
    }
    if(count <= 0 || spots.size < 2)
     return undefined;

    center = (0, 0, 0);
    facing = (0, 0, 0);
    along = undefined;
    foreach(spot in spots)
    {
        center += spot.origin;
        facing += anglestoforward((0, spot.angles[1], 0));
        foreach(other in spots)
        {
            between = other.origin - spot.origin;
            if(!isdefined(along) || lengthsquared(between) > lengthsquared(along))
             along = between;
        }
    }
    center = center / spots.size;
    along = vectornormalize((along[0], along[1], 0));
    back = (0 - along[1], along[0], 0);

    // (the camera's side is the front; without one near, the spots' own facing)
    camera = getcamposbylocalclientnum(localclientnum);
    front = facing;
    if(isdefined(camera) && distancesquared(camera, center) < 1000 * 1000)
     front = camera - center;
    if(vectordot(back, front) > 0)
     back = back * -1;

    side = getdvarint(#"shield_zm_rows_side", 44);
    depth = getdvarint(#"shield_zm_rows_depth", 50);
    up = getdvarint(#"shield_zm_rows_up", 0);
    angles = (0, vectortoangles(back * -1)[1], 0);

    places = [];
    sizes = array(5, 6, 5);
    for(row = 0; row < 3; row++)
    {
        for(i = 0; i < sizes[row]; i++)
        {
            // 0, -1, 1, -2, 2 in a row of 5, -0.5, 0.5, -1.5, 1.5, -2.5, 2.5 in one of 6
            step = int((i + 1) / 2);
            if(sizes[row] == 6)
             step = int(i / 2) + 0.5;
            if((sizes[row] == 6 && i % 2 == 0) || (sizes[row] == 5 && i % 2 == 1))
             step = 0 - step;
            place = spawnstruct();
            place.origin = center + along * (step * side) + back * (depth * (row + 1)) + (0, 0, up * (row + 1));
            place.angles = angles;
            places[places.size] = place;
        }
    }

    if(!isdefined(level.shield_zm_rows_told))
    {
        level.shield_zm_rows_told = 1;
        ShieldLog("^3zm lobby rows: the spots' middle " + center + ", behind is " + back + ", camera " + (isdefined(camera) ? camera : "none"));
    }
    return places;
}

// a look for a player the lobby has no character for: one of the characters of the four in front, always the same
ZombiesRowsDefault(player)
{
    roles = [];
    if(!isdefined(level.draftcharacters))
     return undefined;
    foreach(character in level.draftcharacters)
    {
        data = isdefined(character) ? character.var_d781e2e4 : undefined;
        if(isdefined(data) && isdefined(data.selectedcharacterdata) && isdefined(data.selectedcharacterdata.charactertype) && data.selectedcharacterdata.charactertype > 0)
         roles[roles.size] = data.selectedcharacterdata.charactertype;
    }
    if(roles.size == 0)
     return undefined;
    return [[ @character_customization<scripts\core_common\character_customization.csc>::function_3f5625f1 ]](currentsessionmode(), roles[player.index % roles.size]);
}

// a row's character (frontend_draft.csc setup_team and function_93a4f3c5, Podium.csc): 0 none, 1 a default one, 2 the player's
ZombiesRowsCharacter(localclientnum, slot, player, place)
{
    result = 2;
    look = function_5add6d0c(player.xuid);
    if(!isdefined(look) || !isdefined(look.charactertype) || look.charactertype <= 0)
    {
        result = 1;
        look = ZombiesRowsDefault(player);
        if(!isdefined(look))
        {
            ZombiesRowsDelete(slot);
            return 0;
        }
    }

    mode = currentsessionmode();
    character = level.shield_zm_rows[slot];
    if(!isdefined(character))
    {
        model = util::spawn_model(localclientnum, "tag_origin", place.origin, place.angles);
        model.targetname = "shield_zm_rows_" + slot;
        character = [[ @character_customization<scripts\core_common\character_customization.csc>::function_dd295310 ]](model, localclientnum, 0);
        if(!isdefined(character))
        {
            model delete();
            return 0;
        }
        level.shield_zm_rows[slot] = character;
        character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::set_character_mode ]](mode);
    }

    data = character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::function_82e05d64 ]]();
    data.xuid = player.xuid;
    changed = !isdefined(data.shield_look) || [[ @character_customization<scripts\core_common\character_customization.csc>::function_aa5382ed ]](data.shield_look, look);
    moved = !isdefined(data.shield_place) || data.shield_place.origin != place.origin || data.shield_place.angles != place.angles;

    if(changed || moved)
    {
        data.shield_look = look;
        data.shield_place = place;
        if(changed)
         character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::function_15a8906a ]](look);
        character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::show_model ]]();

        data.params = spawnstruct();
        data.params.sessionmode = mode;
        data.params.anim_name = getherogender(look.charactertype, mode) == #"female" ? #"pb_fem_frontend_default" : #"pb_male_frontend_default";
        data.params.align_struct = place;
        data.params.var_c76f3e47 = 1;
        data.params.var_401d9a1 = 1;
        character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::update ]](data.params);
    }

    ZombiesRowsTag(character, ZombiesLobbyClient(player.xuid, player.index));
    return result;
}

// its name tag, when the lobby's menu has one for that player
ZombiesRowsTag(character, index)
{
    clients = getuimodel(getglobaluimodel(), "LobbyClients");
    client = isdefined(clients) ? getuimodel(clients, index + 1) : undefined;
    if(!isdefined(client) || !isdefined(getuimodel(client, "visible")))
     return;
    [[ @draft<scripts\core\gametypes\frontend_draft.csc>::function_e1f85a64 ]](character, index, [[ @draft<scripts\core\gametypes\frontend_draft.csc>::function_f701ad2a ]]());
    // (the game writes it once only, a character that was made again has another)
    if(isdefined(character.var_d781e2e4.var_90ba8f6f))
     setuimodelvalue(character.var_d781e2e4.var_90ba8f6f, character [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::function_47cb6b19 ]]());
}

ZombiesRowsDelete(slot)
{
    if(!isdefined(level.shield_zm_rows) || !isdefined(level.shield_zm_rows[slot]))
     return;
    level.shield_zm_rows[slot] [[ @namespace_7da27482<scripts\core_common\character_customization.csc>::delete_models ]]();
    level.shield_zm_rows[slot] = undefined;
}

// the four are deleted (the screen closes, or is set up again): the rows with them
detour draft<scripts\core\gametypes\frontend_draft.csc>::function_20811f66(localclientnum)
{
    level notify(#"shield_zm_rows");
    for(i = 0; i < 13; i++)
     ZombiesRowsDelete(i);
    level.shield_zm_rows = [];
    level.shield_zm_rows_xuids = [];
    return [[ @draft<scripts\core\gametypes\frontend_draft.csc>::function_20811f66 ]](localclientnum);
}
