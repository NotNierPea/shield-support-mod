/*
    Fix weird luna bug on zm_office cleanup?
*/
detour zm_office_cleanup<scripts\zm\zm_office_cleanup.gsc>::function_7956439e(ai, target)
{
    enemy = self.favoriteenemy;
    if(isdefined(enemy) && !isdefined(enemy.hunted_by) && self.archetype === #"zombie_dog")
     enemy.hunted_by = 1;

    return [[ @zm_office_cleanup<scripts\zm\zm_office_cleanup.gsc>::function_7956439e ]](ai, target);
}
