--[[
		.\hksc.exe ".\Lua\Frontend Side\Challenges\CallingCardWidgets.lua" -o "C:\Program Files (x86)\Call of Duty Black Ops 4\project-bo4\internals\T8ShieldSupport\Lua\Frontend\CallingCardWidgets.luac"
]]

---------------------------

--[[
	Our animated calling cards, in the menus and in a match: the support fastfile's gamedata/shield/calling_card_layers.csv,
	a row a layer in their order (card id, image, left, right, top, bottom on the card's 960x240, columns, rows and frames a
	second of its sheet, 0 for a still one). An animated card of the game is a widget of the name of its background's image,
	CoD[<image>] (SetCallingCardForWidget), its moving parts sheets with the uie_flipbook material: ours are made so from
	the table.
]]
local CARD_TABLE = "gamedata/shield/calling_cards.csv"
local LAYER_TABLE = "gamedata/shield/calling_card_layers.csv"
local WIDTH = 960
local HEIGHT = 240

local function Cell( name, row, column )
	return Engine[@"tablelookupgetcolumnvalueforrow"]( name, row, column )
end

local function RowCount( name )
	return tonumber( Engine[@"gettablerowcount"]( name ) ) or 0
end

local function ReadLayers()
	local layers = {}
	for row = 0, RowCount( LAYER_TABLE ) - 1, 1 do
		local id = tonumber( Cell( LAYER_TABLE, row, 0 ) )
		if id ~= nil then
			local numbers = {}
			for column = 2, 8, 1 do
				numbers[column] = tonumber( Cell( LAYER_TABLE, row, column ) ) or 0
			end
			layers[id] = layers[id] or {}
			table.insert( layers[id], {
				image = Engine[@"converttoxhash"]( Cell( LAYER_TABLE, row, 1 ) ),
				left = numbers[2],
				right = numbers[3],
				top = numbers[4],
				bottom = numbers[5],
				columns = numbers[6],
				rows = numbers[7],
				fps = numbers[8]
			} )
		end
	end
	return layers
end

local function NewCardClass( layers )
	local class = InheritFrom( LUI.UIElement )
	class.__defaultWidth = WIDTH
	class.__defaultHeight = HEIGHT
	class.new = function ( menu, controller, left, right, leftOffset, rightOffset, top, bottom, topOffset, bottomOffset )
		local self = LUI.UIElement.new( left, right, leftOffset, rightOffset, top, bottom, topOffset, bottomOffset )
		self:setClass( class )
		self.id = "ShieldCallingCard"
		self.soundSet = "default"

		-- black under the layers
		local backing = LUI.UIImage.new( 0, 0, 0, WIDTH, 0, 0, 0, HEIGHT )
		backing:setRGB( 0, 0, 0 )
		self:addElement( backing )

		for _, layer in ipairs( layers ) do
			local image = LUI.UIImage.new( 0, 0, layer.left, layer.right, 0, 0, layer.top, layer.bottom )
			image:setImage( RegisterImage( layer.image ) )
			if layer.columns > 0 then
				image:setMaterial( LUI.UIImage.GetCachedMaterial( @"uie_flipbook" ) )
				image:setShaderVector( 0, layer.columns, layer.rows, 0, 0 )
				image:setShaderVector( 1, layer.fps, 0, 0, 0 )
			end
			self:addElement( image )
		end

		return self
	end
	return class
end

-- the cards' widgets under their backgrounds' images, the values the game's table gives; false while one is no background yet
local registered = {}
local function Register()
	local layers = nil
	local all = true
	for row = 0, RowCount( CARD_TABLE ) - 1, 1 do
		local id = tonumber( Cell( CARD_TABLE, row, 0 ) )
		if id ~= nil and not registered[id] then
			layers = layers or ReadLayers()
			local image = layers[id] and Engine[@"tablelookup"]( CoD.backgroundsTable, 3, 1, id )
			if image ~= nil and image ~= false and image ~= "" and image ~= @"hash_0" then
				CoD[image] = NewCardClass( layers[id] )
				registered[id] = true
			elseif layers[id] then
				all = false
			end
		end
	end
	return all
end

-- the table is extended by shield-client once the support fastfile is there: tried again until it is
local done = false
local function TryRegister()
	if not done and CoD.backgroundsTable and InheritFrom and LUI and LUI.UIElement then
		local ok, all = pcall( Register )
		done = ok and all
		if not ok then
			Engine[@"printinfo"]( 0, "[shield] calling cards: widgets not made: " .. tostring( all ) .. "\n" )
		end
	end
end

CoD.ShieldRegisterCallingCards = TryRegister
TryRegister()

if not CoD.ShieldCallingCardsRequire then
	CoD.ShieldCallingCardsRequire = true
	local GameRequire = require
	require = function ( ... )
		local result = GameRequire( ... )
		CoD.ShieldRegisterCallingCards()
		return result
	end
end
