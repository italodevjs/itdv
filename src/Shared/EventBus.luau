--[=[
	@class EventBus
	
	Sistema de eventos centralizado para ITDV
]=]

local Utils = require(script.Parent.Utils)

export type EventListener = (...any) -> ()
export type EventConnection = {
	Connected: boolean,
	Disconnect: (self: EventConnection) -> (),
}

local EventBus = {
	_listeners = {},
	_eventHistory = {},
	_maxHistorySize = 100,
}

--[=[
	Registra um listener para um evento
	
	@param eventName string
	@param listener EventListener
	@return EventConnection
]=]
function EventBus:On(eventName: string, listener: EventListener): EventConnection
	if not eventName or type(eventName) ~= "string" then
		error("Event name deve ser uma string")
	end
	
	if type(listener) ~= "function" then
		error("Listener deve ser uma função")
	end
	
	if not self._listeners[eventName] then
		self._listeners[eventName] = {}
	end
	
	local connection = {
		Connected = true,
		_listener = listener,
		_eventName = eventName,
	}
	
	function connection:Disconnect()
		if self.Connected then
			self.Connected = false
			local listeners = EventBus._listeners[self._eventName]
			
			if listeners then
				for i, l in ipairs(listeners) do
					if l == self._listener then
						table.remove(listeners, i)
						break
					end
				end
			end
		end
	end
	
	table.insert(self._listeners[eventName], listener)
	
	return connection
end

--[=[
	Registra um listener que dispara apenas uma vez
	
	@param eventName string
	@param listener EventListener
	@return EventConnection
]=]
function EventBus:Once(eventName: string, listener: EventListener): EventConnection
	local connection
	
	local function wrapper(...)
		if connection.Connected then
			connection:Disconnect()
		end
		listener(...)
	end
	
	connection = self:On(eventName, wrapper)
	
	return connection
end

--[=[
	Dispara um evento
	
	@param eventName string
	@param ... any
	@return void
]=]
function EventBus:Emit(eventName: string, ...: any): ()
	if not eventName or type(eventName) ~= "string" then
		error("Event name deve ser uma string")
	end
	
	-- Armazenar no histórico
	self:_addToHistory(eventName, ...)
	
	if not self._listeners[eventName] then
		return
	end
	
	-- Copiar lista de listeners para evitar problemas se um listener se desconectar
	local listeners = Utils.DeepClone(self._listeners[eventName])
	
	for _, listener in ipairs(listeners) do
		pcall(listener, ...)
	end
end

--[=[
	Aguarda um evento (retorna promise-like)
	
	@param eventName string
	@param timeout number?
	@return ... any
]=]
function EventBus:Wait(eventName: string, timeout: number?): ...any
	local result
	local done = false
	
	local connection = self:Once(eventName, function(...)
		result = { ... }
		done = true
	end)
	
	-- Implementar timeout se fornecido
	if timeout then
		local startTime = os.clock()
		
		while not done and (os.clock() - startTime) < timeout do
			game:GetService("RunService").Heartbeat:Wait()
		end
		
		if not done then
			connection:Disconnect()
			error("Event wait timeout: " .. eventName)
		end
	else
		-- Aguardar indefinidamente
		while not done do
			game:GetService("RunService").Heartbeat:Wait()
		end
	end
	
	if result then
		return unpack(result)
	end
end

--[=[
	Remove todos os listeners de um evento
	
	@param eventName string?
	@return void
]=]
function EventBus:Clear(eventName: string?): ()
	if eventName then
		self._listeners[eventName] = nil
	else
		self._listeners = {}
	end
end

--[=[
	Obtém o número de listeners para um evento
	
	@param eventName string
	@return number
]=]
function EventBus:ListenerCount(eventName: string): number
	if not self._listeners[eventName] then
		return 0
	end
	
	return #self._listeners[eventName]
end

--[=[
	Obtém todos os nomes de eventos registrados
	
	@return { string }
]=]
function EventBus:GetEventNames(): { string }
	local names = {}
	
	for eventName in pairs(self._listeners) do
		table.insert(names, eventName)
	end
	
	return names
end

--[=[
	Obtém o histórico de um evento
	
	@param eventName string
	@return { { timestamp: number, args: { any } } }
]=]
function EventBus:GetHistory(eventName: string): { { timestamp: number, args: { any } } }
	if not self._eventHistory[eventName] then
		return {}
	end
	
	return Utils.DeepClone(self._eventHistory[eventName])
end

--[=[
	Limpa o histórico de eventos
	
	@param eventName string?
	@return void
]=]
function EventBus:ClearHistory(eventName: string?): ()
	if eventName then
		self._eventHistory[eventName] = nil
	else
		self._eventHistory = {}
	end
end

--[=[
	Adiciona evento ao histórico
	
	@param eventName string
	@param ... any
	@return void
]=]
function EventBus:_addToHistory(eventName: string, ...: any): ()
	if not self._eventHistory[eventName] then
		self._eventHistory[eventName] = {}
	end
	
	local history = self._eventHistory[eventName]
	
	table.insert(history, {
		timestamp = os.time(),
		args = { ... },
	})
	
	-- Limitar tamanho do histórico
	if #history > self._maxHistorySize then
		table.remove(history, 1)
	end
end

--[=[
	Obtém estatísticas de eventos
	
	@return { eventName: { count: number, lastEmitted: number } }
]=]
function EventBus:GetStats(): { [string]: { count: number, lastEmitted: number } }
	local stats = {}
	
	for eventName, history in pairs(self._eventHistory) do
		stats[eventName] = {
			count = #history,
			lastEmitted = history[#history] and history[#history].timestamp or 0,
		}
	end
	
	return stats
end

return EventBus
