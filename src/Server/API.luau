--[=[
	@class ITDVServer
	
	API principal do servidor para ITDV
]=]

local Config = require(script.Parent.Parent.Shared.Config)
local EventBus = require(script.Parent.Parent.Shared.EventBus)
local Logger = require(script.Parent.Parent.Shared.Logger)
local Constants = require(script.Parent.Parent.Shared.Constants)

local ITDVServer = {
	Config = Config,
	EventBus = EventBus,
	Logger = Logger,
	Started = false,
	_services = {},
}

--[=[
	Inicia o servidor ITDV
	
	@param config Config.ConfigData?
	@return boolean, string?
]=]
function ITDVServer:Start(config: any?): (boolean, string?)
	if self.Started then
		return false, "ITDV Server já foi iniciado"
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
		prefix = "[ITDV Server]",
	})
	
	self.Logger:Info("Iniciando ITDV Server...")
	
	-- Inicializar serviços
	self:_initializeServices()
	
	self.Started = true
	self.Logger:Info("ITDV Server iniciado com sucesso")
	self.EventBus:Emit(Constants.EVENTS.AVATAR_UPDATED)
	
	return true
end

--[=[
	Para o servidor ITDV
	
	@return void
]=]
function ITDVServer:Stop(): ()
	if not self.Started then
		return
	end
	
	self.Logger:Info("Parando ITDV Server...")
	
	-- Limpar serviços
	for serviceName, service in pairs(self._services) do
		if service.Stop then
			pcall(service.Stop, service)
		end
	end
	
	self._services = {}
	self.Started = false
	
	self.Logger:Info("ITDV Server parado")
end

--[=[
	Registra um serviço
	
	@param name string
	@param service any
	@return void
]=]
function ITDVServer:RegisterService(name: string, service: any): ()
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
function ITDVServer:GetService(name: string): any?
	return self._services[name]
end

--[=[
	Verifica se um serviço está registrado
	
	@param name string
	@return boolean
]=]
function ITDVServer:HasService(name: string): boolean
	return self._services[name] ~= nil
end

--[=[
	Obtém todos os serviços
	
	@return { [string]: any }
]=]
function ITDVServer:GetServices(): { [string]: any }
	return self._services
end

--[=[
	Inicializa serviços padrão
	
	@return void
]=]
function ITDVServer:_initializeServices(): ()
	self.Logger:Debug("Inicializando serviços padrão...")
	
	-- Serviços serão adicionados aqui
	-- Por exemplo: DataStore Service, Avatar Service, etc.
end

--[=[
	Obtém informações de debug
	
	@return { started: boolean, config: any, services: { string }, logs: { any } }
]=]
function ITDVServer:GetDebugInfo(): { started: boolean, config: any, services: { string }, logs: { any } }
	local serviceNames = {}
	for name in pairs(self._services) do
		table.insert(serviceNames, name)
	end
	
	return {
		started = self.Started,
		config = self.Config:Get(),
		services = serviceNames,
		logs = self.Logger:GetHistory("DEBUG", 50),
	}
end

return ITDVServer
