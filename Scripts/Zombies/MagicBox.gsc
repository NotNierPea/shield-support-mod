/*
    The box's choice (zm_magicbox function_4aa1f177): function_db355791 is asked of every key of level.zombie_weapons and
    of what scripts put in front of them. Something that wasn't a weapon got to zm_weapons::get_nonalternate_weapon from
    the box's spin and ended a match (2026-12-04, "Invalid opcode", source unknown). It's never offered; the first is logged.
*/
detour zm_magicbox<scripts\zm_common\zm_magicbox.gsc>::function_db355791(player, weapon, var_21b5a3f4 = 1)
{
    if(!isweapon(weapon))
    {
        if(!isdefined(level.shield_box_not_weapon))
        {
            level.shield_box_not_weapon = 1;
            ShieldLog("^1[box] not a weapon in the box's choice: " + MagicBoxKind(weapon));
        }
        return 0;
    }

    return [[ @zm_magicbox<scripts\zm_common\zm_magicbox.gsc>::function_db355791 ]](player, weapon, var_21b5a3f4);
}

// what a value is, for the log (only strings and numbers are joined to text)
MagicBoxKind(value)
{
    if(!isdefined(value))
     return "undefined";
    if(isstring(value))
     return "string " + value;
    if(isint(value) || isfloat(value))
     return "number " + value;
    if(ishash(value))
     return "hash";
    if(isstruct(value))
     return "struct";
    if(isentity(value))
     return "entity";
    if(isarray(value))
     return "array";
    return "something else";
}
