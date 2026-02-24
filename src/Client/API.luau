--[=[
	@class ITDVClient
	
	API principal do cliente para ITDV
]=]

local Config = require(script.Parent.Parent.Shared.Config)
local EventBus = require(script.Parent.Parent.Shared.EventBus)
local Logger = require(script.Parent.Parent.Shared.Logger)
local Constants = require(script.Parent.Parent.Shared.Constants)

local ITDVClient = {
	Config = Config,
	EventBus = EventBus,
	Logger = Logger,
	Started = false,
	_services = {},
	_uiOpen = false,
}

--[=[
	Inicia o cliente ITDV
	
	@param config Config.ConfigData?
	@return boolean, string?
]=]
function ITDVClient:Start(config: any?): (boolean, string?)
	if self.Started then
		return false, "ITDV Client já foi iniciado"
	end
	
	-- Configurar
	if config then
		local success, err = self.Config:Update(config)
		if not success then
			return false, "Erro ao configurar ITDV: " .. (err or "desconhecido")
		end
	end
	
	-- Validar configuração
	local valid, err = self.Config:Validate()
	if not valid then
		return false, "Configuração inválida: " .. (err or "desconhecido")
	end
	
	-- Configurar logger
	self.Logger:Configure({
		debugMode = self.Config:Get("Debug") or false,
		logLevel = self.Config:Get("Debug") and "DEBUG" or "INFO",
		prefix = "[ITDV Client]",
	})
	
	self.Logger:Info("Iniciando ITDV Client...")
	
	-- Inicializar serviços
	self:_initializeServices()
	
	self.Started = true
	self.Logger:Info("ITDV Client iniciado com sucesso")
	
	return true
end

--[=[
	Para o cliente ITDV
	
	@return void
]=]
function ITDVClient:Stop(): ()
	if not self.Started then
		return
	end
	
	self.Logger:Info("Parando ITDV Client...")
	
	-- Fechar UI se aberta
	if self._uiOpen then
		self:SetOpen(false)
	end
	
	-- Limpar serviços
	for serviceName, service in pairs(self._services) do
		if service.Stop then
			pcall(service.Stop, service)
		end
	end
	
	self._services = {}
	self.Started = false
	
	self.Logger:Info("ITDV Client parado")
end

--[=[
	Abre a interface de ITDV
	
	@return void
]=]
function ITDVClient:SetOpen(open: boolean): ()
	if self._uiOpen == open then
		return
	end
	
	self._uiOpen = open
	self.Logger:Debug("UI %s", open and "aberta" or "fechada")
	
	if open then
		self.EventBus:Emit("UIOpened")
	else
		self.EventBus:Emit("UIClosed")
	end
end

--[=[
	Alterna a interface de ITDV
	
	@return void
]=]
function ITDVClient:ToggleOpen(): ()
	self:SetOpen(not self._uiOpen)
end

--[=[
	Verifica se a interface está aberta
	
	@return boolean
]=]
function ITDVClient:IsOpen(): boolean
	return self._uiOpen
end

--[=[
	Registra um serviço
	
	@param name string
	@param service any
	@return void
]=]
function ITDVClient:RegisterService(name: string, service: any): ()
	if not name or type(name) ~= "string" then
		error("Nome do serviço deve ser uma string")
	end
	
	if not service then
		error("Serviço não pode ser nil")
	end
	
	self._services[name] = service
	self.Logger:Debug("Serviço registrado: %s", name)
end

--[=[
	Obtém um serviço
	
	@param name string
	@return any?
]=]
function ITDVClient:GetService(name: string): any?
	return self._services[name]
end

--[=[
	Verifica se um serviço está registrado
	
	@param name string
	@return boolean
]=]
function ITDVClient:HasService(name: string): boolean
	return self._services[name] ~= nil
end

--[=[
	Obtém todos os serviços
	
	@return { [string]: any }
]=]
function ITDVClient:GetServices(): { [string]: any }
	return self._services
end

--[=[
	Inicializa serviços padrão
	
	@return void
]=]
function ITDVClient:_initializeServices(): ()
	self.Logger:Debug("Inicializando serviços padrão...")
	
	-- Serviços serão adicionados aqui
	-- Por exemplo: Avatar Manager, UI Manager, etc.
end

--[=[
	Obtém informações de debug
	
	@return { started: boolean, uiOpen: boolean, config: any, services: { string } }
]=]
function ITDVClient:GetDebugInfo(): { started: boolean, uiOpen: boolean, config: any, services: { string } }
	local serviceNames = {}
	for name in pairs(self._services) do
		table.insert(serviceNames, name)
	end
	
	return {
		started = self.Started,
		uiOpen = self._uiOpen,
		config = self.Config:Get(),
		services = serviceNames,
	}
end

return ITDVClient
