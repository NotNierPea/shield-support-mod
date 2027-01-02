--[[
		.\hksc.exe ".\Lua\Utils.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\Utils.luac"
]]

---------------------------

CoD.ShieldInitLuaFile = function()
	-- check defs
	if not CoD.isFrontend then
		return
	end

	if not DataSourceHelpers then
		DataSourceHelpers = {}
	end

	if not DataSources then
		DataSources = {}
	end

	-- requires
	require( "x64:27b70bc94aba2979" )
	require( "lua/shared/luaenum" )

	require( "x64:31bbde4283bb35f8" )
	require( "x64:1523012e06043492" )
	require( "x64:52abb3dc03d38a77" )
	require( "x64:3fd3a35782695797" )
	require( "x64:4e80af213f3caa57" )
	require( "ui/uieditor/widgets/scrollbars/verticalcounter" )
	require( "x64:582580983913de78" )

	require( "x64:6ade951b2d8c4d9a" )
	require( "x64:7f6ae994925ce8e1" )
	require( "ui/uieditor/widgets/footer/footercontainer_frontend_right" )
	require( "x64:7662addde48b6aa5" )

	require( "ui/uieditor/widgets/footer/footerbutton_backhold" )
	require( "x64:1e69a699d13ef927" )
	require( "ui/uieditor/widgets/pc/footer/footerbutton_frontend_pc_left" )
	require( "ui/uieditor/widgets/pc/footer/footerbutton_frontend_pc_right" )

	-- Main Frontend
	require( "x64:3d58649a93c7c23a" )
	require( "x64:643bb843a38237" )
	require( "x64:4b06ac7d487ebb93" )
	require( "x64:7574ad94e3056951" )
	require( "x64:36767134a413986e" )
	require( "x64:312a47386affd813" )
	require( "x64:72a8dac04babf8b8" )
	require( "x64:98f657bdbe677aa" )
	require( "x64:3a03e6abe332775" )
	require( "x64:9258f7404e4ba1d" )
	require( "x64:26af9b7da2a5cafd" )
	require( "x64:1247779f7898be87" )
	require( "x64:7c0f8856fca43866" )
	require( "x64:40776309501d0fd4" )
	require( "ui/uieditor/widgets/header/header_container_frontend" )
	require( "x64:713012bca0fbd2f4" )
	require( "x64:16be582def81a3b7" )
	require( "x64:2dd67ebb9f0b033a" )
	require( "x64:46ee653ade3452f5" )
	require( "x64:5c0887595cfb6bb1" )
	require( "ui/uieditor/actions_helper" )

	require( "ui/uieditor/widgets/chat/frontend/frontendchatclient" )

	require( "ui/uieditor/widgets/chat/chatclientchatentryscrollviewcontainer" )
	require( "ui/uieditor/widgets/chat/chatclientfilterbutton" )
	require( "ui/uieditor/widgets/chat/chatclientinputtextbox" )
	require( "ui/uieditor/widgets/emptyfocusable" )

	require( "ui/uieditor/widgets/border" )
	require( "x64:234a25dc398a559c" )

	require( "ui/uieditor/widgets/chat/chatclientchatentrystaticview" )

	require( "x64:4a2bcf8aadb8131e" )

	require( "x64:3ab3f46201c530b4" )

	require( "x64:1f91d9d528eb4ebd" )
	require( "x64:71f846296f1a1b81" )

	require( "lua/shared/luautils" )

	require( "ui/uieditor/widgets/director/directorpartyleaderonlyprompt" )

	require( "ui/uieditor/widgets/cac/newbreadcrumbcount" )
	require( "ui/uieditor/widgets/buttonprogressringcontainer" )

	require( "ui/uieditor/widgets/bumperbuttonwithkeymousetext" )
	require( "ui/uieditor/widgets/director/directorselecttexttab" )
	require( "ui/uieditor/widgets/tabbedwidgets/basictablist" )

	require( "x64:54b31e839f22a9f3" )
	require( "x64:12d64ca9d3c705ce" )
	require( "x64:6131b51676141877" )
	require( "x64:617d3422e33a0d58" )
	require( "x64:1ea788cab9c8c2f2" )
	require( "ui/uieditor/widgets/director/directorselectbutton" )
	require( "x64:772675e4fd5488ad" )
	require( "x64:1b4ca9804aae519a" )
	require( "x64:224e2d03e4415acb" )
	require( "x64:71f331b3b9d7ec0d" )
	require( "ui/uieditor/widgets/pc/bnetstore/pc_bnetstore_purchasebutton" )
	require( "x64:300d5a6dd418ced5" )

	require( "ui/uieditor/widgets/common/commoncornerpips01" )
	require( "ui/uieditor/widgets/director/directorbuttonadd" )
	require( "x64:261730f9c061ba21" )
	require( "x64:650279cd666ce7ee" )
	require( "ui/uieditor/menus/social/social_playerdetailspopup" )

	require( "x64:6bc6e2379d2241fb" )
	require( "ui/uieditor/widgets/fileshare/fullscreenpopup/fullscreenpopuptemplate" )
	require( "x64:15d80cb371475b19" )
	require( "x64:179ffb6336ac6e4c" )
	require( "x64:6156d841adc02c80" )
	require( "ui/uieditor/widgets/playercard/selfidentitybadge" )
	require( "ui/uieditor/widgets/startmenu/startmenu_codpoints" )

	require( "ui/uieditor/widgets/header/headerlinescontainer" )

	require( "ui/uieditor/menus/lobby/directorfindgamewz" )
	require( "x64:6260c7a8e3737127" )
	require( "x64:751ef3a2adbd471e" )
	require( "ui/uieditor/widgets/director/directormapandgametypecontainer" )
	require( "ui/uieditor/widgets/director/directorpregamebuttonoption" )
	require( "x64:500e3efc70851381" )
	require( "x64:37b2e5c29b34a47e" )
	require( "x64:4bfdd9a330518b28" )
	require( "x64:146b093e7d34ea80" )
	require( "x64:2a155eac5398a2a3" )
	require( "x64:2d4ed3fd8d1fcc4a" )
	require( "x64:1429ef25909713fe" )
	require( "x64:34632a684587e313" )
	require( "ui/uieditor/widgets/notifications/publiclobbystagenotification/stagenotificationcontainer" )
	require( "x64:445928c36e455a1" )

	require( "x64:7dab8c3a6f5b136c" )
	require( "ui/uieditor/widgets/director/directorselectbuttonlines" )

	require( "ui/uieditor/widgets/common/commonheader" )
	require( "x64:6fda45231af81f63" )
	require( "x64:20daafb4764cb9e3" )
	require( "x64:3ac3ecac3599406b" )

	require( "x64:6dbdc73a4a6c0b46" )

	require( "x64:2de1e084b1f3792d" )
	require( "x64:562963bd5f35a7f6" )
	require( "x64:47c8f6290ec1890e" )
	require( "x64:763f019e9d0f8956" )
	require( "x64:1ef651f35122631" )
	require( "ui/uieditor/widgets/onofftextimagebacking" )

	require( "ui/uieditor/widgets/director/directorpregamebutton" )

	require( "x64:1bb65ae797e77e7b" )
	require( "x64:23e426332d66c91e" )
	require( "ui/uieditor/widgets/startgameflow/loadingscreensharedcpzm" )

	require( "ui/uieditor/widgets/backgroundframes/genericmenuframe" )
	require( "x64:6e1b6065122832d3" )
	require( "x64:27196315b0b927fd" )

	require( "x64:1ced5f2569bfff4a" )

	require( "ui/uieditor/widgets/systemoverlays/systemoverlay_full_layout" )
	require( "ui/uieditor/widgets/pc/pc_smallclosebutton" )

	require( "ui/uieditor/widgets/systemoverlays/systemoverlay_compact_layout" )

	require( "x64:294bcc019394211c" )
	require( "x64:25ec5b3e9479f805" )

	require( "x64:1019bf86db65af0e" )
	require( "ui/uieditor/widgets/aar_t8/medals/aarmedalstab" )
	require( "ui/uieditor/widgets/aar_t8/rewards/aarrewardstab" )
	require( "x64:dcd854a7bb6c2c2" )
	require( "x64:293feffa3a82d41c" )
	require( "x64:30feb272637b3842" )
	require( "x64:1a1b9abe59dc83dc" )
	require( "x64:9d68986bd32e9fe" )
	require( "x64:5db2330a5cdd63e8" )

	require( "ui/uieditor/widgets/cac/cac_background_slide_panel" )
	require( "ui/uieditor/widgets/cac/itemnamedescunlocktext" )
	require( "ui/uieditor/widgets/cac/menuchooseclass/itemwidgets/itemweaponlevel" )
	require( "ui/uieditor/widgets/cac/weaponattributes" )
	require( "x64:ba5fa76d22ca8fe" )
	require( "ui/uieditor/widgets/pc/utility/xcammousecontrol" )
	require( "x64:6341ce33d59fafd1" )
	require( "x64:5f36454e4aa0e1bb" )
	require( "x64:eb8711f5087e974" )
	require( "x64:62bd296def421df5" )
	require( "x64:7e3a68f67fb108c9" )

	require( "ui/uieditor/widgets/cac/cac_background_slide_panel_short" )
	require( "ui/uieditor/widgets/cac/cacheader" )
	require( "ui/uieditor/widgets/cac/weaponattachmentselect/attachmentflyoutcontainer" )
	require( "x64:4ec07622a7f2e74e" )
	require( "ui/uieditor/widgets/director/directordividerwithgradient" )
	require( "ui/uieditor/widgets/onofftext" )

	require( "x64:6103d565b59f1a18" )
	require( "x64:3db0d043e3841f5c" )

	require( "x64:1c2f345c8ff5611e" )
	require( "x64:5e0fb1c5ee5c0772" )

	require( "x64:25b3f12fb71c1346" )
	require( "x64:51417b7fe0a0948" )
	require( "x64:77046b0d9f3594f1" )
	require( "x64:20602298da419f4f" )
	require( "x64:4ceb8e53c9b511d" )

	require( "x64:183bf909ab80816a" )
	require( "x64:1a79cd5379458ac3" )
	require( "x64:2d13dde082cbfc3a" )

	require( "ui/uieditor/widgets/footer/fe_footercontainermain" )
	require( "ui/uieditor/widgets/main/atvicopy" )
	require( "ui/uieditor/widgets/main/connectionlabel" )
	require( "ui/uieditor/widgets/main/startlabel" )
	require( "ui/uieditor/widgets/director/directorquitbuttoncontainer" )
	require( "x64:73a1772776cde124" )
	require( "x64:3ae1040cb9e1ab23" )
	require( "ui/uieditor/widgets/footer/fe_leftcontainermain" )
	require( "ui/uieditor/widgets/footer/fe_rightcontainermain" )
	require( "ui/uieditor/widgets/pc/utility/verticallistspacer" )

	require( "ui/uieditor/menus/lobby/directorchoosemapandgametype" )
	require( "ui/uieditor/menus/lobby/directorcustomgamesetup" )
	require( "x64:320adbc63353ec37" )
	require( "x64:447c727557c223b9" )
	require( "x64:48830a14f983c4c4" )
	require( "x64:746270a4d7cafbc0" )
	require( "x64:3e18985ca0ef8cf8" )

	require( "ui/uieditor/widgets/freecursor/freecursorwidget" )

	require( "ui/uieditor/widgets/loadinganimation/animationloadingwidget" )

	require( "x64:41b4f8e8fb49420" )

	require( "ui/uieditor/widgets/director/directorfixedwidthheading" )
	require( "x64:12f210cb5e3fa853" )
	require( "ui/uieditor/widgets/director/directorteammember" )

	require( "x64:289bbf8ecb3a0513" )

	require( "x64:66fdeb9eb1239c18" )
	require( "x64:58d2cf73e51e9eb2" )
	require( "x64:3445c36edf7e511d" )
	require( "x64:220629a2e70ddf60" )

	require( "x64:2736f83e92990ede" )

	require( "ui/uieditor/widgets/startmenu/options/startmenuoptionsmaincorners" )
	require( "ui/uieditor/widgets/startmenu/options/startmenuoptionsmainframe" )

	require( "ui/uieditor/widgets/common/commoncenteredpopup" )
	require( "x64:fe9df26e257edb3" )

	require( "x64:2e656d7766a8b00a" )
	require( "x64:3b1c64f85af4ce49" )

	require( "x64:3a79adf0dbc1a1b6" )
	require( "x64:71c4c59d812255d" )
	require( "ui/uieditor/widgets/scoreboard/tabbedscoreboardfuibox" )
	require( "ui/uieditor/widgets/startmenu/options/startmenuoptionsbackground" )

	require( "x64:181a24c5340caa1e" )
	require( "ui/uieditor/widgets/director/directorselect_tabbar_center" )

	require( "x64:2ceea494103cb1e2" )
	require( "x64:334096eb04183443" )

	-- Arena lobby
	require( "x64:25587cd3245f1dc1" ) 
	require( "x64:4b236d88d3647924" ) 
	require( "x64:6def6a654efe7944" ) 
	require( "x64:1b3cf3c514fa720" ) 
	require( "x64:2d4e0d48242633e2" ) 
	require( "x64:296b6f6ba428edcc" ) 
	require( "x64:1d6ecdf7755aeddc" ) 
	require( "x64:26385641db19d152" ) 
	require( "x64:6131b51676141877" ) 
	require( "x64:6260c7a8e3737127" ) 
	require( "x64:c89d021ac8b3747" ) 
	require( "x64:1ea788cab9c8c2f2" ) 
	require( "x64:72675595fa323085" ) 
end

CoD.ShieldInitLuaFile()

---------------------------

CoD.Shield = {}

---------------------------

CoD.EnhPrintInfo = function(PrintInfo, DebugName)
	if DebugName ~= nill then
		Engine[@"printinfo"](0, "^1LUA Debug: " .. tostring(DebugName) .. " -> " .. tostring(PrintInfo))
	elseif PrintInfo ~= nill then
		Engine[@"printinfo"](0, "^1LUA Debug: " .. tostring(PrintInfo))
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
-- subscriptions to no model (logged the first times)
local NoModelCount = 0

CoD.ShieldDeadSubscription = function ( id )
	local element = SubscriptionElements[id]
	CoD.EnhPrintInfo( "subscription " .. tostring( id ) .. " made by " .. tostring( SubscriptionIds[id] or "unknown" ) .. " (" ..
		tostring( SubscriptionClasses[id] or "unknown" ) .. "), the element is " .. ( element and "still at " .. ElementPath( element ) or "gone" ), "Model subscription" )
end

-- the guards made, so a class that takes its function from a guarded one is not guarded twice
local SubscriptionGuards = setmetatable( {}, { __mode = "k" } )

local function GuardSubscriptions( class, className )
	local subscribe = class.subscribeToModel

	if type( subscribe ) ~= "function" or SubscriptionGuards[subscribe] then
		return false
	end

	local guard = function ( self, model, callback, ... )
		if callback == nil then
			CoD.EnhPrintInfo( "no function, by " .. ElementPath( self ), "Model subscription" )
			callback = NoCallback
		end

		-- no model (a create when the UI model pool is out gives nil): the engine's subscribe was a lua_panic, a frozen game
		if model == nil then
			NoModelCount = NoModelCount + 1
			if NoModelCount <= 20 then
				CoD.EnhPrintInfo( "no model, by " .. tostring( self.id ) .. " (" .. NoModelCount .. ")", "Model subscription" )
			end
			return nil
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

--[[
	All the menus share one fixed block of memory for their scripts (149504 KB). What closed menus leave behind is only
	cleared bit by bit, so opening a lot of them quickly fills it. The engine clears everything once an allocation fails,
	going off the PS4 IDB it then needs its reserve back in one piece, and crashes if there is none that big
	(lua_panic "a value of type 0", Sys_Error 0xA2E8EF8F) So it is cleared before that, when a menu opens
]]
if CoD.Menu and CoD.Menu.safeCreateMenu and not CoD.ShieldMenuCleanup then
	local safeCreateMenu = CoD.Menu.safeCreateMenu
	-- in KB, what was still in use after the last time
	local kept = 0

	CoD.ShieldMenuCleanup = function ()
		local used = collectgarbage( "count" )

		if used > 105 * 1024 and used > kept + 15 * 1024 then
			collectgarbage( "collect" )
			kept = collectgarbage( "count" )
		end
	end

	CoD.Menu.safeCreateMenu = function ( ... )
		CoD.ShieldMenuCleanup()
		return safeCreateMenu( ... )
	end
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

CoD.ShowServerToast = function(Description)
	-- play a little sound
	Engine[@"playsound"]( "uin_map_vote" )

	-- show some toast
	CoD.OverlayUtility.ShowToast( "Invite", "Server", Description, "ui_icon_startmenu_option_network" )
end

CoD.LaunchGameFunction = function(Controller)
	CoD.EnhPrintInfo(tostring(Controller))

	Dvar[@"party_minplayers"]:set(1)
	Engine[@"exec"](Engine[@"getprimarycontroller"](), "LobbyLaunchGame")
end

CoD.VM_ReloadMods = function()
	-- shield command
	Engine[@"exec"](Engine[@"getprimarycontroller"](), "reload_mods")

	-- reload all vms
	Engine[@"exec"](Engine[@"getprimarycontroller"](), "killserver")
end

CoD.isInteger = function(str)
	return not (str == "" or string.find(str, "%D"))
end

CoD.IsIPAddress = function(str)
	-- check for format 1.11.111.111 for ipv4
	local chunks = {string.match(str, "^(%d+)%.(%d+)%.(%d+)%.(%d+)$")}
	if #chunks == 4 then

	  for _,v in pairs(chunks) do
		if tonumber(v) > 255 then return false end
	  end

	  return true
	end

	return false
end

CoD.IsValidName = function(str)
	return string.find(str, "^[%-%.%w_]+$") ~= nil
end

CoD.IsEmpty = function(s)
	return s == nil or s == ''
end

local BadGamemodes = {
    [-1] = true,
	[1] = true,
	[2] = true,
	[3] = true,
	[4] = true,
	[5] = true,
	[6] = true,
	[272] = true,
	[313] = true,
	[10] = true,
	[801] = true,
}

CoD.IsBadGameMode_MP = function(gamemode)
    local GetID = CoD.GameTypeUtility.GetGameTypeValue(gamemode, "uniqueID", -1)
    return BadGamemodes[GetID] == true
end
