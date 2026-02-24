--[=[
	@class Validators
	
	Funções de validação para dados do ITDV
]=]

local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)

local Validators = {}

--[=[
	Valida se um número está dentro dos limites de escala
	
	@param scale number
	@param limitsKey string
	@return boolean
]=]
function Validators.IsValidScale(scale: number, limitsKey: string): boolean
	if not Constants.SCALE_LIMITS[limitsKey] then
		return false
	end
	
	local limits = Constants.SCALE_LIMITS[limitsKey]
	return scale >= limits.Min and scale <= limits.Max
end

--[=[
	Valida se um avatar tem acessórios demais
	
	@param accessories { number }
	@param maxAccessories number
	@return boolean
]=]
function Validators.IsValidAccessoryCount(accessories: { number }, maxAccessories: number): boolean
	return #accessories <= maxAccessories
end

--[=[
	Valida se um ID de usuário é válido
	
	@param userId number
	@return boolean
]=]
function Validators.IsValidUserId(userId: number): boolean
	return type(userId) == "number" and userId > 0
end

--[=[
	Valida se um ID de item é válido
	
	@param itemId number
	@return boolean
]=]
function Validators.IsValidItemId(itemId: number): boolean
	return type(itemId) == "number" and itemId > 0
end

--[=[
	Valida se uma cor é válida
	
	@param color Color3
	@return boolean
]=]
function Validators.IsValidColor(color: any): boolean
	return typeof(color) == "Color3"
end

--[=[
	Valida dados de avatar
	
	@param avatarData AvatarData
	@return boolean, string?
]=]
function Validators.IsValidAvatarData(avatarData: any): (boolean, string?)
	if type(avatarData) ~= "table" then
		return false, "Avatar data deve ser uma tabela"
	end
	
	-- Validar UserId
	if not Validators.IsValidUserId(avatarData.UserId) then
		return false, "UserId inválido"
	end
	
	-- Validar Scales
	if type(avatarData.Scales) == "table" then
		for scaleKey, scaleValue in pairs(avatarData.Scales) do
			if not Validators.IsValidScale(scaleValue, scaleKey) then
				return false, "Escala inválida para " .. scaleKey
			end
		end
	end
	
	-- Validar Colors
	if type(avatarData.Colors) == "table" then
		for _, color in pairs(avatarData.Colors) do
			if not Validators.IsValidColor(color) then
				return false, "Cor inválida"
			end
		end
	end
	
	-- Validar Accessories
	if type(avatarData.Accessories) == "table" then
		if not Validators.IsValidAccessoryCount(avatarData.Accessories, Constants.DEFAULT_MAX_ACCESSORIES) then
			return false, "Limite máximo de acessórios excedido"
		end
		
		for _, accessoryId in ipairs(avatarData.Accessories) do
			if not Validators.IsValidItemId(accessoryId) then
				return false, "ID de acessório inválido"
			end
		end
	end
	
	return true
end

--[=[
	Valida query de busca
	
	@param query SearchQuery
	@return boolean, string?
]=]
function Validators.IsValidSearchQuery(query: any): (boolean, string?)
	if type(query) ~= "table" then
		return false, "Query deve ser uma tabela"
	end
	
	-- Validar Limit
	if query.Limit and (type(query.Limit) ~= "number" or query.Limit < 1 or query.Limit > Constants.DEFAULT_MAX_SEARCH_RESULTS) then
		return false, "Limit deve estar entre 1 e " .. Constants.DEFAULT_MAX_SEARCH_RESULTS
	end
	
	-- Validar Offset
	if query.Offset and (type(query.Offset) ~= "number" or query.Offset < 0) then
		return false, "Offset deve ser não-negativo"
	end
	
	-- Validar SortBy
	if query.SortBy then
		local validSortOptions = {
			[Constants.SORT_OPTIONS.NAME] = true,
			[Constants.SORT_OPTIONS.PRICE] = true,
			[Constants.SORT_OPTIONS.NEWEST] = true,
			[Constants.SORT_OPTIONS.POPULAR] = true,
		}
		
		if not validSortOptions[query.SortBy] then
			return false, "SortBy inválido"
		end
	end
	
	-- Validar SortOrder
	if query.SortOrder then
		local validSortOrders = {
			[Constants.SORT_ORDERS.ASCENDING] = true,
			[Constants.SORT_ORDERS.DESCENDING] = true,
		}
		
		if not validSortOrders[query.SortOrder] then
			return false, "SortOrder inválido"
		end
	end
	
	-- Validar MinPrice e MaxPrice
	if query.MinPrice and (type(query.MinPrice) ~= "number" or query.MinPrice < 0) then
		return false, "MinPrice deve ser não-negativo"
	end
	
	if query.MaxPrice and (type(query.MaxPrice) ~= "number" or query.MaxPrice < 0) then
		return false, "MaxPrice deve ser não-negativo"
	end
	
	if query.MinPrice and query.MaxPrice and query.MinPrice > query.MaxPrice then
		return false, "MinPrice não pode ser maior que MaxPrice"
	end
	
	return true
end

--[=[
	Valida configuração de tema
	
	@param theme ThemeConfig
	@return boolean, string?
]=]
function Validators.IsValidThemeConfig(theme: any): (boolean, string?)
	if type(theme) ~= "table" then
		return false, "Theme deve ser uma tabela"
	end
	
	-- Validar Colors
	if type(theme.Colors) == "table" then
		for _, color in pairs(theme.Colors) do
			if not Validators.IsValidColor(color) then
				return false, "Cor inválida na configuração de tema"
			end
		end
	end
	
	return true
end

--[=[
	Sanitiza string de entrada
	
	@param input string
	@param maxLength number
	@return string
]=]
function Validators.SanitizeString(input: string, maxLength: number?): string
	if type(input) ~= "string" then
		return ""
	end
	
	maxLength = maxLength or 256
	
	-- Remover caracteres de controle
	local sanitized = input:gsub("[\0-\31]", "")
	
	-- Limitar comprimento
	if #sanitized > maxLength then
		sanitized = sanitized:sub(1, maxLength)
	end
	
	return sanitized
end

--[=[
	Valida nome de avatar
	
	@param name string
	@return boolean, string?
]=]
function Validators.IsValidAvatarName(name: string): (boolean, string?)
	if type(name) ~= "string" then
		return false, "Nome deve ser uma string"
	end
	
	if #name < 1 or #name > 50 then
		return false, "Nome deve ter entre 1 e 50 caracteres"
	end
	
	if not name:match("^[%w%s%-_]+$") then
		return false, "Nome contém caracteres inválidos"
	end
	
	return true
end

return Validators
