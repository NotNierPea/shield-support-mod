--[[
		.\hksc.exe ".\Lua\In-Game Side\Characters\SpecialistCategories.lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Game\SpecialistCategories.luac"
]]

---------------------------

if CoD.isFrontend or not LUI or not LUI.createMenu or Engine[@"currentsessionmode"]() ~= Enum[@"emodes"][@"mode_multiplayer"] then
	return
end

--[[
	Multiplayer's specialist selects in a match, by category as the frontend's character menus (CharacterCategories.lua):
	Multiplayer | Zombies | Blackout | Custom over the lists of the PositionDraftCharacters data source
	- the draft (PositionDraft_CharacterList): Q / E and the bumpers
	- the pause menu's tab (StartMenu_ChangeSpecialist): the mouse and the triggers, Q / E and the bumpers are its own tabs'
	- the mid-match one (ChooseSpecialistMidMatch): Q / E and the bumpers
	A list is filtered (its list filter), its models stay the data source's: the game updates them by their place in it
	(UpdatePositionDraftCharacters). It opens on the current specialist's category.
]]

local ZOMBIES = Enum[@"emodes"][@"mode_zombies"]
local MULTIPLAYER = Enum[@"emodes"][@"mode_multiplayer"]
local WARZONE = Enum[@"emodes"][@"mode_warzone"]
-- (the client's number for custom)
local CUSTOM = 2

local ORDER = { MULTIPLAYER, ZOMBIES, WARZONE, CUSTOM }

local NAMES = {
	[MULTIPLAYER] = @"menu/multiplayer",
	[ZOMBIES] = @"menu/zombies",
	[WARZONE] = @"menu/warzone",
	[CUSTOM] = @"shield/character_category_custom"
}

-- the game's multiplayer roles (an older client without CharacterCategory: those after are ours)
local STOCK_ROLES = 17

local TAB_SOURCE = "ShieldSpecialistCategories"

-- the tab bar's size (Common_Tabbar_Center), its tabs (DirectorSelectTextTab) 17 to 51 from its top, 234 wide, 3 apart
local HEIGHT = 61
local TAB_CENTER = 34
local TAB_WIDTH = 234
local TAB_SPACING = 3

local function Log( text )
	Engine[@"printinfo"]( 0, "[shield] specialist categories: " .. text .. "\n" )
end

local function Category( index )
	if index == nil then
		return MULTIPLAYER
	end
	if ShieldFuncs ~= nil and ShieldFuncs.CharacterCategory ~= nil then
		return ShieldFuncs.CharacterCategory( MULTIPLAYER, index ) or MULTIPLAYER
	end
	return index >= STOCK_ROLES and CUSTOM or MULTIPLAYER
end

-- the categories there are characters of, in order (inDraft: only those the draft takes, PositionDraftCharactersPostLoad's filter)
local function UsedCategories( inDraft )
	local used = {}
	for _, hero in ipairs( Engine[@"getherolist"]( MULTIPLAYER ) or {} ) do
		if hero.bodyIndex then
			local bundle = inDraft and Engine[@"getpositionrolebundleinfo"]( MULTIPLAYER, hero.bodyIndex )
			if not inDraft or ( bundle and bundle[@"hash_3D3C54AD4040DDBE"] == 1 ) then
				used[Category( hero.bodyIndex )] = true
			end
		end
	end
	local list = {}
	for _, category in ipairs( ORDER ) do
		if used[category] then
			table.insert( list, category )
		end
	end
	return list
end

-- the current specialist's category, else the first there is
local function StartCategory( controller, used )
	local index = CoD.SafeGetModelValue( Engine[@"getmodelforcontroller"]( controller ), "PositionEditLoadout.SelectedCharacterIndex" )
	local wanted = Category( index )
	for _, category in ipairs( used ) do
		if category == wanted then
			return wanted
		end
	end
	return used[1]
end

local function MakeTabSource()
	if DataSources[TAB_SOURCE] then
		return
	end
	DataSources[TAB_SOURCE] = DataSourceHelpers.ListSetup( TAB_SOURCE, function ( controller, list )
		local items = {}
		for _, category in ipairs( list.shieldCategories or {} ) do
			table.insert( items, {
				models = {
					name = NAMES[category],
					category = category
				},
				properties = {
					selectIndex = category == list.shieldStartCategory
				}
			} )
		end
		return items
	end )
end

-- the list emptied and filled again with the category's characters, its first one active (focused when the list was)
local function RefreshList( list )
	local focused = false
	pcall( function ()
		focused = list.activeWidget ~= nil and list.activeWidget:isInFocus()
	end )
	list:clearLayout()
	list:clearSavedActiveIndex()
	list:updateDataSource()
	pcall( function ()
		list:getFirstSelectableItem( true )
		if focused then
			list:giveFocusToActiveWidget()
		end
	end )
end

-- the tab bar, its tabs changed by the triggers instead of the bumpers when asked (its makers add the bumpers)
local function NewTabs( menu, controller, triggers, ... )
	local utility = CoD.GridAndListUtility
	local bumpers = utility.AddBumperNavigation
	if triggers then
		utility.AddBumperNavigation = function ( navMenu, grid, navController )
			-- (no keys: theirs are the other tabs')
			grid.__gridKeyboardNavDisabled = true
			utility.AddTriggerNavigation( navMenu, grid, navController )
		end
	end
	local ok, tabs = pcall( CoD.Common_Tabbar_Center.new, menu, controller, ... )
	utility.AddBumperNavigation = bumpers
	if not ok then
		error( tabs )
	end
	if triggers then
		-- the bumpers' prompts
		tabs.LB:setAlpha( 0 )
		tabs.RB:setAlpha( 0 )
	end
	return tabs
end

-- the game's tab made narrower: what it keeps at its right edge is placed from its left one, by some of its clips as well
local function NarrowTab( width )
	local class = InheritFrom( CoD.DirectorSelectTextTab )
	class.__defaultWidth = width
	class.__defaultHeight = CoD.DirectorSelectTextTab.__defaultHeight
	class.new = function ( ... )
		local self = CoD.DirectorSelectTextTab.new( ... )
		-- (the grid sizes its columns by the tab's own)
		self.__defaultWidth = width
		for _, element in pairs( { self.TabEndRight, self.newIcon } ) do
			local setLeftRight = element.setLeftRight
			element.setLeftRight = function ( edge, leftAnchor, rightAnchor, left, right )
				-- (some of the clips place it from the right edge)
				local offset = leftAnchor == 0 and width - TAB_WIDTH or 0
				return setLeftRight( edge, leftAnchor, rightAnchor, left + offset, right + offset )
			end
		end
		if self.TabEndRight then
			self.TabEndRight:setLeftRight( 0, 0, 217, 225 )
		end
		if self.newIcon then
			self.newIcon:setLeftRight( 0, 0, 203, 221 )
		end
		-- the names need the tab's whole width
		for _, element in pairs( { self.TabTitle, self.TabTitleFocus } ) do
			local setLeftRight = element.setLeftRight
			setLeftRight( element, 0, 1, 2, -2 )
			element.setLeftRight = function ( edge )
				return setLeftRight( edge, 0, 1, 2, -2 )
			end
		end
		return self
	end
	return class
end

-- half the width of the tabs together
local function HalfWidth( count, place )
	return count * ( ( place.tabWidth or TAB_WIDTH ) + TAB_SPACING ) / 2
end

-- a dark strip behind the tabs, a thin line on its edges: their names are dim, over the match nothing of them was seen
local function AddBacking( self, count, place )
	local scale = place.scale or 1
	local half = HalfWidth( count, place ) * scale + 8
	-- (the bar scales around its middle)
	local y = place.top + HEIGHT / 2 + ( TAB_CENTER - HEIGHT / 2 ) * scale
	local halfHeight = 21 * scale + 1
	local left, right = place.centerX - half, place.centerX + half

	local function Box( name, top, bottom, color, alpha )
		local box = LUI.UIImage.new( 0.5, 0.5, left, right, place.topAnchor, place.topAnchor, top, bottom )
		box:setRGB( color, color, color )
		box:setAlpha( alpha )
		self:addElement( box )
		self["ShieldCategoryBacking" .. name] = box
	end

	Box( "", y - halfHeight, y + halfHeight, 0, 0.75 )
	Box( "Top", y - halfHeight - 1, y - halfHeight, 1, 0.15 )
	Box( "Bottom", y + halfHeight, y + halfHeight + 1, 1, 0.15 )
end

--[[
	place: centerX, top (from its anchor topAnchor) and scale of the tab bar, tabWidth, triggers, inDraft, and layout( self, list ):
	what moves to make room for it
]]
local function AddTabs( self, menu, controller, place )
	local list = self.Characters
	if not list or self.ShieldCategoryTabs or not CoD.Common_Tabbar_Center or IsCodCaster( controller ) then
		return
	end
	local used = UsedCategories( place.inDraft )
	if #used < 2 then
		return
	end
	MakeTabSource()

	local current = StartCategory( controller, used )

	local gameFilter = list.filter
	list.filter = function ( model )
		if gameFilter and not gameFilter( model ) then
			return false
		end
		local index = model.characterIndex and model.characterIndex:get()
		return Category( index ) == current
	end

	AddBacking( self, #used, place )

	-- (as wide as its tabs: the mouse doesn't reach what's out of its parents' boxes)
	local halfWidth = HalfWidth( #used, place )
	local tabs = NewTabs( menu, controller, place.triggers, 0.5, 0.5, place.centerX - halfWidth, place.centerX + halfWidth,
		place.topAnchor, place.topAnchor, place.top, place.top + HEIGHT )
	if place.scale then
		tabs:setScale( place.scale, place.scale )
	end
	if place.tabWidth then
		tabs.Tabs.grid:setWidgetType( NarrowTab( place.tabWidth ) )
	end
	tabs.Tabs.grid.shieldCategories = used
	tabs.Tabs.grid.shieldStartCategory = current
	tabs.Tabs.grid:setHorizontalCount( #used )
	tabs.Tabs.grid:setDataSource( TAB_SOURCE )
	self:addElement( tabs )
	-- (the menu finds what takes the focus as parent[id])
	tabs.id = "ShieldCategoryTabs"
	self.ShieldCategoryTabs = tabs

	for _, element in ipairs( { self, tabs, tabs.Tabs, tabs.Tabs.grid } ) do
		if element.setForceMouseEventDispatch then
			element:setForceMouseEventDispatch( true )
		end
	end

	if place.layout then
		place.layout( self, list )
	end

	-- the list's arrows (DraftArrows.lua) beside it: the tabs are above
	local arrows = list.shieldArrows
	if arrows then
		arrows.up:setLeftRight( 1, 1, 6, 42 )
		arrows.up:setTopBottom( 0, 0, 14, 50 )
		arrows.down:setLeftRight( 1, 1, 6, 42 )
		arrows.down:setTopBottom( 1, 1, -50, -14 )
	end

	tabs:linkToElementModel( tabs.Tabs.grid, "category", true, function ( model )
		local category = model:get()
		if category == nil or category == current then
			return
		end
		current = category
		RefreshList( list )
	end )

	LUI.OverrideFunction_CallOriginalFirst( self, "close", function ()
		tabs:close()
	end )

	-- (filled already: again with the filter)
	if list.prepared then
		list:updateDataSource()
	end
end

local function TryAddTabs( name, self, menu, controller, place )
	local ok, err = pcall( AddTabs, self, menu, controller, place )
	if not ok then
		Log( name .. ": tabs not added: " .. tostring( err ) )
	end
end

---------------------------

-- the draft: the list moves down, the tabs above its middle, narrow enough for a 16:9 screen's right edge. Its widget (389 x 639, in the menu at 422 to 811,
-- -388.5 to 250.5) grows around its middle, so the list stays in place: the tabs and the last row are in it
local DRAFT = {
	inDraft = true,
	topAnchor = 0.5,
	centerX = 0,
	top = -322,
	scale = 0.9,
	tabWidth = 165,
	layout = function ( self, list )
		self:setLeftRight( 0.5, 0.5, 616.5 - 500, 616.5 + 500 )
		self:setTopBottom( 0.5, 0.5, -69 - 410, -69 + 410 )
		list:setTopBottom( 0.5, 0.5, -383 + 66, 372 + 66 )
	end
}

-- the pause menu: between the text over the list and the list, which moves down a little
local PAUSE = {
	triggers = true,
	topAnchor = 0.5,
	centerX = 0,
	top = -310,
	layout = function ( self, list )
		list:setTopBottom( 0.5, 0.5, -301 + 48, 11 + 48 )
		for _, item in pairs( { self.SignatureAbility, self.SignatureEquipment } ) do
			item:setTopBottom( 0.5, 0.5, 45.5 + 22, 160.5 + 22 )
		end
		if self.RestrictedText then
			self.RestrictedText:setTopBottom( 0.5, 0.5, 19.5 + 40, 49.5 + 40 )
		end
	end
}

-- mid-match: the space between its text and its list
local MID_MATCH = {
	topAnchor = 0,
	centerX = 0,
	top = 302
}

local function WrapWidget( name, place )
	local widget = CoD[name]
	if not widget or not widget.new or widget.shieldCategories then
		return
	end
	widget.shieldCategories = true
	local gameNew = widget.new
	widget.new = function ( menu, controller, ... )
		local self = gameNew( menu, controller, ... )
		TryAddTabs( name, self, menu, controller, place )
		return self
	end
	Log( name .. " wrapped" )
end

local function WrapMenu( name, place )
	local class = CoD[name]
	local create = LUI.createMenu[name]
	if not class or not create or class.shieldCategories then
		return
	end
	class.shieldCategories = true
	LUI.createMenu[name] = function ( controller, ... )
		local self = create( controller, ... )
		if self then
			TryAddTabs( name, self, self, controller, place )
		end
		return self
	end
	Log( name .. " wrapped" )
end

local function Wrap()
	if ( CoD.PositionDraft_CharacterList or CoD.StartMenu_ChangeSpecialist or CoD.ChooseSpecialistMidMatch ) and not CoD.Common_Tabbar_Center
		and not CoD.ShieldSpecialistTabsRequired then
		-- (core_ui's, which multiplayer's menus don't all read)
		CoD.ShieldSpecialistTabsRequired = true
		require( "ui/uieditor/widgets/common/common_tabbar_center" )
	end
	WrapWidget( "PositionDraft_CharacterList", DRAFT )
	WrapWidget( "StartMenu_ChangeSpecialist", PAUSE )
	WrapMenu( "ChooseSpecialistMidMatch", MID_MATCH )
end

-- the menus' files are read later in the match's load: wrapped as each is there
if not CoD.ShieldSpecialistCategoriesRequire then
	CoD.ShieldSpecialistCategoriesRequire = true
	local GameRequire = require
	require = function ( ... )
		local result = GameRequire( ... )
		local ok, err = pcall( Wrap )
		if not ok then
			Log( "not wrapped: " .. tostring( err ) )
		end
		return result
	end
end

pcall( Wrap )
