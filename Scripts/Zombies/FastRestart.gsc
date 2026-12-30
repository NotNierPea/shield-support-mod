// fast restart fixes
FastRestartFixes()
{
    switch(level.script)
    {
        case "zm_orange":
        TagFastRestartFix();
        break;

        case "zm_zodt8":
        level.var_58bc5d04 = gettime();
        break;
    }
}

// trinkets quest
TagFastRestartFix()
{
    while(!isdefined(level._ee) || !isdefined(level._ee[#"hash_729a1e4eb041be9b"]))
     waitframe(1);

    foreach(step in level._ee[#"hash_729a1e4eb041be9b"].steps)
    {
        if(step.name == #"step_1")
         step.setup_func = &TagTrinketQuest;
    }
}

TagTrinketQuest(b_skipped)
{
    wait 3;
    [[ @zm_orange_ee_misc<scripts\zm\zm_orange_ee_misc.gsc>::trinket_quest ]](0);
}
