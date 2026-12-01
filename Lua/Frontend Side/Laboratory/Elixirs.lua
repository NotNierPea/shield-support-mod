-- .\hksc.exe ".\Lua\Elixirs.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\Elixirs.luac"

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

-- The Shield tab of the elixir menu: BO3's gums as elixirs (support_elixirs.ff, marked by their bundle's shieldelixir).

CoD.Shield = CoD.Shield or {}

-- what our tab filters by, the game's tabs have an item group
local SHIELD_ELIXIRS = "shield_elixirs"

local function IsShieldElixir( item )
	return item ~= nil and item[@"shieldelixir"] == 1
end

-- the consumable ones only online, like the game's tabs
local function ShieldElixirsOf( mode )
	local elixirs = {}

	for _, item in pairs( CoD.CACUtility.GetUnlockableItemTable() or {} ) do
		if IsShieldElixir( item ) and CoD.BitUtility.IsBitSet( item.modes, mode ) and item[@"hideinmenu"] ~= 1 and ( IsLive() or item.itemGroup == "bubblegum" ) then
			table.insert( elixirs, item )
		end
	end

	return CoD.CACUtility.SortUnlockableItemsBySortIndex( elixirs, mode )
end

-- whether the slot the menu was opened for has one of ours
local function IsShieldElixirEquipped( controller )
	local pack = Engine[@"getequippedbubblegumpack"]( controller )
	local loadout = DataSources.BGBLoadout and DataSources.BGBLoadout.getModel( controller )

	if pack == nil or loadout == nil or loadout.selectedIndex == nil then
		return false
	end

	local index = Engine[@"getbubblegumbuff"]( controller, pack, loadout.selectedIndex:get() )

	if index == nil or index <= CoD.CACUtility.EmptyItemIndex then
		return false
	end

	return IsShieldElixir( Engine[@"hash_487395843D470BE2"]( index, Enum[@"statindexoffset"][@"hash_648CD0338EE0B3AE"], Enum[@"emodes"][@"mode_zombies"] ) )
end

-- our tab after the game's, opened on when one of ours is equipped
local function AddShieldTab( controller, list )
	local items = list[list.customDataSourceHelper]
	local root = ListHelper_GetListHelperModel( list, true )

	if items == nil or root == nil then
		return
	end

	local elixirs = ShieldElixirsOf( Enum[@"emodes"][@"mode_zombies"] )

	if #elixirs == 0 then
		return
	end

	local equipped = IsShieldElixirEquipped( controller )

	if equipped then
		for _, item in ipairs( items ) do
			if item.properties then
				item.properties.selectIndex = false
			end
		end
	end

	local model = Engine[@"createmodel"]( root, #items + 1 )

	LuaUtils.CreateModelsFromTable( model, {
		name = @"shield/elixirs_tab",
		tabHasRestrictions = CoD.CACUtility.AnyElixirRestrictedInTable( elixirs )
	} )
	table.insert( items, {
		model = model,
		properties = {
			filter = SHIELD_ELIXIRS,
			selectIndex = equipped
		}
	} )
end

-- Put in again whenever the overrides of the mod are: the game's files can load after this one, or anew.
CoD.ElixirsReload = function ()
	local utility = CoD.CACUtility

	if utility and utility.GetUnlockableBGBItemsForItemGroupAndRarity and utility.GetUnlockableBGBItemsForItemGroupAndRarity ~= CoD.Shield.ElixirsOfTab then
		local game = utility.GetUnlockableBGBItemsForItemGroupAndRarity

		-- ours are in our tab only
		CoD.Shield.ElixirsOfTab = function ( mode, group, rarity )
			if group == SHIELD_ELIXIRS then
				return ShieldElixirsOf( mode )
			end

			local elixirs = {}

			for _, item in ipairs( game( mode, group, rarity ) ) do
				if not IsShieldElixir( item ) then
					table.insert( elixirs, item )
				end
			end

			return elixirs
		end

		utility.GetUnlockableBGBItemsForItemGroupAndRarity = CoD.Shield.ElixirsOfTab
	end

	local tabs = DataSources.BGBCategories

	if tabs and tabs.prepare and tabs.prepare ~= CoD.Shield.ElixirTabsPrepare then
		local prepare = tabs.prepare

		CoD.Shield.ElixirTabsPrepare = function ( controller, list, filter )
			prepare( controller, list, filter )
			AddShieldTab( controller, list )
		end

		tabs.prepare = CoD.Shield.ElixirTabsPrepare
	end

	local create = LUI.createMenu.BubblegumBuffSelect

	if create and create ~= CoD.Shield.ElixirMenu then
		CoD.Shield.ElixirMenu = function ( controller, userData )
			CoD.ElixirsReload()
			return create( controller, userData )
		end

		LUI.createMenu.BubblegumBuffSelect = CoD.Shield.ElixirMenu
	end
end

CoD.ElixirsReload()
