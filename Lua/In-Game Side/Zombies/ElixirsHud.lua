-- The Death Machine (Fatal Contraption) in the HUD's powerups: DataSources.PowerUps reads this list when the HUD is built.
-- A post hook runs before its file does: not on zombieutility's, which makes the list.
local FIELD = "powerup_mini_gun"

local function known()
	for _, entry in ipairs( CoD.ZombieUtility.PowerUps.ClientFieldNames ) do
		if entry.clientFieldName == FIELD then
			return true
		end
	end
	return false
end

if CoD.ZombieUtility and CoD.ZombieUtility.PowerUps and not known() then
	table.insert( CoD.ZombieUtility.PowerUps.ClientFieldNames, { clientFieldName = FIELD, image = "ui_icon_shield_power_up_minigun" } )
end
