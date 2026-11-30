// the zombies difficulty 1337 (Difficulty1337.gsc): the base health the blood overlay reads (zm_customgame.csc's is zm_base_difficulty's)
ZM1337Init()
{
    if(getgametypesetting(#"zmdifficulty") === 4)
     callback::on_localplayer_spawned(&ZM1337OnLocalPlayerSpawned);
}

ZM1337OnLocalPlayerSpawned(localclientnum)
{
    self endon(#"death");

    // after zm_customgame.csc's
    waitframe(1);

    bundle = getscriptbundle("zm_1337_difficulty");
    localplayer = function_5c10bd79(localclientnum);
    if(isdefined(bundle) && isdefined(localplayer))
     localplayer.var_ee9b8af0 = bundle.plybasehealth_n;
}
