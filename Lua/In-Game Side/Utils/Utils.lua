--[[
		.\hksc.exe ".\Lua\Utils.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\Game\Utils.luac"
]]

---------------------------

CoD.ShieldInitLuaFile = function()
	if CoD.isFrontend then
		return
	end

	require( "lua/shared/luareadonlytables" )
	require( "lua/shared/lobbydata" )
	require( "x64:5127dca51df8f7c7" )
	require( "x64:785d6d26960f9bae" )
	require( "x64:675e553bec904d39" )

	require( "ui/utility/overlayutility" )

	require( "ui/uieditor/widgets/backgroundframes/menuframeingame" )
	require( "ui/uieditor/widgets/startmenu/options/startmenuoptionsbackground" )
	require( "x64:36374709588b8a15" )
	require( "ui/uieditor/widgets/director/directorquitbuttoncontainer" )
	require( "ui/uieditor/widgets/hud/console/consoleentrycontainer" )

	require( "ui/uieditor/widgets/hud/centerconsole/centerconsoleentrycontainer" )

	require( "x64:4c50f23ab4600782" )
	require( "x64:1ee862a5c760e804" )
	require( "ui/uieditor/widgets/lobby/common/fe_listsubheaderpanel" )

	require( "ui/uieditor/widgets/chat/ingame/ingamechatclient" )
	require( "ui/uieditor/widgets/chat/chatclientchatentryscrollviewcontainer" )
	require( "ui/uieditor/widgets/chat/chatclientchatentrystaticview" )
	require( "ui/uieditor/widgets/chat/chatclientfilterbutton" )
	require( "ui/uieditor/widgets/chat/chatclientinputtextbox" )
	require( "ui/uieditor/widgets/emptyfocusable" )

	require( "ui/uieditor/widgets/border" )
	require( "x64:234a25dc398a559c" )

	require( "x64:55814753ce54450b" )

	require( "ui/uieditor/widgets/loadinganimation/animationloadingwidget" )
end

CoD.ShieldInitLuaFile()

---------------------------

CoD.Shield = {}

---------------------------

--[[
	The client calls these by name when it has news for the menus (LuaScopedEvent of party.cpp, join_events.cpp,
	master.cpp and others), in a match too: a party that changes, a player who joins or switches teams. Only the menus
	of the frontend define them, and a call of one that is not there is "Attempt to call a nil value" with no stack,
	a UI error 74046 on the screen. In a match they only go to the log; a file that handles one (ChatUpdate, Chat.lua)
	puts its own in their place.
]]
local ShieldMenuEvents = {
	"ChatUpdate",
	"CheckServerStatus",
	"DownloadedModCallback",
	"ModManagerCatalogs",
	"ModManagerModListUpdate",
	"ModManagerModTestTable",
	"ModManagerPictureReady",
	"ModManagerPrecentUpdate",
	"ModManagerReleases",
	"ModManagerToastUpdate",
	"MusicManagerListUpdate",
	"OnCookbookUpdate",
	"OnPartyListReceived",
	"OnServerLobbyListReceived",
	"RuleLoadCallback",
	"RuleSaveCallback",
	"RulesListUpdate",
	"ShowServerToast"
}

for _, name in ipairs( ShieldMenuEvents ) do
	CoD.Shield[name] = function ( event_name, event_table )
		local message = type( event_table ) == "table" and event_table.message

		if type( message ) == "string" then
			CoD.EnhPrintInfo( message, "In match, " .. name )
		end
	end
end

---------------------------

CoD.EnhPrintInfo = function(PrintInfo, DebugName)
	if DebugName ~= nill then
		Engine[@"printinfo"](0, "^1LUA Debug: " .. tostring(DebugName) .. " -> " .. tostring(PrintInfo))
	elseif PrintInfo ~= nill then
		Engine[@"printinfo"](0, "^1LUA Debug: " .. tostring(PrintInfo))
	end
end

---------------------------

CoD.ShieldPostLoadHud = CoD.ShieldPostLoadHud or { names = {}, hooks = {} }

local function RunPostLoadHudHooks( hud, controller, menu )
	local state = CoD.ShieldPostLoadHud
	local target = menu or hud

	if target ~= nil then
		state.done = state.done or setmetatable( {}, { __mode = "k" } )
		if state.done[target] then
			return
		end
		state.done[target] = true
	end

	for _, name in ipairs( state.names ) do
		local ok, err = pcall( state.hooks[name], hud, controller, menu )
		if not ok then
			CoD.EnhPrintInfo( name .. " failed: " .. tostring( err ), "CommonPostLoadHud" )
		end
	end
end

local function PostLoadHudFor( inner )
	local state = CoD.ShieldPostLoadHud
	state.wrappers = state.wrappers or setmetatable( {}, { __mode = "k" } )

	local wrapper = state.wrappers[inner]
	if not wrapper then
		wrapper = function ( hud, controller, menu, ... )
			local result = inner( hud, controller, menu, ... )
			RunPostLoadHudHooks( hud, controller, menu )
			return result
		end
		state.wrappers[inner] = wrapper
	end

	return wrapper
end

local function GuardPostLoadHud()
	local utility = CoD.ZombieUtility
	if type( utility ) ~= "table" then
		return
	end

	local meta = getmetatable( utility )
	if meta and meta.shieldPostLoadHud then
		return
	end

	meta = meta or {}
	local index = meta.__index
	local newindex = meta.__newindex
	local slot = { inner = rawget( utility, "CommonPostLoadHud" ) }
	rawset( utility, "CommonPostLoadHud", nil )

	meta.shieldPostLoadHud = slot
	meta.__index = function ( t, key )
		if key == "CommonPostLoadHud" then
			return slot.inner and PostLoadHudFor( slot.inner ) or nil
		elseif type( index ) == "function" then
			return index( t, key )
		elseif index ~= nil then
			return index[key]
		end
		return nil
	end
	meta.__newindex = function ( t, key, value )
		if key == "CommonPostLoadHud" then
			slot.inner = value
		elseif newindex then
			newindex( t, key, value )
		else
			rawset( t, key, value )
		end
	end

	setmetatable( utility, meta )
	CoD.EnhPrintInfo( "guarded", "CommonPostLoadHud" )
end

CoD.ShieldOnPostLoadHud = function ( name, hook )
	local state = CoD.ShieldPostLoadHud
	if not state.hooks[name] then
		table.insert( state.names, name )
	end
	state.hooks[name] = hook

	GuardPostLoadHud()

	if not CoD.ShieldPostLoadHudRequire then
		CoD.ShieldPostLoadHudRequire = true
		local GameRequire = require
		require = function ( ... )
			local result = GameRequire( ... )
			GuardPostLoadHud()
			return result
		end
	end
end

---------------------------

--[[
	A subscription to a UI model made with no function (subscribeToModel( model, nil ), also through
	linkToElementModel and subscribeToGlobalModel, which end there) is called with the rest when the model changes:
	"Attempt to call a nil value" with no stack, UI error 74046. The engine calls them (sub_143AD1010), so nothing
	tells which. Here such a subscription gets a function that does nothing, and the log says who made it.
]]
local function ElementPath( element )
	local path = {}
	local current = element

	while current ~= nil and #path < 8 do
		table.insert( path, 1, tostring( current.id ) )
		current = current.getParent and current:getParent() or nil
	end

	return table.concat( path, " > " )
end

--[[
	Who made each subscription, by its number, for the client to ask when one has lost its function (lua.cpp,
	find_dead_subscriptions): the functions of subscriptions are held weakly, and are collected with an element
	that was dropped without being closed. The element's id and class are kept, and the element weakly, to say
	where it is if it is still there. Nothing is built when subscribing: a menu's list makes thousands at once, and
	building a name for each ran the UI VM out of memory (lua_panic "UI VM: )"). The words are made when asked.
	The engine gives some classes of LUI their own subscribeToModel (a list has its own, not the one of
	LUI.UIElement): each class of LUI with one of its own gets the guard, with its own as the one it calls.
]]
--[[
	A table that grows in the middle of a subscribe can run out of memory there (lua_panic "a value of type 0" at its
	line, Sys_Error 0xA2E8EF8F): first when they kept every subscription, then when they were emptied every 4096 and
	grew again (opening the Black Market). So they are made whole here, a slot for each id of the engine's pool of
	subscriptions (30000, 0x18 bytes each from 0x14ED464B0), and a subscribe only writes into a slot that is there.
]]
local SUBSCRIPTION_POOL = 30000

local function SubscriptionSlots( weak )
	local slots = weak and setmetatable( {}, { __mode = "v" } ) or {}
	for index = 0, SUBSCRIPTION_POOL, 1 do
		slots[index] = false
	end
	return slots
end

local SubscriptionIds = SubscriptionSlots()
local SubscriptionClasses = SubscriptionSlots()
local SubscriptionElements = SubscriptionSlots( true )

-- shared and held here, so the engine's weak reference never loses it
local NoCallback = function () end

CoD.ShieldDeadSubscription = function ( id )
	local element = SubscriptionElements[id]
	CoD.EnhPrintInfo( "subscription " .. tostring( id ) .. " made by " .. tostring( SubscriptionIds[id] or "unknown" ) .. " (" ..
		tostring( SubscriptionClasses[id] or "unknown" ) .. "), the element is " .. ( element and "still at " .. ElementPath( element ) or "gone" ), "Model subscription" )
end

--[[
	The game end score widget (MP HUD) handles round and match transitions on PerController.scriptNotify, and subscribing
	calls its function at once with the model's value. A player who joins mid-match, or comes back after being dropped
	from one, can have a transition there before the HUD's models exist: the error stops the HUD from being built and it
	never shows (UI Error 45470, gameendscoreutility.lua:277). Its handlers log their error instead. They're replaced in
	the table the callback reads them from, the callback itself is left alone (the engine holds it weakly).
	The callback also indexes the notify's data itself (team_eliminated, the match bonus), so SetupGameEndScoreWidget
	is protected too: its subscription is the last thing it does and is made before that first call, so only the call
	with the old value is lost.
]]
local GameEndScoreProtected = false

local function ProtectGameEndScore()
	local utility = CoD.GameEndScoreUtility
	if GameEndScoreProtected or type( utility ) ~= "table" then
		return
	end

	GameEndScoreProtected = true
	for _, name in ipairs( { "SetupGameEndScoreWidget", "SetupTransition", "SetupRoundEndPreKillcamModels", "ClearTransition", "SetEliminatorData" } ) do
		local handler = utility[name]
		if type( handler ) == "function" then
			-- the callback uses none of their results
			utility[name] = function ( ... )
				local ok, err = pcall( handler, ... )
				if not ok then
					CoD.EnhPrintInfo( name .. " failed: " .. tostring( err ), "Game end score" )
				end
			end
		end
	end

	CoD.EnhPrintInfo( "handlers protected", "Game end score" )
end

-- the guards made, so a class that takes its function from a guarded one is not guarded twice
local SubscriptionGuards = setmetatable( {}, { __mode = "k" } )

local function GuardSubscriptions( class, className )
	local subscribe = class.subscribeToModel

	if type( subscribe ) ~= "function" or SubscriptionGuards[subscribe] then
		return false
	end

	local guard = function ( self, model, callback, ... )
		-- before the game end score widget's first subscription calls its handlers
		ProtectGameEndScore()

		-- no model (one a custom map's scripts don't make): the engine would stop on it, UI error 28714
		if model == nil then
			CoD.EnhPrintInfo( "no model, by " .. ElementPath( self ), "Model subscription" )
			return nil
		end

		if callback == nil then
			CoD.EnhPrintInfo( "no function, by " .. ElementPath( self ), "Model subscription" )
			callback = NoCallback
		end

		local id = subscribe( self, model, callback, ... )

		-- only an id that has its slot: anything else would make the table grow
		if type( id ) == "number" and id >= 0 and id <= SUBSCRIPTION_POOL and id == math.floor( id ) then
			SubscriptionIds[id] = self.id
			SubscriptionClasses[id] = className
			SubscriptionElements[id] = self
		end

		return id
	end

	SubscriptionGuards[guard] = true
	class.subscribeToModel = guard
	return true
end

if LUI then
	local guarded = {}

	-- the base first, so the classes that inherit its function are seen as guarded
	if type( LUI.UIElement ) == "table" and GuardSubscriptions( LUI.UIElement, "UIElement" ) then
		table.insert( guarded, "UIElement" )
	end

	for name, class in pairs( LUI ) do
		if type( class ) == "table" and type( name ) == "string" and GuardSubscriptions( class, name ) then
			table.insert( guarded, name )
		end
	end

	CoD.EnhPrintInfo( "subscriptions of " .. ( #guarded > 0 and table.concat( guarded, ", " ) or "no class" ) .. " are guarded", "Model subscription" )
end

CoD.GetErrorText = function(controller)
	local errortext = Engine[@"getmodelvalue"]( Engine[@"getmodel"]( DataSources.MessageDialog.getModel(controller), "message" ) )
	if errortext ~= nil then
		if type(errortext) == "xhash" then
			errortext = Engine[@"hash_4F9F1239CFD921FE"]( errortext )
		end
		return errortext
	else
		return "No Error"
	end
end