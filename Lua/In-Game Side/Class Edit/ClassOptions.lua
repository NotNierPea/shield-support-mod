--[[
		.\hksc.exe ".\Lua\In-Game Side\Class Edit\ClassOptions.lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Game\ClassOptions.luac"
]]

---------------------------

-- What's inside Edit Class's Copy and Reset to Default popups. The game's own file for it (x64:1b972db03c42bde) is only in
-- the frontend, so they opened empty. Under the game's names, its popups look for them

if CoD.isFrontend or CoD.systemOverlay_ClassOptionsFrame then
	return
end

if Engine[@"currentsessionmode"]() ~= Enum[@"emodes"][@"mode_multiplayer"] then
	return
end

-- what the game does after making any widget
local function finish( self, menu, controller )
	LUI.OverrideFunction_CallOriginalSecond( self, "close", self.__onClose )
	if PostLoadFunc then
		PostLoadFunc( self, controller, menu )
	end
	return self
end

local function newWidget( name, ... )
	local self = LUI.UIElement.new( ... )
	self:setClass( CoD[name] )
	self.id = name
	self.soundSet = "default"
	self.onlyChildrenFocusable = true
	self.anyChildUsesUpdateState = true
	return self
end

---------------------------

if not CoD.List1ButtonChooseClass then
	local Button = InheritFrom( LUI.UIElement )
	CoD.List1ButtonChooseClass = Button
	Button.__defaultWidth = 385
	Button.__defaultHeight = 43

	Button.new = function ( menu, controller, ... )
		local self = newWidget( "List1ButtonChooseClass", ... )
		self.soundSet = "none"

		local button = CoD.CommonListButtonGenericInternal.new( menu, controller, 0, 1, 0, 0, 0, 0, 0, 43 )
		button:linkToElementModel( self, "customClassName", true, function ( model )
			local name = model:get()
			if name ~= nil then
				button.Title2:setText( ConvertToUpperString( CoD.BaseUtility.LocalizeIfXHash( name ) ) )
			end
		end )
		self:addElement( button )
		self.ButtonGeneric = button
		button.id = "ButtonGeneric"
		self.__defaultFocus = button
		return finish( self, menu, controller )
	end

	Button.__onClose = function ( self )
		self.ButtonGeneric:close()
	end
end

---------------------------

local SELECT = Enum[@"luibutton"][@"lui_key_xba_pscross"]
local LEFT = Enum[@"luialignment"][@"lui_alignment_left"]

local Layout = InheritFrom( LUI.UIElement )
CoD.systemOverlay_Layout_ClassOptions = Layout
Layout.__defaultWidth = 1920
Layout.__defaultHeight = 480

Layout.new = function ( menu, controller, ... )
	local self = newWidget( "systemOverlay_Layout_ClassOptions", ... )

	local title = LUI.UIText.new( 0, 0, 632, 1632, 0, 0, 15, 60 )
	title:setRGB( ColorSet.T8__BEIGE__HEADER.r, ColorSet.T8__BEIGE__HEADER.g, ColorSet.T8__BEIGE__HEADER.b )
	title:setTTF( "ttmussels_demibold" )
	title:setLetterSpacing( 6 )
	title:setAlignment( LEFT )
	title:linkToElementModel( self, "title", true, function ( model )
		local words = model:get()
		if words ~= nil then
			title:setText( words )
		end
	end )
	self:addElement( title )
	self.title = title

	local text = LUI.UIElement.new( 0, 0, 633, 1825, 0, 0, 62, 88 )
	text.text = LUI.UIText.new( 0, 1, 0, 0, 0, 0, 0, 24 )
	text.text:setTTF( "dinnext_regular" )
	text.text:setAlignment( LEFT )
	text:addElement( text.text )
	text:linkToElementModel( self, "description", true, function ( model )
		local words = model:get()
		if words ~= nil then
			text.text:setText( words )
		end
	end )
	self:addElement( text )
	self.text = text

	-- two columns, so all 12 classes fit without scrolling
	local options = LUI.UIList.new( menu, controller, 4, 0, nil, true, false, false, false )
	options:setLeftRight( 0, 0, 633, 1407 )
	options:setTopBottom( 0, 0, 113, 391 )
	options:setWidgetType( CoD.List1ButtonChooseClass )
	options:setHorizontalCount( 2 )
	options:setVerticalCount( 6 )
	options:setSpacing( 4 )
	options:setAlignment( LEFT )
	options:linkToElementModel( self, "listDatasource", true, function ( model )
		local list = model:get()
		if list ~= nil then
			options:setDataSource( list )
		end
	end )
	options:registerEventHandler( "gain_focus", function ( element, event )
		local result = nil
		if element.gainFocus then
			result = element:gainFocus( event )
		elseif element.super.gainFocus then
			result = element.super:gainFocus( event )
		end
		CoD.Menu.UpdateButtonShownState( element, menu, controller, SELECT )
		return result
	end )
	menu:AddButtonCallbackFunction( options, controller, SELECT, "ui_confirm", function ( element, menu, controller )
		if not IsDisabled( element, controller ) then
			ProcessClassOptionAction( self, element, controller, menu )
			return true
		end
	end, function ( element, menu, controller )
		if IsDisabled( element, controller ) then
			return false
		end
		CoD.Menu.SetButtonLabel( menu, SELECT, @"menu/select", nil, "ui_confirm" )
		return true
	end, false )
	self:addElement( options )
	self.options = options
	options.id = "options"
	self.__defaultFocus = options
	return finish( self, menu, controller )
end

Layout.__onClose = function ( self )
	self.title:close()
	self.text:close()
	self.options:close()
end

---------------------------

local Frame = InheritFrom( LUI.UIElement )
CoD.systemOverlay_ClassOptionsFrame = Frame
Frame.__defaultWidth = 1920
Frame.__defaultHeight = 480

Frame.new = function ( menu, controller, ... )
	local self = newWidget( "systemOverlay_ClassOptionsFrame", ... )
	local foreground = CoD.systemOverlay_Layout_ClassOptions.new( menu, controller, 0.5, 0.5, -960, 960, 0, 1, 0, 0 )
	foreground:linkToElementModel( self, nil, false, function ( model )
		foreground:setModel( model, controller )
	end )
	self:addElement( foreground )
	self.foreground = foreground
	foreground.id = "foreground"
	self.__defaultFocus = foreground
	return finish( self, menu, controller )
end

Frame.__onClose = function ( self )
	self.foreground:close()
end
