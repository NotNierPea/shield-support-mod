--[[
		.\hksc.exe ".\Lua\Frontend Side\Difficulty\ZMDifficulty1337.lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\Frontend\ZMDifficulty1337.luac"
]]

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

--[[
	The zombies difficulty 1337, after realistic: zmDifficulty 4 (shield-client widens the setting and makes the classic
	playlists of it, custom_zones.cpp add_1337_playlists). Its values are the scriptbundle zm_1337_difficulty of support.ff
	(Scripts/Zombies/Difficulty1337.gsc), here are the menus: the 5th button of the classic tab (online and LAN), its icon
	and name where the game has lists of four, and the first time's hint screen (shield_zm_1337_hint 1 shows it each time).
	Also the difficulty picked, whichever: the game's menus go back to normal after a match and each start.
]]
CoD.ShieldDifficulty1337 = {
	ID = 4,
	Icon = "ui_icon_difficulty_zm_1337_large",
	-- the lobby's map card, big: the hint's dotted skull
	CardIcon = "ui_icon_difficulty_zm_1337_card",
	Name = @"shield/difficulty_1337",
	Sequence = "ZMDifficulty1337Introduction"
}

local Difficulty = CoD.ShieldDifficulty1337
local SEEN_DVAR = "shield_zm_1337_seen"
local HINT_DVAR = "shield_zm_1337_hint"
local PICK_DVAR = "shield_zombies_difficulty"

local TEXTS = {
	@"hash_2ED79943A5C831E7",
	@"hash_ECB7319B79FAA96",
	@"hash_667807E571813E78",
	@"hash_392095A74A04187F",
	Difficulty.Name
}

local IMAGES = {
	"ui_icon_difficulty_zm_casual_large",
	"ui_icon_difficulty_zm_normal_large",
	"ui_icon_difficulty_zm_hardcore_large",
	"ui_icon_difficulty_zm_realistic_large",
	Difficulty.Icon
}

Engine[@"exec"]( Engine[@"getprimarycontroller"](), "readjson " .. SEEN_DVAR .. " lua zm_1337_seen uint64_t 0" )

---------------------------

-- the hint screen of the first time, like the classic tab's own (the game's are kept in stats it has no room for this in)
local function ShowHint( controller )
	local FTUE = CoD.FTUEUtility
	local owner = Difficulty.mapSelect

	if not FTUE or not owner or FTUE.CurrentSequenceReference ~= "" then
		return
	end

	if Engine[@"getdvarint"]( SEEN_DVAR ) == 1 and Engine[@"getdvarint"]( HINT_DVAR ) ~= 1 then
		return
	end

	FTUE.FTUESequences[Difficulty.Sequence] = {
		sequenceOverlays = {
			{
				overlayLayout = FTUE.FTUELayouts.Entries1,
				overlayTitle = @"shield/difficulty_1337_hint_title",
				overlayInfoEntries = {
					{
						models = {
							displayTitle = @"hash_0",
							displayText = @"shield/difficulty_1337_hint",
							image = @"shield_ftue_difficulty_1337"
						}
					}
				}
			}
		},
		sequenceEndFunc = function ( menu, menuController )
			GoBack( menu, menuController )
		end
	}

	FTUE.SetCurrentSequence( owner, controller, Difficulty.Sequence )
	DelayOpenOverlay( owner, "FTUEInfoScreen", controller, nil )

	Engine[@"exec"]( Engine[@"getprimarycontroller"](), "set " .. SEEN_DVAR .. " 1" )
	Engine[@"exec"]( Engine[@"getprimarycontroller"](), "writejson lua zm_1337_seen 1 uint64_t" )
end

---------------------------

-- the lobby's playlist when it's a private classic one
local function ClassicPlaylist()
	if not IsLobbyNetworkModeLive() then
		return nil
	end

	local id = Engine[@"hash_17B3B2B73B53EB34"]()
	local playlist = Engine[@"getplaylistinfobyid"]( id )

	if playlist and playlist.excludePublicLobby and #playlist.rotationList == 1 and CoD.DirectorUtility.IsPlaylistGametype( playlist, @"zclassic" ) then
		return playlist
	end

	return nil
end

Difficulty.SavePick = function ( difficulty )
	if type( difficulty ) == "number" then
		Engine[@"exec"]( Engine[@"getprimarycontroller"](), "writejson lua zm_difficulty " .. difficulty .. " uint64_t" )
	end
end

-- the lobby's playlist in the profile, as when a map is picked: what the next start's lobby takes
local function SavePlaylist( controller )
	local playlist = ClassicPlaylist()

	if playlist and IsLobbyHostOfCurrentMenu() then
		CoD.DirectorUtility.SetPreferredPlaylistForMainMode( controller, playlist.mainMode, playlist.id, IsArenaMode() )
	end
end

-- before the map select's lists are made: they change the lobby's playlist to the menus' difficulty
local function RestorePick( controller )
	local playlist = ClassicPlaylist()
	local pick = playlist and CoD.ZombieUtility.GetZMPlaylistDifficulty( playlist ) or Engine[@"getdvarint"]( PICK_DVAR )

	if type( pick ) ~= "number" or TEXTS[pick + 1] == nil then
		return
	end

	local selected = DataSources.ZMLobbyExclusions.getModel( controller ).ZMPrivateDifficulty

	if selected:get() ~= pick then
		selected:set( pick )
	end

	Engine[@"exec"]( Engine[@"getprimarycontroller"](), "set " .. PICK_DVAR .. " " .. pick )
	CoD.SetRPCpDifficulty( pick )
end

-- a difficulty button was pressed (SelectDifficulty, DiscordRPC.lua)
Difficulty.OnSelect = function ( controller, difficulty )
	Difficulty.SavePick( difficulty )

	-- once the map list has changed the lobby's playlist
	if Difficulty.mapSelect then
		Difficulty.mapSelect:addElement( LUI.UITimer.newElementTimer( 200, true, function ()
			SavePlaylist( controller )
		end ) )
	end

	if difficulty == Difficulty.ID then
		ShowHint( controller )
	end
end

---------------------------

local function CardImage( difficulty )
	return difficulty == Difficulty.ID and Difficulty.CardIcon or IMAGES[difficulty + 1]
end

-- the game's lists of four, with the fifth
local function ApplyLists()
	CoD.ZombieUtility.GetDifficultyText = function ( difficulty )
		return TEXTS[difficulty + 1]
	end

	CoD.ZombieUtility.GetLocalZMDifficultyImage = function ( gametype )
		if IsLobbyNetworkModeLAN() and gametype == @"zclassic" and not CoD.ZombieUtility.IsZMOfflineScreenStateCustomGame() then
			return CardImage( Engine[@"getglobalmodel"]():create( "localZMDifficulty" ):get() or 1 )
		end

		return @"hash_77615068F50B3D66"
	end

	CoD.DirectorUtility.PlaylistIDToZMPlaylistDifficulty = function ( id )
		if IsLobbyNetworkModeLive() then
			local playlist = Engine[@"getplaylistinfobyid"]( id )

			if playlist and playlist.excludePublicLobby and CoD.DirectorUtility.IsPlaylistGametype( playlist, @"zclassic" ) and CoD.ZombieUtility then
				return CardImage( CoD.ZombieUtility.GetZMPlaylistDifficulty( playlist ) )
			end
		end

		return @"hash_77615068F50B3D66"
	end

	-- the difficulty buttons: the game's data source, classic's range (casual to realistic) one longer
	DataSources.ZMDifficultyList = DataSourceHelpers.ListSetup( "ZMDifficultyList", function ( controller, list )
		local items = {}
		local selected = Engine[@"getglobalmodel"]():create( "ZMLobbyExclusions" ):create( "ZMPrivateDifficulty" )
		local gametype = nil

		if list.difficultySubscription == nil then
			list.difficultySubscription = list:subscribeToModel( selected, function ()
				list:updateDataSource()
			end, false )
		end

		if not IsLobbyNetworkModeLAN() then
			local tab = Engine[@"getglobalmodel"]():create( "ZMLobbyExclusions.ZMPlaylistTab" )

			if list.playlistTabSubscription == nil then
				list.playlistTabSubscription = list:subscribeToModel( tab, function ()
					list:updateDataSource()
				end, false )
			end

			if list.gametypeSubscription then
				list:removeSubscription( list.gametypeSubscription )
				list.gametypeSubscription = nil
			end

			local tabs = CoD.ZombieUtility.ZMPlaylistTabs
			local current = tab:get()

			if current ~= tabs.FEATURED and current ~= tabs.PUBLIC and current ~= tabs.TCM then
				gametype = current
			end
		else
			local model = Engine[@"getglobalmodel"]():create( "lobbyRoot.selectedGameType" )

			if list.gametypeSubscription == nil then
				list.gametypeSubscription = list:subscribeToModel( model, function ()
					list:updateDataSource()
				end, false )
			end

			if list.playlistTabSubscription then
				list:removeSubscription( list.playlistTabSubscription )
				list.playlistTabSubscription = nil
			end

			gametype = model:get()

			Engine[@"setgametypesetting"]( "zmDifficulty", selected:get() )
			CoD.ZombieUtility.SetLocalZMDifficultyModel( selected:get() )

			local lobbyType = Engine[@"lobbygetcontrollinglobbysession"]( Enum[@"lobbymodule"][@"lobby_module_host"] )
			Engine[@"lobbyevent"]( "OnGametypeSettingsChange", {
				lobbyModule = Enum[@"lobbymodule"][@"lobby_module_host"],
				lobbyType = lobbyType,
				fromUI = true
			} )
			Engine[@"lobbyhostsessionsetdirty"]( lobbyType, Enum[@"sessiondirty"][@"session_dirty_state"] )
		end

		local info = gametype ~= nil and Engine[@"hash_48D4B2F88BB8D5E7"]( gametype ) or nil

		if info and info.difficultyRangeMin ~= info.difficultyRangeMax then
			local last = gametype == @"zclassic" and Difficulty.ID or info.difficultyRangeMax

			for id = info.difficultyRangeMin, last do
				table.insert( items, {
					models = {
						difficultyID = id,
						difficultyText = TEXTS[id + 1],
						difficultyImage = IMAGES[id + 1],
						selected = id == selected:get()
					}
				} )
			end
		end

		return items
	end, true )
end

---------------------------

local COLUMNS = 5
local BUTTON_WIDTH = 198
local BUTTON_SPACING = 13

-- five buttons in the width of the game's four
local function FitButtons( self, controller )
	local list = self and self.DifficultyList

	Difficulty.mapSelect = self

	if list then
		list:setSpacing( BUTTON_SPACING )
		list:setHorizontalCount( COLUMNS )
	end

	LUI.OverrideFunction_CallOriginalFirst( self, "close", function ()
		SavePlaylist( controller )

		if Difficulty.mapSelect == self then
			Difficulty.mapSelect = nil
		end
	end )

	return self
end

-- narrower, the name centered in what the icon leaves
local function NarrowButtons()
	local class = CoD.ZMDifficultySelectButton

	if class == nil or class.shieldDifficulty1337 then
		return
	end

	local new = class.new
	class.shieldDifficulty1337 = true
	class.__defaultWidth = BUTTON_WIDTH

	class.new = function ( ... )
		local self = new( ... )
		self.DifficultyText:setLeftRight( 0, 1, 46, -8 )
		return self
	end
end

-- online: the widget of the map select
local function WrapOnline()
	local class = CoD.DirectorGamemodeSelectionZMInternal

	if class == nil or class.shieldDifficulty1337 then
		return
	end

	local new = class.new
	class.shieldDifficulty1337 = true

	class.new = function ( menu, controller, ... )
		NarrowButtons()
		RestorePick( controller )
		return FitButtons( new( menu, controller, ... ), controller )
	end
end

-- LAN: the map select menu itself
local function WrapOffline()
	local create = LUI.createMenu.DirectorGamemodeSelectionZMOffline

	if create == nil or CoD.DirectorGamemodeSelectionZMOffline == nil or CoD.DirectorGamemodeSelectionZMOffline.shieldDifficulty1337 then
		return
	end

	CoD.DirectorGamemodeSelectionZMOffline.shieldDifficulty1337 = true

	rawset( LUI.createMenu, "DirectorGamemodeSelectionZMOffline", function ( controller, ... )
		NarrowButtons()
		RestorePick( controller )
		return FitButtons( create( controller, ... ), controller )
	end )
end

-- they may be loaded after this file: wrapped when their menus are defined
local function WatchMenus()
	local menus = LUI.createMenu
	local meta = getmetatable( menus ) or {}
	local newindex = meta.__newindex

	meta.__newindex = function ( t, key, value )
		if newindex then
			newindex( t, key, value )
		else
			rawset( t, key, value )
		end

		if key == "DirectorGamemodeSelectionZM" then
			WrapOnline()
		elseif key == "DirectorGamemodeSelectionZMOffline" then
			WrapOffline()
		end
	end

	setmetatable( menus, meta )
end

---------------------------

Difficulty.Apply = function ()
	if CoD.ZombieUtility and CoD.DirectorUtility then
		ApplyLists()
	end

	WrapOnline()
	WrapOffline()

	-- ReloadOverrides.lua loads after this file
	if CoD.ReloadOverrides ~= nil and not Difficulty.reloadWrapped then
		local reload = CoD.ReloadOverrides
		Difficulty.reloadWrapped = true

		CoD.ReloadOverrides = function ( ... )
			reload( ... )
			Difficulty.Apply()
		end
	end
end

Difficulty.Apply()
WatchMenus()
