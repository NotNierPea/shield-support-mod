--[[
		.\hksc.exe ".\Lua\ProgressionFixes.Lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\mods\T8ShieldSupport\Lua\ProgressionFixes.luac"
]]

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

-- some fixes
CoD.OverlayUtility.AddSystemOverlay( "ShieldFreshStartActivate", {
	menuName = "SystemOverlay_Full",
	frameWidget = "CoD.systemOverlay_Prestige",
	title = Engine[@"hash_4F9F1239CFD921FE"]( @"shield/fresh_start" ),
	subtitle = Engine[@"hash_4F9F1239CFD921FE"]( @"hash_0" ),
	prestigeLayout = CoD.PrestigeUtility.PrestigeOverlayLayouts.RequestProcessing,
	categoryType = CoD.OverlayUtility.OverlayTypes.Unlock,
	[CoD.OverlayUtility.GoBackPropertyName] = CoD.OverlayUtility.DefaultGoBack
} )

CoD.PrestigeUtility.ShowFreshStart = function ( f51_arg0 )
	return not IsPrestigeLevelAtZero( f51_arg0 )
end

-- stock shows its prestige screen on the server's answer, which never comes here, so this is that answer
local function ShowPrestigeScreen( controller )
	-- once the "Enter Prestige?" popup is closed
	LUI.roots.UIRootFull:addElement( LUI.UITimer.newElementTimer( 100, true, function ()
		local result = DataSources.PrestigeResult.getModel( controller )

		CoD.PrestigeUtility.prestigeTransactionActive = true
		result.success:set( true )
		result.inprogress:set( false )
		result.inprogress:forceNotifySubscriptions()
		CoD.PrestigeUtility.prestigeTransactionActive = false
	end ) )
end

CoD.PrestigeUtility.EnterPrestigeAction = function ( f13_arg0, f13_arg1, f13_arg2 )
	local PrestigeCurrent = Engine[@"getstatbyname"]( Engine[@"getprimarycontroller"](), "PLEVEL" )

	if PrestigeCurrent then
		CoD.RankUtils.SetRank(0)
		CoD.RankUtils.SetPrestige(PrestigeCurrent + 1)

		ShowPrestigeScreen(f13_arg1)
		CoD.EnhPrintInfo("Next Prestige Success!")
	else
		OpenSystemOverlay(f13_arg0, f13_arg0, f13_arg1, "RequestProcessingFailedOverlay", nil)
		CoD.EnhPrintInfo("Next Prestige Failed!")
	end
end

CoD.PrestigeUtility.FreshStartAction = function ( f18_arg0, f18_arg1, f18_arg2 )
	-- offline stats
	Engine[@"exec"](Engine[@"getprimarycontroller"](), "exec gamedata/stats/zm/playerstats_reset.cfg")
	Engine[@"exec"](Engine[@"getprimarycontroller"](), "exec gamedata/stats/mp/playerstats_reset.cfg")

	-- live stats, the prestige first: at prestige master, rank 0 would be a paragon rank
	CoD.RankUtils.SetPrestige(0)
	CoD.RankUtils.SetRank(0)

	OpenSystemOverlay(f18_arg0, f18_arg0, f18_arg1, "ShieldFreshStartActivate", nil)

	CoD.EnhPrintInfo("Fresh Restart Done")
end

-- on without the live checks, but not in Blackout: stock never locks its armory weapons by progression
CoD.CACUtility.IsProgressionEnabled = function ( f218_arg0 )
	return f218_arg0 == Enum[@"emodes"][@"mode_multiplayer"] or f218_arg0 == Enum[@"emodes"][@"mode_zombies"]
end

CoD.CACUtility.IsProgressionWithWarzoneEnabled = function ( f219_arg0 )
	--CoD.EnhPrintInfo("Returned True", "IsProgressionWithWarzoneEnabled")
	return true
end

-- weapons with no stats row (ours: the Sentinel Artifact) have no weapon level or prestige: prestige 0, never max level
local function HasWeaponStats( controller, itemIndex )
	local stats = CoD.PlayerStatsUtility.GetStorageBufferForPlayer( controller )
	if not stats or type( itemIndex ) ~= "number" or itemIndex <= CoD.CACUtility.EmptyItemIndex then
		return true
	end
	local ref = Engine[@"hash_7B98952F69D937F9"]( itemIndex )
	return ref ~= nil and ref ~= @"hash_0" and stats.ranked_item_stats[ref] ~= nil
end

local GameGetWeaponPLevel = CoD.CACUtility.GetWeaponPLevel
CoD.CACUtility.GetWeaponPLevel = function ( controller, itemIndex )
	if not HasWeaponStats( controller, itemIndex ) then
		return 0
	end
	return GameGetWeaponPLevel( controller, itemIndex )
end

local GameIsWeaponLevelMax = CoD.CACUtility.IsWeaponLevelMax
CoD.CACUtility.IsWeaponLevelMax = function ( controller, itemIndex, mode )
	if not HasWeaponStats( controller, itemIndex ) then
		return false
	end
	return GameIsWeaponLevelMax( controller, itemIndex, mode )
end
