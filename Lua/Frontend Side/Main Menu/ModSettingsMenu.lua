--[[
		.\hksc.exe ".\Lua\Frontend Side\Main Menu\ModSettingsMenu.lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Frontend\ModSettingsMenu.luac"
]]

---------------------------

CoD.ShieldInitLuaFile()

---------------------------

--[[
	A mod adds its settings from its own frontend lua file (hooks_post "x64:4ed0bcba9d999e0f"), under its folder's name in lower case:

	CoD.ShieldModSettings = CoD.ShieldModSettings or {}
	CoD.ShieldModSettings["xpbar"] = {
		title = "XP Bar", file = "project-bo4/saved/server/XPBar.json",
		{ name = @"xpbar/enabled", desc = @"xpbar/enabled_desc", dvar = "xpbar_enabled", key = "enabled", default = 1, choices = { { "Off", 0 }, { "On", 1 } } }
	}
]]

-- in CoD and not in CoD.Shield: a mod's file can run before this one
CoD.ShieldModSettings = CoD.ShieldModSettings or {}

local MENU_NAME = "ShieldModSettingsMenu"
local DATASOURCE_NAME = "ShieldModSettingsRows"
local VISIBLE_ROWS = 10

local controller0 = Engine[@"getprimarycontroller"]()
-- the mod whose popup is open
local picked = { title = "" }

-- the saved values, a moment before anyone can open the popup: the client runs these on its next frame
CoD.Shield.ReadModSettings = function ()
	for _, mod in pairs( CoD.ShieldModSettings ) do
		for _, setting in ipairs( mod ) do
			Engine[@"exec"]( controller0, ( 'readjson %s "" %s uint64_t %d false %s' ):format( setting.dvar, setting.key, setting.default, mod.file ) )
		end
	end
end

CoD.Shield.HasModSettings = function ( folder )
	return CoD.ShieldModSettings[string.lower( folder )] ~= nil
end

CoD.Shield.OpenModSettings = function ( menu, controller, folder )
	picked = CoD.ShieldModSettings[string.lower( folder )]
	OpenPopup( menu, MENU_NAME, controller )
end

DataSources[DATASOURCE_NAME] = DataSourceHelpers.ListSetup( DATASOURCE_NAME, function ( controller )
	local rows = {}
	local mod = picked

	for _, setting in ipairs( mod ) do
		local choices = {}

		for _, choice in ipairs( setting.choices ) do
			table.insert( choices, { option = choice[1], value = choice[2], default = choice[2] == setting.default } )
		end

		table.insert( rows, CoD.OptionsUtility.CreateDvarSettings( controller, setting.name, setting.desc, setting.dvar, setting.dvar, choices, nil, function ( row, option, controller, dvar )
			CoD.OptionsUtility.UpdateInfoModels( option )

			if Engine[@"getdvarint"]( dvar ) == option.value then
				return
			end

			Engine[@"setdvar"]( dvar, option.value )
			Engine[@"exec"]( controller0, ( 'writejson "" %s %d uint64_t %s' ):format( setting.key, option.value, mod.file ) )
		end ) )
	end

	return rows
end )

---------------------------

-- the setting row of the game's custom games, which isn't always loaded
local function SliderWidget()
	if not CoD.CustomGames_SettingSliderNoCustom then
		pcall( require, "x64:49b5812d2d5d0c17" )
	end

	return CoD.CustomGames_SettingSliderNoCustom or CoD.CustomGames_SettingSliderNoCustom_Enh
end

CoD[MENU_NAME] = InheritFrom( CoD.Menu )
LUI.createMenu[MENU_NAME] = function ( controller )
	local self = CoD.Menu.NewForUIEditor( MENU_NAME, controller )
	local menu = self
	self:setClass( CoD[MENU_NAME] )
	self.soundSet = "none"
	self:setOwner( controller )
	self:setLeftRight( 0, 1, 0, 0 )
	self:setTopBottom( 0, 1, 0, 0 )
	self:playSound( "menu_open", controller )
	self.anyChildUsesUpdateState = true
	menu:addElementToPendingUpdateStateList( self )

	local popup = CoD.CommonCenteredPopup.new( menu, controller, 0, 1, 0, 0, 0, 1, 0, 0 )
	popup.TitleText:setText( ToUpper( picked.title ) )
	popup.HeaderBackground:setAlpha( 0 )
	popup.HeaderTopBar:setAlpha( 0 )
	popup.HeaderBottomBar:setAlpha( 0 )
	self:addElement( popup )
	self.CommonCenteredPopup = popup

	-- rows at the slider's own 500x60 with 5 between them, and the description under them: in the middle together
	local count = math.max( 1, math.min( #picked, VISIBLE_ROWS ) )
	local height = count * 60 + ( count - 1 ) * 5
	local top = -10 - ( height + 140 ) / 2

	local list = LUI.UIList.new( menu, controller, 15, 0, nil, false, false, false, false )
	list:setLeftRight( 0.5, 0.5, -250, 250 )
	list:setTopBottom( 0.5, 0.5, top, top + height )
	list:setAutoScaleContent( true )
	list:setVerticalCount( count )
	list:setHorizontalCount( 1 )
	list:setSpacing( 5 )
	list:setWidgetType( SliderWidget() )
	list:setAlignment( Enum[@"luialignment"][@"lui_alignment_left"] )
	if #picked > VISIBLE_ROWS and CoD.verticalCounter then
		list:setVerticalCounter( CoD.verticalCounter )
	end
	list:setDataSource( DATASOURCE_NAME )
	CoD.GridAndListUtility.SetGridScrolling( menu, list, controller )
	self:addElement( list )
	self.SettingsList = list
	list.id = "SettingsList"
	self.__defaultFocus = list

	local description = LUI.UIText.new( 0.5, 0.5, -250, 250, 0.5, 0.5, top + height + 45, top + height + 70 )
	description:setRGB( ColorSet.T8__OFF__WHITE.r, ColorSet.T8__OFF__WHITE.g, ColorSet.T8__OFF__WHITE.b )
	description:setTTF( "notosans_bold" )
	description:setAlignment( Enum[@"luialignment"][@"lui_alignment_left"] )
	description:setAlignment( Enum[@"luialignment"][@"lui_alignment_top"] )
	description:linkToElementModel( list, "desc", true, function ( model )
		local text = model:get()
		if text ~= nil then
			description:setText( text )
		end
	end )
	self:addElement( description )
	self.SettingDescription = description

	self:appendEventHandler( "input_source_changed", function ( element, event )
		event.menu = event.menu or menu
		menu:updateElementState( self, event )
	end )
	self:subscribeToModel( Engine[@"getmodelforcontroller"]( controller ).LastInput, function ( model )
		menu:updateElementState( self, {
			name = "model_validation",
			menu = menu,
			controller = controller,
			modelValue = model:get(),
			modelName = "LastInput"
		} )
	end, false )
	menu:AddButtonCallbackFunction( self, controller, Enum[@"luibutton"][@"lui_key_xbb_pscircle"], nil, function ( element, menu, controller, model )
		GoBack( self, controller )
		ClearMenuSavedState( menu )
		return true
	end, function ( element, menu, controller )
		CoD.Menu.SetButtonLabel( menu, Enum[@"luibutton"][@"lui_key_xbb_pscircle"], @"menu/back", nil, nil )
		return true
	end, false )
	popup.buttons:setModel( self.buttonModel, controller )
	if CoD.isPC then
		popup.id = "CommonCenteredPopup"
	end
	self:processEvent( {
		name = "menu_loaded",
		controller = controller
	} )
	if CoD.isPC and ( IsKeyboard( controller ) or self.ignoreCursor ) then
		self:restoreState( controller )
	end
	LUI.OverrideFunction_CallOriginalSecond( self, "close", CoD[MENU_NAME].__onClose )
	return self
end

CoD[MENU_NAME].__resetProperties = function ( self )
end

CoD[MENU_NAME].__clipsPerState = {
	DefaultState = {
		DefaultClip = function ( self )
			self:__resetProperties()
			self:setupElementClipCounter( 0 )
		end
	}
}

CoD[MENU_NAME].__onClose = function ( self )
	self.CommonCenteredPopup:close()
	self.SettingsList:close()
	self.SettingDescription:close()
end
