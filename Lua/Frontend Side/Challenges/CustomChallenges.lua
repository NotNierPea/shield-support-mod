--[[
		.\hksc.exe ".\Lua\CustomChallenges.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Frontend\CustomChallenges.luac"
]]

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

--[[
	Calling cards of our own: the support fastfile's gamedata/shield/calling_cards.csv (background id, image, name,
	description, mode, map, stat). shield-client (custom_calling_cards.cpp) adds them to the game's backgrounds, so they are
	real calling cards, and keeps them locked until their map's GSC sets their stat (Engine.IsEmblemBackgroundLocked).
	- the zombies challenges (Barracks): a fourth tile, Custom, after Dark Ops, opens the game's challenges page (the
	  Expert's, Challenges_Expert) with a tab of our zombies cards only, the animated ones animated in its tiles; confirm
	  on an unlocked card makes it the player's calling card
	- the calling card picker's zombies cards have ours after the game's
	- the animated ones' widgets are CallingCardWidgets.lua's
]]
local CARD_TABLE = "gamedata/shield/calling_cards.csv"
local CONFIRM = Enum[@"luibutton"][@"lui_key_xba_pscross"]
-- the Custom category's picture: the game's of the achievement zm_orange_secret (core_ui's)
local CATEGORY_IMAGE = @"hash_52E5013FC07F12A5"

local function Log( text )
	Engine[@"printinfo"]( 0, "[shield] calling cards: " .. text .. "\n" )
end

local function Cell( row, column )
	return Engine[@"tablelookupgetcolumnvalueforrow"]( CARD_TABLE, row, column )
end

-- a card's picture: nil when it is no background (an older client, the support fastfile not there)
local function CardImage( id )
	local image = CoD.ChallengesUtility.GetBackgroundByID( id )
	if image == nil or image == "" or image == @"hash_0" then
		return nil
	end

	return image
end

-- the cards of a mode ("zm") that are backgrounds
local function ReadCards( mode )
	local cards = {}
	local rows = tonumber( Engine[@"gettablerowcount"]( CARD_TABLE ) ) or 0

	for row = 0, rows - 1, 1 do
		local id = tonumber( Cell( row, 0 ) )

		if id ~= nil and Cell( row, 4 ) == mode then
			local image = CardImage( id )

			if image ~= nil then
				table.insert( cards, { id = id, image = image } )
			else
				Log( "card " .. id .. " is no background (shield-client without custom_calling_cards?)" )
			end
		end
	end

	return cards
end

-- a text of a card, localized: its localize entry shield/callingcard/<id>/<name | desc> (shield-client's). The game's
-- widgets localize the title again (LocalizeToUpperString), which only takes text the game localized ("localize string
-- not cached" for any other)
local function CardText( id, field )
	return Engine[@"hash_4F9F1239CFD921FE"]( Engine[@"converttoxhash"]( "shield/callingcard/" .. id .. "/" .. field ) )
end

-- a card as the game's challenge cards are (CoD.ChallengesUtility.GetChallengeTable), one tier, no XP
local function CardItem( controller, card )
	local locked = Engine[@"isemblembackgroundlocked"]( controller, card.id ) == true
	local done = locked and 0 or 1

	return {
		models = {
			title = CardText( card.id, "name" ),
			description = CardText( card.id, "desc" ),
			iconId = card.id,
			icon = card.image,
			maxTier = 0,
			currentTier = 0,
			tierStatus = "",
			previousVal = done,
			currentVal = done,
			prevStatPercent = done,
			statPercent = done,
			percentComplete = done,
			statFractionText = Engine[@"hash_4F9F1239CFD921FE"]( @"hash_631CF0F51CCA3A27", done, 1 ),
			xp = 0,
			isLocked = locked,
			isWZ = false,
			trialLocked = false
		},
		properties = {
			isMastery = false,
			isDarkOps = false,
			category = "custom",
			targetVal = 1,
			globalChallenge = false,
			ctChallenge = false,
			isPrestige = false,
			isRank = false
		}
	}
end

local function CardItems( controller, mode )
	local items = {}
	for _, card in ipairs( ReadCards( mode ) ) do
		table.insert( items, CardItem( controller, card ) )
	end
	return items
end

DataSources.ShieldCustomCallingCards = DataSourceHelpers.ListSetup( "ShieldCustomCallingCards", function ( controller )
	local items = CardItems( controller, "zm" )
	if #items > 0 then
		items[1].properties.selectIndex = true
	end
	return items
end, true )

-- the Custom tile's numbers, as the game's categories' (ChallengesZMCategoryStats.<category>)
local function CustomStatsModel( controller, items )
	local unlocked = 0
	for _, item in ipairs( items ) do
		if not item.models.isLocked then
			unlocked = unlocked + 1
		end
	end

	local model = Engine[@"createmodel"]( Engine[@"getmodelforcontroller"]( controller ), "ShieldCustomChallengeStats" )
	model:create( "percentComplete" ):set( #items > 0 and unlocked / #items or 0 )
	model:create( "categoryLocked" ):set( false )
	model:create( "categoryLockedText" ):set( "" )
	return model
end

---------------------------

-- the Custom tile's page: the game's zombies challenges page (LUI.createMenu.Challenges_Expert) with our tab alone, the tab's
-- widget the game's grid of cards (CoD.ChallengesStickerbook) on our cards
local MENU = "Challenges_Expert"
local TAB_SOURCE = "ShieldChallengesTabs"

DataSources[TAB_SOURCE] = DataSourceHelpers.ListSetup( TAB_SOURCE, function ()
	return { {
		models = {
			-- (calling cards)
			name = @"hash_3ED22CCD3920E18B",
			tabWidget = "CoD.ShieldChallengesStickerbook",
			tabIcon = "",
			tabCategory = "custom",
			available = true
		},
		properties = {
			tabId = "custom",
			selectIndex = true
		}
	} }
end, true )

-- the picker's model, notified when a card is equipped
local EQUIPPED_MODEL = "hudItems.evalEquippedCard"

-- the picker's marker of the equipped card (CallingCards_CardWidgetInternal's), on the tile's corner
local function AddEquippedMarker( inside, controller )
	local tick = LUI.UIImage.new( 1, 1, -35, 9, 0, 0, -9, 35 )
	tick:setAlpha( 0 )
	tick:setZoom( 4 )
	tick:setImage( RegisterImage( @"uie_ui_menu_cac_equipped_marker_tick" ) )
	inside:addElement( tick )
	inside.EquippedMarkerTick = tick

	local function Update()
		tick:setAlpha( CoD.ChallengesUtility.IsCallingCardEquipped( inside ) and 1 or 0 )
	end
	tick:linkToElementModel( inside, "iconId", true, Update )
	tick:subscribeToModel( Engine[@"getmodelforcontroller"]( controller )[EQUIPPED_MODEL], Update, false )
end

-- the game's tile, its still picture covered by the game's card frame: an animated card's widget, under the lock's overlay
local function NewTile( menu, controller, ... )
	local self = CoD.Challenges_CallingCardWidget.new( menu, controller, ... )
	local inside = self.NoiseTiledBacking
	local card = CoD.CallingCards_FrameWidget.new( menu, controller, 0, 1, 1, -1, 0, 0.71, 2, -2 )
	card:linkToElementModel( inside, nil, false, function ( model )
		card:setModel( model, controller )
	end )
	card:addElementBefore( inside.CardIconLockOverlay )
	inside.ShieldCard = card
	AddEquippedMarker( inside, controller )
	LUI.OverrideFunction_CallOriginalSecond( inside, "close", function ()
		card:close()
		inside.EquippedMarkerTick:close()
	end )
	return self
end

-- the Dark Ops page's category panel (Challenges_CallingCardProfiler_DarkOps): its picture, title and text, under the game's
-- progress bar
local function AddCategoryPanel( profiler )
	local icon = LUI.UIImage.new( 0.5, 0.5, -105, 105, 0, 0, 336, 546 )
	icon:setImage( RegisterImage( CATEGORY_IMAGE ) )
	profiler:addElement( icon )

	local title = LUI.UIText.new( 0, 1, 16, -16, 0, 0, 562, 598 )
	title:setRGB( ColorSet.T8__OFF__WHITE.r, ColorSet.T8__OFF__WHITE.g, ColorSet.T8__OFF__WHITE.b )
	title:setText( "CUSTOM CALLING CARDS" )
	title:setTTF( "ttmussels_regular" )
	title:setLetterSpacing( 4 )
	title:setAlignment( Enum[@"luialignment"][@"lui_alignment_left"] )
	title:setAlignment( Enum[@"luialignment"][@"hash_E821F0ECFF8D1C7"] )
	profiler:addElement( title )

	local description = LUI.UIText.new( 0, 1, 18, -18, 0, 0, 605, 623 )
	description:setRGB( ColorSet.T8__OFF__GRAY.r, ColorSet.T8__OFF__GRAY.g, ColorSet.T8__OFF__GRAY.b )
	description:setText( "These are for client's calling cards only, not related to vanilla's." )
	description:setTTF( "dinnext_regular" )
	description:setLetterSpacing( 1 )
	description:setAlignment( Enum[@"luialignment"][@"lui_alignment_left"] )
	description:setAlignment( Enum[@"luialignment"][@"lui_alignment_top"] )
	profiler:addElement( description )
end

local function NewStickerbook( menu, controller, ... )
	CoD.BaseUtility.InitControllerModelIfNotSet( controller, EQUIPPED_MODEL, 0 )
	local self = CoD.ChallengesStickerbook.new( menu, controller, ... )

	-- no master card: an empty element in its place, the game's code asks for it by name
	self.MasterCallingCardWidget:close()
	self.MasterCallingCardWidget = LUI.UIElement.new()
	self.MasterCallingCardWidget.id = "MasterCallingCardWidget"

	AddCategoryPanel( self.CallingCardProfiler )

	local grid = self.CardGrid
	grid:setWidgetType( CoD.ShieldChallengesTile )
	grid:setDataSource( "ShieldCustomCallingCards" )
	grid:registerEventHandler( "gain_focus", function ( element, event )
		local result = nil
		if element.gainFocus then
			result = element:gainFocus( event )
		elseif element.super.gainFocus then
			result = element.super:gainFocus( event )
		end
		CoD.Menu.UpdateButtonShownState( element, menu, controller, CONFIRM )
		return result
	end )
	-- an unlocked card becomes the calling card (the picker's way)
	menu:AddButtonCallbackFunction( grid, controller, CONFIRM, "ui_confirm", function ( element, menu, controller, model )
		if not CoD.ModelUtility.IsSelfModelValueTrue( element, controller, "isLocked" ) then
			CallingCards_SetPlayerBackground( menu, element, controller )
			ForceNotifyModel( controller, EQUIPPED_MODEL )
			PlaySoundSetSound( self, "action" )
			menu.shieldBackgroundSet = true
			return true
		end
	end, function ( element, menu, controller )
		if not CoD.ModelUtility.IsSelfModelValueTrue( element, controller, "isLocked" ) then
			CoD.Menu.SetButtonLabel( menu, CONFIRM, @"menu/select", nil, "ui_confirm" )
			return true
		end
		return false
	end, false )

	return self
end

-- true when the menu's files are read
local function HookMenu()
	local create = LUI.createMenu[MENU]
	if not create or not CoD.ChallengesStickerbook or not CoD.Challenges_CallingCardWidget or not CoD.CallingCards_FrameWidget then
		return false
	end
	if create == CoD.ShieldChallengesCreate then
		return true
	end

	CoD.ShieldChallengesTile = InheritFrom( CoD.Challenges_CallingCardWidget )
	CoD.ShieldChallengesTile.new = NewTile
	CoD.ShieldChallengesStickerbook = InheritFrom( CoD.ChallengesStickerbook )
	CoD.ShieldChallengesStickerbook.new = NewStickerbook

	CoD.ShieldChallengesCreate = function ( controller, userData )
		local custom = type( userData ) == "table" and userData.shieldCustom
		-- (the tab sets the category the other pages open on)
		local model = custom and Engine[@"getglobalmodel"]().challengeCategory
		local category = model and model:get()

		local self = create( controller, userData )
		if not self or not custom then
			return self
		end

		self.FETabBar.Tabs.grid:setDataSource( TAB_SOURCE )
		self.MenuFrame.CommonHeader.subtitle.StageTitle:setText( "CUSTOM" )

		LUI.OverrideFunction_CallOriginalFirst( self, "close", function ( element )
			if category ~= nil then
				SetGlobalModelValue( "challengeCategory", category )
			end
			-- a calling card set here goes to the profile when leaving (CallingCards_GoBack's way)
			if element.shieldBackgroundSet then
				if not IsLive() then
					Engine[@"commitprofilechanges"]( controller )
				else
					CoD.CraftUtility.UploadPublicProfile( nil, controller )
				end
			end
		end )

		return self
	end
	LUI.createMenu[MENU] = CoD.ShieldChallengesCreate

	return true
end

local function OpenPage( self, controller )
	-- (read with the Expert tab's own page otherwise)
	if not HookMenu() then
		require( "ui/uieditor/menus/challenges/challenges_expert" )
		require( "ui/uieditor/widgets/challenges/challengesstickerbook" )
	end
	if not HookMenu() then
		Log( "the Custom page can't open: the challenges page isn't there" )
		return
	end

	PlaySoundAlias( "uin_toggle_generic" )
	OpenOverlay( self, MENU, controller, {
		shieldCustom = true
	} )
end

---------------------------

-- the zombies challenges' summary (Toolkit, Expert, Dark Ops tiles, 363 wide 44 apart, a 1175 wide list): Custom after
-- Dark Ops, the same size and gap, the list made wider for it (a tile draws 364 wide in zombies whatever its slot: its
-- backing is -0.41 to 1.41 of the 200 wide inside)
local TILE_WIDTH = 363
local TILE_SPACING = 44

local function AddCustomTile( self, menu, controller )
	if self.Custom or not self.DarkOps or not CoD.ChallengesSummaryCategory then
		return
	end

	local items = CardItems( controller, "zm" )
	if #items == 0 then
		return
	end

	local row = 4 * TILE_WIDTH + 3 * TILE_SPACING
	local x = 3 * ( TILE_WIDTH + TILE_SPACING )
	self:setLeftRight( 0.5, 0.5, -row / 2, row / 2 )

	local Custom = CoD.ChallengesSummaryCategory.new( menu, controller, 0, 0, x, x + TILE_WIDTH, 0.5, 0.5, -112.5, 112.5 )
	Custom.SummaryCategory.Icon:setImage( RegisterImage( CATEGORY_IMAGE ) )
	Custom.SummaryCategory.Name:setText( "CUSTOM" )
	Custom:setModel( CustomStatsModel( controller, items ), controller )
	Custom:registerEventHandler( "gain_focus", function ( element, event )
		local result = nil
		if element.gainFocus then
			result = element:gainFocus( event )
		elseif element.super.gainFocus then
			result = element.super:gainFocus( event )
		end
		CoD.Menu.UpdateButtonShownState( element, menu, controller, CONFIRM )
		return result
	end )
	menu:AddButtonCallbackFunction( Custom, controller, CONFIRM, "ui_confirm", function ( element, menu, controller, model )
		OpenPage( self, controller )
		return true
	end, function ( element, menu, controller )
		CoD.Menu.SetButtonLabel( menu, CONFIRM, @"menu/select", nil, "ui_confirm" )
		return true
	end, false )
	self:addElement( Custom )
	self.Custom = Custom
	Custom.id = "Custom"
	self:setLayoutCached( false )

	LUI.OverrideFunction_CallOriginalSecond( self, "close", function ( element )
		element.Custom:close()
	end )
end

local function HookSummary()
	local class = CoD.ChallengesSummaryCategoryList_ZM
	if not class or class.shieldCustom then
		return
	end

	class.shieldCustom = true
	local GameNew = class.new
	class.new = function ( menu, controller, ... )
		local self = GameNew( menu, controller, ... )
		AddCustomTile( self, menu, controller )
		return self
	end

	Log( "zombies challenges hooked" )
end

-- the calling card picker's zombies cards (DataSources.CallingCardsSorted, category "zm"): ours after the game's
local function HookPicker()
	local utility = CoD.ChallengesUtility
	if not utility or utility.shieldCustomCards or not utility.GetChallengeCardsForSessionMode then
		return
	end

	utility.shieldCustomCards = true
	local GameCards = utility.GetChallengeCardsForSessionMode
	utility.GetChallengeCardsForSessionMode = function ( controller, mode, modeName, sorted )
		local list = GameCards( controller, mode, modeName, sorted )

		if mode == Enum[@"emodes"][@"mode_zombies"] and list then
			for _, item in ipairs( CardItems( controller, "zm" ) ) do
				table.insert( list, item )
			end
		end

		return list
	end
end

local function Install()
	HookSummary()
	HookPicker()
	HookMenu()
end

if CoD.isFrontend then
	Install()

	-- the challenges' files are read when a menu needs them (the summary list by its parent widget): hooked as soon as
	-- they are
	if not CoD.ShieldCustomChallengesRequire then
		CoD.ShieldCustomChallengesRequire = true
		local GameRequire = require
		require = function ( ... )
			local result = GameRequire( ... )
			Install()
			return result
		end
	end
end
