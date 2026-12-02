--[[
		.\hksc.exe ".\Lua\Mastercraft.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\Mastercraft.luac"
]]

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

-- allow camos on mastercrafts
CoD.CACUtility.OpenWeaponPersonalizationOverlay = function ( f266_arg0, f266_arg1, f266_arg2, f266_arg3, f266_arg4, f266_arg5 )
	local f266_local0 = "WeaponPersonalization"
	--if CoD.SafeGetModelValue( f266_arg4:getModel(), "isMastercraft" ) then
	--	f266_local0 = "WeaponTabbedAccessoriesSelect"
	--end
	CoD.CACUtility.OpenCACOverlay( f266_arg0, f266_arg1, f266_arg2, f266_local0, f266_arg3, f266_arg5 )
end

--[[
	Keep the mastercraft when a camo (or reticle) goes on it. The game's camo list (GetWeaponOptionsTableForCategory)
	sets menu._baseWeaponModelSlot to the mastercraft's base slot when the weapon has the mastercraft's "theme" camo
	(attachmenttable theme row with a base slot), and equipping or previewing any camo then writes that slot back:
	the base model. Mastercrafts whose theme row has no base slot never got it, so camos already worked on them.
	Zombies and Blackout clear the slot of every non-base signature weapon on a camo instead.
]]
local CAMO_GROUP = Enum[@"eweaponoptiongroup"][@"weaponoption_group_camo"]
local Wrapped = {}
local InstallCamoKeep = nil
-- our weapons with Blackout items (Summoning Key (BO4)/tools/build_key_mp.py WZ_ITEMS), for the Blackout armory
local WZ_ARMORY_WEAPONS = { @"melee_sentinel_t8", @"special_summoningkey_t8" }

local function IsWrapped( func )
	return func ~= nil and Wrapped[func] == true
end

local function CurrentWeaponModelSlot( menu )
	local slotModel = CoD.WeaponOptionsUtility.GetWeaponSlotModelForMode( menu )
	return slotModel and slotModel:get()
end

local function WrapOptionsTable( original )
	local wrapper = function ( menu, controller, group, weaponIndex, attachment, allFilters )
		-- ZM / WZ utilities can load after this file
		InstallCamoKeep()

		local result = original( menu, controller, group, weaponIndex, attachment, allFilters )

		-- the game's pick, still used to take a theme off
		menu._shieldThemeBaseSlot = menu._baseWeaponModelSlot

		local ok, slot = pcall( CurrentWeaponModelSlot, menu )
		if ok and slot then
			menu._baseWeaponModelSlot = slot
		end

		return result
	end

	Wrapped[wrapper] = true
	return wrapper
end

local function WrapClearOptions( original )
	local wrapper = function ( element, menu, controller )
		local category = element and CoD.SafeGetModelValue( element:getModel(), "weaponOptionCategory" )

		-- taking a mastercraft theme off still goes back to the base weapon
		if category == "theme" and menu then
			local kept = menu._baseWeaponModelSlot
			menu._baseWeaponModelSlot = menu._shieldThemeBaseSlot
			local ok, err = pcall( original, element, menu, controller )
			menu._baseWeaponModelSlot = kept

			if not ok then
				error( err )
			end
			return
		end

		return original( element, menu, controller )
	end

	Wrapped[wrapper] = true
	return wrapper
end

-- ZM / WZ variant slots keep their weapon model slot through a camo
local function WrapVariantCamo( original, utility )
	local wrapper = function ( self, element, controller, menu )
		local typeModel = element and element:getModel( controller, "weaponOptionType" )
		local itemIndex = menu and menu._model and menu._model.itemIndex and menu._model.itemIndex:get()

		if not typeModel or typeModel:get() ~= CAMO_GROUP or not itemIndex then
			return original( self, element, controller, menu )
		end

		local variant = utility.GetVariantSlot( controller, itemIndex, true )
		local slot = variant and variant.weaponModelSlot and variant.weaponModelSlot:get()
		local menuSlotModel = menu._model.weaponModelSlot
		local menuSlot = menuSlotModel and menuSlotModel:get()

		original( self, element, controller, menu )

		local restored = false

		if slot and variant.weaponModelSlot:get() ~= slot then
			variant.weaponModelSlot:set( slot )
			restored = true
		end

		if menuSlot and menuSlotModel:get() ~= menuSlot then
			menuSlotModel:set( menuSlot )
			restored = true
		end

		if restored then
			CoD.WeaponOptionsUtility.UpdateWeaponOptionLists( element, controller )
		end
	end

	Wrapped[wrapper] = true
	return wrapper
end

--[[
	Our Mastercrafts (the support fastfile's custom_mastercrafts.csv; the client adds them to the weapons' variant lists)
	are always shown and kept in classes: the game hides a variant whose loot isn't owned and resets a class's to the
	base weapon. Ours are known by their name (column 1, a localize key) as the menus show it.
]]
local MASTERCRAFT_TABLE = "gamedata/shield/custom_mastercrafts.csv"
-- variants a weapon of ours has in its own lists (the Sentinel Artifact's, build_sentinel_mc.py): weapon, name key
local VARIANTS_TABLE = "gamedata/shield/shield_variants.csv"
local MastercraftNames = nil

local function ReadNames( table )
	local rows = tonumber( Engine[@"gettablerowcount"]( table ) ) or 0
	for row = 0, rows - 1 do
		local key = Engine[@"tablelookupgetcolumnvalueforrow"]( table, row, 1 )
		if key and key ~= "" then
			MastercraftNames[Engine[@"hash_4F9F1239CFD921FE"]( key )] = true
		end
	end
	return rows
end

local function IsShieldMastercraft( variant )
	if not MastercraftNames then
		MastercraftNames = {}
		local rows = ReadNames( MASTERCRAFT_TABLE ) + ReadNames( VARIANTS_TABLE )
		if rows <= 0 then
			MastercraftNames = nil
			return false
		end
	end

	local name = variant and variant[@"displayname"]
	if not name or name == @"hash_0" then
		return false
	end

	return MastercraftNames[Engine[@"hash_4F9F1239CFD921FE"]( name )] == true
end

local function WrapFilterSignatureWeapon( original )
	local wrapper = function ( controller, variant, baseOnly, ownedOnly )
		if not baseOnly then
			local ok, ours = pcall( IsShieldMastercraft, variant )
			if ok and ours then
				return true
			end
		end

		return original( controller, variant, baseOnly, ownedOnly )
	end

	Wrapped[wrapper] = true
	return wrapper
end

--[[
	A variant's "new" mark: the stats keep them per stock weapon (the DDL's weapons), so a weapon of ours has no entry.
	The game's check guards that, its clear (on hovering a variant, BreadcrumbUtility.SetSignatureWeaponAsOld) indexed
	nil: UI Error 80454 on every hover until a fatal one.
]]
local function SignatureMark( menu, weaponName, index )
	local buffer = CoD.BaseUtility.GetMenuStorageClientBuffer( menu )
	local weapons = buffer and buffer[@"hash_6326A574B8674519"]
	local weapon = weapons and weapons[weaponName]
	local marks = weapon and weapon[@"hash_5D8E0E10A5664D5C"]
	return marks and marks[index]
end

local function WrapClearSignature( original )
	local wrapper = function ( menu, controller, weaponName, index )
		local ok, mark = pcall( SignatureMark, menu, weaponName, index )
		if not ok or not mark then
			return false
		end

		return original( menu, controller, weaponName, index )
	end

	Wrapped[wrapper] = true
	return wrapper
end

--[[
	The variants row (CoD.WeaponVariantListWidget's SignatureWeaponList: one row of 5, the stock Mastercrafts never had
	more) with more: the PC scroll bar and an "x/N" counter as the stock lists have them, and the mouse wheel moving
	along it (the wheel is up / down navigation, nothing in a one-row list).
]]
local function ScrollableVariantRow( list, menu, controller )
	if list.__shieldScroll then
		return
	end
	list.__shieldScroll = true

	pcall( require, "ui/uieditor/widgets/pc/pc_gridhorizontalscrollbar" )
	pcall( require, "ui/uieditor/widgets/scrollbars/horizontalcounter" )
	if CoD.PC_GridHorizontalScrollbar and list.setHorizontalScrollbar then
		list:setHorizontalScrollbar( CoD.PC_GridHorizontalScrollbar )
	end
	if CoD.horizontalCounter and list.setHorizontalCounter then
		list:setHorizontalCounter( CoD.horizontalCounter )
	end

	-- the view moves, not the focus (as GridAndListUtility.SetGridScrolling, the armory's): moving the focus fought the mouse
	CoD.Menu.AddButtonCallbackFunction( menu, list, controller, Enum[@"luibutton"][@"lui_key_pckey_mwheeldown"], "MWHEELDOWN", function ( element )
		if not list.m_disableNavigation then
			return list:scrollRight()
		end
	end )
	CoD.Menu.AddButtonCallbackFunction( menu, list, controller, Enum[@"luibutton"][@"lui_key_pckey_mwheelup"], "MWHEELUP", function ( element )
		if not list.m_disableNavigation then
			return list:scrollLeft()
		end
	end )
end

local function WrapVariantListWidget( original )
	local wrapper = function ( menu, controller, ... )
		local self = original( menu, controller, ... )
		if self and self.SignatureWeaponList then
			pcall( ScrollableVariantRow, self.SignatureWeaponList, menu, controller )
		end
		return self
	end

	Wrapped[wrapper] = true
	return wrapper
end

--[[
	Our variants' own text in the variants row: the game names every Mastercraft "<weapon> Mastercraft" (tile and
	title), puts its variant name over the title and the stock kill tiers line under it (GetSignatureWeaponsListInternal).
	shield_variants.csv's columns 3 and 4 give ours the line over the title and the description; the tile and title
	their variant name. All localize keys: the widgets localize them.
]]
local VariantText = nil

local function ShieldVariantText()
	if VariantText then
		return VariantText
	end

	local text = {}
	local rows = tonumber( Engine[@"gettablerowcount"]( VARIANTS_TABLE ) ) or 0
	for row = 0, rows - 1 do
		local key = Engine[@"tablelookupgetcolumnvalueforrow"]( VARIANTS_TABLE, row, 1 )
		local from = Engine[@"tablelookupgetcolumnvalueforrow"]( VARIANTS_TABLE, row, 2 )
		local desc = Engine[@"tablelookupgetcolumnvalueforrow"]( VARIANTS_TABLE, row, 3 )
		if key and key ~= "" and key ~= "STRING" and from and from ~= "" and desc and desc ~= "" then
			text[Engine[@"hash_4F9F1239CFD921FE"]( key )] = { name = key, from = from, desc = desc }
		end
	end
	if rows > 0 then
		VariantText = text
	end
	return text
end

local function OurVariantText( list )
	local text = ShieldVariantText()
	for _, entry in ipairs( list ) do
		local item = entry.models
		local name = item and item.isMastercraft and item.signatureVariantName
		local ours = name and text[Engine[@"hash_4F9F1239CFD921FE"]( name )]
		if ours then
			item.displayName = Engine[@"hash_4F9F1239CFD921FE"]( ours.name )
			item.name = item.displayName
			item.signatureVariantName = ours.from
			item.description = ours.desc
		end
	end
end

local function WrapSignatureList( original )
	local wrapper = function ( ... )
		local list = original( ... )
		if type( list ) == "table" then
			pcall( OurVariantText, list )
		end
		return list
	end

	Wrapped[wrapper] = true
	return wrapper
end

-- wraps each function once; a utility the game reloads gets wrapped again
InstallCamoKeep = function()
	local signatures = CoD.CACUtility
	if signatures and signatures.GetSignatureWeaponsListInternal and not IsWrapped( signatures.GetSignatureWeaponsListInternal ) then
		signatures.GetSignatureWeaponsListInternal = WrapSignatureList( signatures.GetSignatureWeaponsListInternal )
	end

	local variantRow = CoD.WeaponVariantListWidget
	if variantRow and variantRow.new and not IsWrapped( variantRow.new ) then
		variantRow.new = WrapVariantListWidget( variantRow.new )
	end

	local crumbs = CoD.BreadcrumbUtility
	if crumbs and crumbs.ClearSignatureWeaponItemAsOld and not IsWrapped( crumbs.ClearSignatureWeaponItemAsOld ) then
		crumbs.ClearSignatureWeaponItemAsOld = WrapClearSignature( crumbs.ClearSignatureWeaponItemAsOld )
	end

	local cac = CoD.CACUtility

	if cac and cac.FilterSignatureWeapon and not IsWrapped( cac.FilterSignatureWeapon ) then
		cac.FilterSignatureWeapon = WrapFilterSignatureWeapon( cac.FilterSignatureWeapon )
	end

	local options = CoD.WeaponOptionsUtility

	if options then
		if options.GetWeaponOptionsTableForCategory and not IsWrapped( options.GetWeaponOptionsTableForCategory ) then
			options.GetWeaponOptionsTableForCategory = WrapOptionsTable( options.GetWeaponOptionsTableForCategory )
		end

		if options.ClearWeaponOptions and not IsWrapped( options.ClearWeaponOptions ) then
			options.ClearWeaponOptions = WrapClearOptions( options.ClearWeaponOptions )
		end
	end

	for _, utility in ipairs( { CoD.ZMLoadoutUtility or false, CoD.WZUtility or false } ) do
		if utility and utility.SetWeaponOptionForVariant and utility.GetVariantSlot and not IsWrapped( utility.SetWeaponOptionForVariant ) then
			utility.SetWeaponOptionForVariant = WrapVariantCamo( utility.SetWeaponOptionForVariant, utility )
		end
	end

	-- the Blackout armory lists (and shows a group for) only the weapons named in WZPersonalizeWeaponNames: ours added
	local wz = CoD.WZUtility
	if wz and type( wz.WZPersonalizeWeaponNames ) == "table" then
		for _, name in ipairs( WZ_ARMORY_WEAPONS ) do
			local have = false
			for _, listed in pairs( wz.WZPersonalizeWeaponNames ) do
				if listed == name then
					have = true
					break
				end
			end
			if not have then
				table.insert( wz.WZPersonalizeWeaponNames, name )
			end
		end
	end
end

InstallCamoKeep()

CoD.MasterCraftReload = function()
	CoD.CACUtility.OpenWeaponPersonalizationOverlay = function ( f266_arg0, f266_arg1, f266_arg2, f266_arg3, f266_arg4, f266_arg5 )
		local f266_local0 = "WeaponPersonalization"
		--if CoD.SafeGetModelValue( f266_arg4:getModel(), "isMastercraft" ) then
		--	f266_local0 = "WeaponTabbedAccessoriesSelect"
		--end
		CoD.CACUtility.OpenCACOverlay( f266_arg0, f266_arg1, f266_arg2, f266_local0, f266_arg3, f266_arg5 )
	end

	InstallCamoKeep()
end
