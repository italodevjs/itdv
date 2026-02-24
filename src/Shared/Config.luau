--[=[
	@class Config
	
	Sistema de configuração centralizado para ITDV
]=]

local Constants = require(script.Parent.Constants)
local Utils = require(script.Parent.Utils)
local Validators = require(script.Parent.Validators)

export type ConfigData = {
	Theme: any?,
	DataStoreEnabled: boolean?,
	AvatarSavingAllowed: boolean?,
	MaxAccessories: number?,
	MaxSavedAvatars: number?,
	EnableUGC: boolean?,
	EnableFeatured: boolean?,
	HiddenCoreGui: { string }?,
	EditModes: { string }?,
	Debug: boolean?,
}

local DEFAULT_CONFIG: ConfigData = {
	Theme = nil,
	DataStoreEnabled = true,
	AvatarSavingAllowed = true,
	MaxAccessories = Constants.DEFAULT_MAX_ACCESSORIES,
	MaxSavedAvatars = Constants.DEFAULT_MAX_SAVED_AVATARS,
	EnableUGC = true,
	EnableFeatured = true,
	HiddenCoreGui = { "PlayerList", "Captures", "Emotes", "TouchControls" },
	EditModes = { Constants.EDIT_MODES.MARKETPLACE, Constants.EDIT_MODES.INVENTORY, Constants.EDIT_MODES.CUSTOMIZE },
	Debug = false,
}

local Config = {
	_data = Utils.DeepClone(DEFAULT_CONFIG),
	_watchers = {},
}

--[=[
	Obtém o valor de uma configuração
	
	@param key string
	@return any
]=]
function Config:Get(key: string?): any
	if key then
		return self._data[key]
	end
	
	return Utils.DeepClone(self._data)
end

--[=[
	Define o valor de uma configuração
	
	@param key string
	@param value any
	@return boolean, string?
]=]
function Config:Set(key: string, value: any): (boolean, string?)
	if not key or type(key) ~= "string" then
		return false, "Chave de configuração inválida"
	end
	
	-- Validações específicas
	if key == "MaxAccessories" and (type(value) ~= "number" or value < 1) then
		return false, "MaxAccessories deve ser um número positivo"
	end
	
	if key == "MaxSavedAvatars" and (type(value) ~= "number" or value < 1) then
		return false, "MaxSavedAvatars deve ser um número positivo"
	end
	
	if key == "Theme" and value and not Validators.IsValidThemeConfig(value) then
		return false, "Configuração de tema inválida"
	end
	
	local oldValue = self._data[key]
	self._data[key] = value
	
	-- Notificar watchers
	self:_notifyWatchers(key, value, oldValue)
	
	return true
end

--[=[
	Atualiza múltiplas configurações
	
	@param newConfig ConfigData
	@return boolean, string?
]=]
function Config:Update(newConfig: ConfigData): (boolean, string?)
	if type(newConfig) ~= "table" then
		return false, "Configuração deve ser uma tabela"
	end
	
	-- Validar todas as configurações antes de aplicar
	for key, value in pairs(newConfig) do
		local success, err = self:Set(key, value)
		if not success then
			return false, err
		end
	end
	
	return true
end

--[=[
	Reset para configurações padrão
	
	@return void
]=]
function Config:Reset(): ()
	self._data = Utils.DeepClone(DEFAULT_CONFIG)
	self:_notifyAllWatchers()
end

--[=[
	Observa mudanças em uma configuração
	
	@param key string
	@param callback function
	@return function (unwatch)
]=]
function Config:Watch(key: string, callback: (newValue: any, oldValue: any) -> ()): () -> ()
	if not self._watchers[key] then
		self._watchers[key] = {}
	end
	
	table.insert(self._watchers[key], callback)
	
	-- Retornar função para desinscrever
	return function()
		local watchers = self._watchers[key]
		for i, watcher in ipairs(watchers) do
			if watcher == callback then
				table.remove(watchers, i)
				break
			end
		end
	end
end

--[=[
	Notifica watchers de uma configuração
	
	@param key string
	@param newValue any
	@param oldValue any
	@return void
]=]
function Config:_notifyWatchers(key: string, newValue: any, oldValue: any): ()
	if not self._watchers[key] then
		return
	end
	
	for _, callback in ipairs(self._watchers[key]) do
		pcall(callback, newValue, oldValue)
	end
end

--[=[
	Notifica todos os watchers
	
	@return void
]=]
function Config:_notifyAllWatchers(): ()
	for key in pairs(self._watchers) do
		self:_notifyWatchers(key, self._data[key], nil)
	end
end

--[=[
	Valida toda a configuração
	
	@return boolean, string?
]=]
function Config:Validate(): (boolean, string?)
	-- Validar Theme se presente
	if self._data.Theme and not Validators.IsValidThemeConfig(self._data.Theme) then
		return false, "Configuração de tema inválida"
	end
	
	-- Validar MaxAccessories
	if type(self._data.MaxAccessories) ~= "number" or self._data.MaxAccessories < 1 then
		return false, "MaxAccessories deve ser um número positivo"
	end
	
	-- Validar MaxSavedAvatars
	if type(self._data.MaxSavedAvatars) ~= "number" or self._data.MaxSavedAvatars < 1 then
		return false, "MaxSavedAvatars deve ser um número positivo"
	end
	
	-- Validar DataStoreEnabled
	if type(self._data.DataStoreEnabled) ~= "boolean" then
		return false, "DataStoreEnabled deve ser um booleano"
	end
	
	-- Validar AvatarSavingAllowed
	if type(self._data.AvatarSavingAllowed) ~= "boolean" then
		return false, "AvatarSavingAllowed deve ser um booleano"
	end
	
	return true
end

--[=[
	Exporta configuração como JSON string
	
	@return string
]=]
function Config:Export(): string
	local success, result = pcall(function()
		return game:GetService("HttpService"):JSONEncode(self._data)
	end)
	
	if success then
		return result
	end
	
	return "{}"
end

--[=[
	Importa configuração de JSON string
	
	@param jsonString string
	@return boolean, string?
]=]
function Config:Import(jsonString: string): (boolean, string?)
	if type(jsonString) ~= "string" then
		return false, "JSON string inválido"
	end
	
	local success, result = pcall(function()
		return game:GetService("HttpService"):JSONDecode(jsonString)
	end)
	
	if not success then
		return false, "Erro ao decodificar JSON"
	end
	
	return self:Update(result)
end

return Config
