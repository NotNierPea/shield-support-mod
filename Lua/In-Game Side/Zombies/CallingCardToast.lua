--[[
		.\hksc.exe ".\Lua\CallingCardToast.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Game\CallingCardToast.luac"
]]

---------------------------

if CoD.isFrontend then
	return
end

CoD.ShieldInitLuaFile()

---------------------------

--[[
	A calling card of ours earned in a match (shield-client's custom_calling_cards.cpp; a map's GSC sends
	`player luinotifyevent(#"shield_calling_card", 1, <background id>)`): the game's challenge
	toast, as when a challenge gives a calling card (CoD.NotificationUtility, "Challenges"): the card's name and
	description, the Custom challenges' icon, the card as its reward. A card had before the match has none. With the HUD hidden (an outro) or the match over, where the game shows no
	notifications, it's on the UI root instead.
]]
local NOTIFY = @"shield_calling_card"
local CARD_TABLE = "gamedata/shield/calling_cards.csv"

-- the root's toast: its time, the reward's under it, and how far it is from the top
local TOAST_MS = 2000
local CLOSE_MS = 6500
local TOAST_TOP = 45

-- the cards there were already as the match started, by id
local had = {}

local function Log( text )
	Engine[@"printinfo"]( 0, "[shield] calling card toast: " .. text .. "\n" )
end

-- a text of a card, localized: its localize entry shield/callingcard/<id>/<name | desc> (shield-client's)
local function CardText( id, field )
	return Engine[@"hash_4F9F1239CFD921FE"]( Engine[@"converttoxhash"]( "shield/callingcard/" .. id .. "/" .. field ) )
end

local function CardImage( id )
	if CoD.ChallengesUtility and CoD.ChallengesUtility.GetBackgroundByID then
		return CoD.ChallengesUtility.GetBackgroundByID( id )
	end
	return Engine[@"tablelookup"]( CoD.backgroundsTable or @"gamedata/emblems/backgrounds.csv", 3, 1, id )
end

local function ReadCards( controller )
	had = {}
	for row = 0, ( tonumber( Engine[@"gettablerowcount"]( CARD_TABLE ) ) or 0 ) - 1, 1 do
		local id = tonumber( Engine[@"tablelookupgetcolumnvalueforrow"]( CARD_TABLE, row, 0 ) )
		if id ~= nil then
			had[id] = Engine[@"isemblembackgroundlocked"]( controller, id ) == false
		end
	end
end

local function IsBitSet( controller, bit )
	return Engine[@"isvisibilitybitset"]( controller, Enum[@"uivisibilitybit"][bit] )
end

-- the game's widgets for the notification (AddNotification's), on the UI root
local function ShowOnRoot( queue, notification )
	local controller = queue.controller
	local menu = queue.menu
	local root = LUI.roots and LUI.roots["UIRoot" .. controller]
	if not root or not CoD.NotificationRewardQueue then
		return false
	end

	local host = LUI.UIElement.new( 0, 1, 0, 0, 0, 1, 0, 0 )
	host.id = "ShieldCardToast"
	host.controller = controller
	host.menu = menu
	host.NotificationRewardQueue = CoD.NotificationRewardQueue.new( menu, controller, 1, 1, -894, -30, 0, 0, 213, 510 )
	host:addElement( host.NotificationRewardQueue )

	local model = Engine[@"createmodel"]( Engine[@"getmodelforcontroller"]( controller ), "ShieldCardToast" )
	local widget = CoD.NotificationUtility.CreateNotification.Challenges( host, notification, model )
	local width = widget.__defaultWidth
	widget:setLeftRight( 0.5, 0.5, -width / 2, width / 2 )
	widget:setTopBottom( 0, 0, TOAST_TOP, TOAST_TOP + widget.__defaultHeight )
	widget:setModel( model, controller )
	host:addElement( widget )
	root:addElement( host )
	menu:sendInitializationEvents( controller, widget )

	host:addElement( LUI.UITimer.newElementTimer( TOAST_MS, true, function ()
		if widget:hasClip( "TimeUp" ) then
			widget:playClip( "TimeUp" )
		else
			widget:beginAnimation( 500 )
			widget:setAlpha( 0 )
		end
	end ) )
	host:addElement( LUI.UITimer.newElementTimer( CLOSE_MS, true, function ()
		widget:close()
		host.NotificationRewardQueue:close()
		host:close()
	end ) )

	return true
end

local function ShowCardToast( widget, id )
	local image = CardImage( id )
	if image == nil or image == @"hash_0" then
		Log( "card " .. tostring( id ) .. " is no background" )
		return
	end

	-- (GetChallengeRewardInfo's fields: one tier, done, the card in the reward queue as a challenge's)
	local notification = {
		type = "Challenges",
		rewardInfo = {
			titleText = CardText( id, "name" ),
			subtitleText = CardText( id, "desc" ),
			-- (the Custom category's, CustomChallenges.lua)
			icon = @"hash_52E5013FC07F12A5",
			currentTier = 0,
			maxTier = 0,
			emblemInfo = {
				displayString = Engine[@"localize"]( @"hash_65D0D4D46178F2C8" ),
				image = image
			}
		}
	}

	if IsBitSet( widget.controller, @"bit_game_ended" ) or not IsBitSet( widget.controller, @"bit_hud_visible" ) then
		local ok, shown = pcall( ShowOnRoot, widget, notification )
		Log( "card " .. tostring( id ) .. " on the root: " .. tostring( shown ) )
		if ok and shown then
			return
		end
	end

	CoD.NotificationUtility.AddNotification( widget, notification )
	Log( "card " .. tostring( id ) )
end

local function HookNotifications()
	local utility = CoD.NotificationUtility
	if not utility or utility.shieldCardToast or not utility.InitNotifications then
		return
	end

	utility.shieldCardToast = true
	local GameInit = utility.InitNotifications
	utility.InitNotifications = function ( self, controller, menu, ... )
		GameInit( self, controller, menu, ... )
		pcall( ReadCards, controller )

		self:subscribeToGlobalModel( controller, "PerController", "scriptNotify", function ( model )
			if Engine[@"getmodelvalue"]( model ) == NOTIFY then
				local data = CoD.GetScriptNotifyData( model )
				local id = data and data[1]
				if id ~= nil and not had[id] then
					had[id] = true
					ShowCardToast( self, id )
				end
			end
		end )
	end
end

HookNotifications()

-- the notifications' file may be read after this one: hooked once it is
if not CoD.ShieldCardToastRequire then
	CoD.ShieldCardToastRequire = true
	local GameRequire = require
	require = function ( ... )
		local result = GameRequire( ... )
		HookNotifications()
		return result
	end
end
