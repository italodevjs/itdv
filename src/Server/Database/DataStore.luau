--[=[
	@class DataStoreService
	
	Serviço de persistência de dados usando DataStore
]=]

local DataStoreService = game:GetService("DataStoreService")
local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)

local DataStore = {
	_stores = {},
	_enabled = true,
	_retryAttempts = 3,
	_retryDelay = 1,
}

--[=[
	Inicializa o serviço de DataStore
	
	@param enabled boolean
	@return void
]=]
function DataStore:Initialize(enabled: boolean): ()
	self._enabled = enabled
	
	if not enabled then
		Logger:Warn("DataStore desativado")
		return
	end
	
	Logger:Info("DataStore inicializado")
end

--[=[
	Obtém ou cria um DataStore
	
	@param name string
	@return DataStore?
]=]
function DataStore:_getStore(name: string): any?
	if not self._enabled then
		return nil
	end
	
	if not self._stores[name] then
		local success, store = pcall(function()
			return DataStoreService:GetDataStore(name)
		end)
		
		if not success then
			Logger:Error("Erro ao obter DataStore %s: %s", name, tostring(store))
			return nil
		end
		
		self._stores[name] = store
	end
	
	return self._stores[name]
end

--[=[
	Salva dados com retry automático
	
	@param storeName string
	@param key string
	@param data any
	@return boolean, string?
]=]
function DataStore:SaveData(storeName: string, key: string, data: any): (boolean, string?)
	if not self._enabled then
		Logger:Warn("Tentativa de salvar dados com DataStore desativado")
		return false, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return false, "Falha ao obter DataStore"
	end
	
	for attempt = 1, self._retryAttempts do
		local success, err = pcall(function()
			store:SetAsync(key, data)
		end)
		
		if success then
			Logger:Debug("Dados salvos: %s/%s", storeName, key)
			return true
		end
		
		Logger:Warn("Erro ao salvar dados (tentativa %d/%d): %s", attempt, self._retryAttempts, tostring(err))
		
		if attempt < self._retryAttempts then
			task.wait(self._retryDelay)
		end
	end
	
	return false, "Falha ao salvar dados após " .. self._retryAttempts .. " tentativas"
end

--[=[
	Carrega dados com retry automático
	
	@param storeName string
	@param key string
	@return any?, string?
]=]
function DataStore:LoadData(storeName: string, key: string): (any?, string?)
	if not self._enabled then
		Logger:Warn("Tentativa de carregar dados com DataStore desativado")
		return nil, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return nil, "Falha ao obter DataStore"
	end
	
	for attempt = 1, self._retryAttempts do
		local success, data = pcall(function()
			return store:GetAsync(key)
		end)
		
		if success then
			Logger:Debug("Dados carregados: %s/%s", storeName, key)
			return data
		end
		
		Logger:Warn("Erro ao carregar dados (tentativa %d/%d): %s", attempt, self._retryAttempts, tostring(data))
		
		if attempt < self._retryAttempts then
			task.wait(self._retryDelay)
		end
	end
	
	return nil, "Falha ao carregar dados após " .. self._retryAttempts .. " tentativas"
end

--[=[
	Remove dados
	
	@param storeName string
	@param key string
	@return boolean, string?
]=]
function DataStore:RemoveData(storeName: string, key: string): (boolean, string?)
	if not self._enabled then
		return false, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return false, "Falha ao obter DataStore"
	end
	
	local success, err = pcall(function()
		store:RemoveAsync(key)
	end)
	
	if success then
		Logger:Debug("Dados removidos: %s/%s", storeName, key)
		return true
	end
	
	Logger:Error("Erro ao remover dados: %s", tostring(err))
	return false, "Falha ao remover dados"
end

--[=[
	Incrementa um valor numérico
	
	@param storeName string
	@param key string
	@param delta number
	@return number?, string?
]=]
function DataStore:IncrementAsync(storeName: string, key: string, delta: number): (number?, string?)
	if not self._enabled then
		return nil, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return nil, "Falha ao obter DataStore"
	end
	
	local success, result = pcall(function()
		return store:IncrementAsync(key, delta)
	end)
	
	if success then
		Logger:Debug("Valor incrementado: %s/%s = %d", storeName, key, result)
		return result
	end
	
	Logger:Error("Erro ao incrementar valor: %s", tostring(result))
	return nil, "Falha ao incrementar valor"
end

--[=[
	Atualiza dados com função de transformação
	
	@param storeName string
	@param key string
	@param transformFunc function
	@return any?, string?
]=]
function DataStore:UpdateAsync(storeName: string, key: string, transformFunc: (any) -> any): (any?, string?)
	if not self._enabled then
		return nil, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return nil, "Falha ao obter DataStore"
	end
	
	local success, result = pcall(function()
		return store:UpdateAsync(key, transformFunc)
	end)
	
	if success then
		Logger:Debug("Dados atualizados: %s/%s", storeName, key)
		return result
	end
	
	Logger:Error("Erro ao atualizar dados: %s", tostring(result))
	return nil, "Falha ao atualizar dados"
end

--[=[
	Obtém todas as chaves de um DataStore
	
	@param storeName string
	@return { string }?, string?
]=]
function DataStore:GetKeys(storeName: string): ({ string }?, string?)
	if not self._enabled then
		return nil, "DataStore desativado"
	end
	
	local store = self:_getStore(storeName)
	if not store then
		return nil, "Falha ao obter DataStore"
	end
	
	local success, cursor = pcall(function()
		return store:ListKeysAsync()
	end)
	
	if not success then
		Logger:Error("Erro ao listar chaves: %s", tostring(cursor))
		return nil, "Falha ao listar chaves"
	end
	
	local keys = {}
	
	while true do
		local pageKeys = cursor:GetCurrentPage()
		
		for _, key in ipairs(pageKeys) do
			table.insert(keys, key.KeyName)
		end
		
		if cursor:IsFinished() then
			break
		end
		
		cursor:AdvanceToNextPageAsync()
	end
	
	Logger:Debug("Chaves listadas: %s (%d chaves)", storeName, #keys)
	return keys
end

--[=[
	Limpa todos os dados de um DataStore
	
	@param storeName string
	@return boolean, string?
]=]
function DataStore:Clear(storeName: string): (boolean, string?)
	if not self._enabled then
		return false, "DataStore desativado"
	end
	
	local keys, err = self:GetKeys(storeName)
	if not keys then
		return false, err
	end
	
	for _, key in ipairs(keys) do
		self:RemoveData(storeName, key)
	end
	
	Logger:Info("DataStore %s limpo", storeName)
	return true
end

return DataStore
