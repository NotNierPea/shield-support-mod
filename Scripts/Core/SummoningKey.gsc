// BO3's Summoning Key in MP and Blackout (BO4 Custom Maps/Summoning Key (BO4)/tools/build_key_mp.py), zm_room's throw (Core/scripts/zm/enh_summoning_key.gsc)
// the fire throws it along the view; its first bounce or an enemy it hits bursts: the enemies within 150 set on fire and killed, the key's kills
// it rests where it stops until its thrower walks over it, and is gone once they die (their class gives a new one); the swipe is the weapon's own melee

SummoningKeyInit()
{
    if(SessionModeIsZombiesGame())
     return;

    // Blackout: the launcher lists swapped for ours, the key and the Sentinel Artifact in them (Summoning Key's floor loot)
    if(sessionmodeiswarzonegame())
     SummoningKeyWZLoot();

    s = spawnstruct();
    s.weapon = getweapon(#"special_summoningkey_t8");
    if(!isdefined(s.weapon) || s.weapon.name == #"none")
     return;

    s.model = #"wpn_t7_shield_summoning_key_world";
    s.fx_trail = #"shield_key_trail";
    s.fx_burst = #"shield_key_throw_impact";
    s.fx_fire = #"shield_key_fire_torso";
    // BO3's on the ground: the blue light, its loop and the marker (their lights' description inline in support.ff)
    s.fx_ground = array(#"shield_key_ground_light", #"shield_key_light_loop", #"shield_key_marker");
    // BO3's, as zm_room's: the throw's pitch up and speed, its release (the throw anim's 12th frame) and end, the burst, gravity, bounces
    s.pitch = -6;
    s.speed = 1200;
    s.release = 0.4;
    s.anim_end = 0.57;
    s.radius = 150;
    s.damage = 1000;
    s.gravity = 800;
    s.bounce_along = 0.7;
    s.bounce_off = 0.5;
    // the ground's friction: it settles below settle_speed or after settle_hops hops
    s.ground_along = 0.45;
    s.ground_off = 0.3;
    s.settle_speed = 150;
    s.settle_hops = 3;
    level.shield_key = s;
    callback::on_spawned(&SummoningKeyOnSpawned);
}

// Blackout's floor loot: build_key_mp.py's copies of the launcher lists (the same names on every Blackout map) with both weapons added
SummoningKeyWZLoot()
{
    SummoningKeyWZSwap(#"guns_launchers", #"shield_guns_launchers");
    SummoningKeyWZSwap(#"guns_launchers_dlc1", #"shield_guns_launchers_dlc1");
}

// item_world_fixup's list swaps, match and prematch (read when the item points spawn); a playlist's own swap of the list kept
SummoningKeyWZSwap(stock, ours)
{
    if(!isdefined(level.var_ee110db8))
     level.var_ee110db8 = [];
    if(!isdefined(level.var_db0e7b82))
     level.var_db0e7b82 = [];
    if(!isdefined(level.var_ee110db8[stock]))
     level.var_ee110db8[stock] = ours;
    if(!isdefined(level.var_db0e7b82[stock]))
     level.var_db0e7b82[stock] = ours;
}

SummoningKeyIs(weapon)
{
    return isdefined(weapon) && isdefined(level.shield_key) && weapon.rootweapon == level.shield_key.weapon;
}

// the key they were given (its attachments and camo with it), still in their hands
SummoningKeyHas()
{
    return isdefined(self.shield_key_weapon) && self hasweapon(self.shield_key_weapon);
}

SummoningKeyOnSpawned()
{
    self notify(#"shield_key_spawned");
    // (each life its own: a key left from the last one is gone)
    self.shield_key_life = (isdefined(self.shield_key_life) ? self.shield_key_life : 0) + 1;
    self.shield_key_throwing = undefined;
    self.shield_key_weapon = undefined;
    self thread SummoningKeyWatchFire();
    self thread SummoningKeyWatchMissile();
    self thread SummoningKeyWatchSwitch();
}

// the fire throws it: the key leaves at the throw anim's release, the weapon is taken at its end (the fire time 0.6 s)
SummoningKeyWatchFire()
{
    self endon(#"death", #"disconnect", #"shield_key_spawned");

    while(true)
    {
        s_result = self waittill(#"weapon_fired", #"missile_fire");
        if(!SummoningKeyIs(s_result.weapon) || isdefined(self.shield_key_throwing))
         continue;

        self.shield_key_weapon = s_result.weapon;
        self.shield_key_throwing = 1;
        self playsoundtoplayer(#"shield_key_wpn_throw_ball", self);
        wait level.shield_key.release;
        self SummoningKeyLaunch(self SummoningKeyThrowVelocity(), 1);
        wait level.shield_key.anim_end - level.shield_key.release;
        self SummoningKeyTake();
        self.shield_key_throwing = undefined;
    }
}

// the crossbow's empty bolt deleted (no hit of its own)
SummoningKeyWatchMissile()
{
    self endon(#"death", #"disconnect", #"shield_key_spawned");

    while(true)
    {
        s_result = self waittill(#"missile_fire");
        if(isdefined(s_result.projectile) && SummoningKeyIs(s_result.weapon))
         s_result.projectile delete();
    }
}

// the weapon they switch from to it; switched away with its clip empty (fired, the game left it): thrown
SummoningKeyWatchSwitch()
{
    self endon(#"death", #"disconnect", #"shield_key_spawned");

    while(true)
    {
        s_result = self waittill(#"weapon_change");
        if(SummoningKeyIs(s_result.weapon))
        {
            self.shield_key_weapon = s_result.weapon;
            // (back from a scorestreak's gesture weapon: the weapon before it kept, the throw switches there)
            if(isdefined(s_result.last_weapon) && !(isdefined(s_result.last_weapon.isgestureweapon) && s_result.last_weapon.isgestureweapon))
             self.shield_key_prev = s_result.last_weapon;
            continue;
        }

        if(SummoningKeyIs(s_result.last_weapon) && !isdefined(self.shield_key_throwing) && self SummoningKeyHas() && self getweaponammoclip(self.shield_key_weapon) == 0)
        {
            ShieldLog("summoning key: " + self.name + " fired it empty, thrown");
            self SummoningKeyTake();
            self SummoningKeyLaunch(self SummoningKeyThrowVelocity(), 1);
        }
    }
}

// along the view, 6 degrees up
SummoningKeyThrowVelocity()
{
    angles = self getplayerangles();
    pitch = angles[0] + level.shield_key.pitch;
    if(pitch < -85)
     pitch = -85;
    if(pitch > 85)
     pitch = 85;
    return anglestoforward((pitch, angles[1], 0)) * level.shield_key.speed;
}

// the key taken (its camo kept for the pick up), back to the weapon before
SummoningKeyTake()
{
    if(!self SummoningKeyHas())
     return;

    self.shield_key_options = self SummoningKeyOptions();
    self takeweapon(self.shield_key_weapon);
    if(isdefined(self.shield_key_prev) && self hasweapon(self.shield_key_prev))
    {
        self switchtoweapon(self.shield_key_prev);
        return;
    }

    primaries = self getweaponslistprimaries();
    if(primaries.size)
     self switchtoweapon(primaries[0]);
}

// its camo and the rest of its options: the class's secondary as the loadout gives it (player_loadout's give_weapon), else the held key's
SummoningKeyOptions()
{
    if(sessionmodeismultiplayergame() && isdefined(self.class_num))
     return self calcweaponoptions(self.class_num, 1);
    return self getweaponoptions(self.shield_key_weapon);
}

// the key out of the hand: its world model as the weapon with its thrower's camo (zm_utility spawn_weapon_model's way)
SummoningKeyModel(owner, origin, angles)
{
    s = level.shield_key;
    key = spawn("script_model", origin);
    key.angles = angles;
    if(isdefined(owner) && isdefined(owner.shield_key_weapon) && isdefined(owner.shield_key_options))
     key useweaponmodel(owner.shield_key_weapon, s.model, owner.shield_key_options);
    else
     key setmodel(s.model);
    return key;
}

// the flying key from the eye, 7 to the right, short of a wall
SummoningKeyLaunch(v, b_throw)
{
    // (not picked up again at once: BO3's pass time)
    self.shield_key_cooldown = gettime() + 1500;
    origin = self geteye() + anglestoright(self getplayerangles()) * 7;
    trace = bullettrace(origin, origin + vectornormalize(v) * 80, 0, self);
    if(trace[#"fraction"] < 1)
     origin = origin + (trace[#"position"] - origin) * 0.7 * trace[#"fraction"];

    if(b_throw)
    {
        // (BO3's: the thrown key's sounds, Revelations' sweetener)
        playsoundatposition(#"shield_key_wpn_grenade_throw", origin);
        playsoundatposition(#"shield_key_prj_ball_oneshot", origin);
        playsoundatposition(#"shield_key_prj_summoning_key_throw_sweet", origin);
    }
    level thread SummoningKeyFly(origin, v, self, self.shield_key_life);
}

// someone the key hurts: an enemy player (anyone else in free for all) or an enemy actor (Blackout's zombies), alive
SummoningKeyIsEnemy(owner, ent)
{
    if(!isdefined(ent) || !isalive(ent) || ent === owner)
     return false;
    if(!isplayer(ent) && !isactor(ent))
     return false;
    if(!isdefined(owner) || !isdefined(owner.team))
     return true;
    if(isplayer(ent) && !(isdefined(level.teambased) && level.teambased))
     return true;
    return ent.team != owner.team;
}

// the flight: gravity, bounces, the first one's burst, an enemy in the way's; it rests once slow on the ground
SummoningKeyFly(origin, v, owner, life)
{
    s = level.shield_key;
    key = SummoningKeyModel(owner, origin, vectortoangles(v));
    fx = util::spawn_model(#"tag_origin", origin);
    fx linkto(key);
    // (an effect on a model the clients don't have yet doesn't show: a network frame first)
    util::wait_network_frame();
    playfxontag(s.fx_trail, fx, "tag_origin");
    key playloopsound(#"shield_key_prj_ball_loop");
    b_burst = 0;
    struck = [];
    n_ground = 0;
    t = 0.05;
    z_floor = origin[2] - 4000;
    for(n = 0; n < 400; n++)
    {
        fall = s.gravity * t;
        drop = 0.5 * fall * t;
        next = key.origin + v * t - (0, 0, drop);
        v = v - (0, 0, fall);
        // an enemy in the way (a bullet trace), the world by the players' collision (a box trace)
        e_trace = bullettrace(key.origin, next, 1, key);
        e_hit = e_trace[#"entity"];
        trace = physicstrace(key.origin, next, (-4, -4, -4), (4, 4, 4), key, 1);
        if(e_trace[#"fraction"] < trace[#"fraction"] && SummoningKeyIsEnemy(owner, e_hit) && !isinarray(struck, e_hit))
        {
            struck[struck.size] = e_hit;
            if(!b_burst)
            {
                b_burst = 1;
                level thread SummoningKeyBurst(e_trace[#"position"], owner);
            }
            v = v * 0.3;
            key moveto(e_trace[#"position"], t);
            wait t;
            continue;
        }

        if(isdefined(trace[#"startsolid"]) && trace[#"startsolid"])
        {
            // (inside something: up out of it)
            key moveto(key.origin + (0, 0, 8), t);
            wait t;
            continue;
        }

        if(trace[#"fraction"] < 1)
        {
            hit = trace[#"position"];
            normal = trace[#"normal"];
            if(!b_burst)
            {
                b_burst = 1;
                level thread SummoningKeyBurst(hit, owner);
            }
            if(length(v) > 120)
             playsoundatposition(#"shield_key_enh_key_bounce", hit);

            off = normal * vectordot(v, normal);
            b_ground = normal[2] > 0.7;
            if(b_ground)
            {
                n_ground++;
                v = (v - off) * s.ground_along - off * s.ground_off;
            }
            else
             v = (v - off) * s.bounce_along - off * s.bounce_off;

            hit = hit + normal * 2;
            key moveto(hit, t);
            wait t;
            if(b_ground && (length(v) < s.settle_speed || n_ground >= s.settle_hops))
             break;
            continue;
        }

        key moveto(next, t);
        key rotatepitch(720 * t, t);
        wait t;
        // (out of the world: back where it was thrown from)
        if(key.origin[2] < z_floor)
        {
            key.origin = origin;
            break;
        }
    }

    key stoploopsound();
    rest_at = key.origin;
    fx delete();
    key delete();
    level thread SummoningKeyRest(rest_at, (0, randomint(360), 0), owner, life);
}

// the throw's burst (BO3's effect and sound): the enemies within 150 set on fire and killed, the thrower's kills with the key
SummoningKeyBurst(origin, owner)
{
    s = level.shield_key;
    playfx(s.fx_burst, origin);
    playsoundatposition(#"shield_key_wpn_summoning_key_impact", origin);
    hit = [];
    foreach(ent in arraycombine(getplayers(), getaiarray(), 0, 0))
    {
        if(SummoningKeyIsEnemy(owner, ent) && distancesquared(ent.origin, origin) < s.radius * s.radius)
         hit[hit.size] = ent;
    }

    attacker = isplayer(owner) ? owner : undefined;
    foreach(ent in hit)
    {
        util::wait_network_frame();
        if(!isdefined(ent) || !isalive(ent))
         continue;
        playfxontag(s.fx_fire, ent, "j_spine4");
        ent dodamage(s.damage, origin, attacker, attacker, "none", "MOD_EXPLOSIVE", 0, s.weapon);
    }
}

// on the ground with its lights and marker (BO3's, 72 over it) until its thrower walks over it; gone with them
SummoningKeyRest(origin, angles, owner, life)
{
    s = level.shield_key;
    // (on the ground under it, by the players' collision as the flight)
    trace = physicstrace(origin + (0, 0, 16), origin - (0, 0, 2000), (-2, -2, 0), (2, 2, 2), undefined, 1);
    if(trace[#"fraction"] < 1)
     origin = trace[#"position"] + (0, 0, 4);

    key = SummoningKeyModel(owner, origin, angles);
    lights = util::spawn_model(#"tag_origin", origin + (0, 0, 72), (-90, 0, 0));
    util::wait_network_frame();
    foreach(fx in s.fx_ground)
     playfxontag(fx, lights, "tag_origin");

    wait 0.5;
    while(true)
    {
        if(!isdefined(owner) || !isalive(owner) || owner.shield_key_life !== life)
         break;
        if(!owner SummoningKeyHas() && !(isdefined(owner.shield_key_cooldown) && gettime() < owner.shield_key_cooldown) && distance2dsquared(owner.origin, origin) < 48 * 48 && abs(owner.origin[2] - origin[2]) < 72)
        {
            owner SummoningKeyPickUp();
            break;
        }
        wait 0.1;
    }

    key delete();
    lights delete();
}

// the key back in their hands, its camo kept, a spare in reserve (a shot that empties it: the game switches away before the throw)
SummoningKeyPickUp()
{
    weapon = isdefined(self.shield_key_weapon) ? self.shield_key_weapon : level.shield_key.weapon;
    self playsound(#"shield_key_zmb_summoning_ball_pickup");
    self.shield_key_prev = self getcurrentweapon();
    // (the class's options as the loadout gave them; Blackout has no class: the ones it was thrown with)
    options = (sessionmodeismultiplayergame() && isdefined(self.class_num)) ? self calcweaponoptions(self.class_num, 1) : self.shield_key_options;
    if(isdefined(options))
     self giveweapon(weapon, options);
    else
     self giveweapon(weapon);
    self.shield_key_weapon = weapon;
    self setweaponammoclip(weapon, 1);
    self setweaponammostock(weapon, 1);
    self switchtoweapon(weapon);
}
