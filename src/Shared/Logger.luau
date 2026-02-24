--[=[
	@class Logger
	
	Sistema de logging centralizado para ITDV
]=]

export type LogLevel = "DEBUG" | "INFO" | "WARN" | "ERROR" | "FATAL"

local Logger = {
	_logs = {},
	_maxLogs = 1000,
	_debugMode = false,
	_logLevel = "INFO",
	_prefix = "[ITDV]",
}

local LOG_LEVELS = {
	DEBUG = 0,
	INFO = 1,
	WARN = 2,
	ERROR = 3,
	FATAL = 4,
}

local LOG_COLORS = {
	DEBUG = "\27[36m",  -- Cyan
	INFO = "\27[32m",   -- Green
	WARN = "\27[33m",   -- Yellow
	ERROR = "\27[31m",  -- Red
	FATAL = "\27[35m",  -- Magenta
	RESET = "\27[0m",
}

--[=[
	Configura o logger
	
	@param config { debugMode: boolean?, logLevel: LogLevel?, prefix: string? }
	@return void
]=]
function Logger:Configure(config: { debugMode: boolean?, logLevel: LogLevel?, prefix: string? }): ()
	if config.debugMode ~= nil then
		self._debugMode = config.debugMode
	end
	
	if config.logLevel then
		self._logLevel = config.logLevel
	end
	
	if config.prefix then
		self._prefix = config.prefix
	end
end

--[=[
	Log de debug
	
	@param message string
	@param ... any
	@return void
]=]
function Logger:Debug(message: string, ...: any): ()
	self:_log("DEBUG", message, ...)
end

--[=[
	Log de informação
	
	@param message string
	@param ... any
	@return void
]=]
function Logger:Info(message: string, ...: any): ()
	self:_log("INFO", message, ...)
end

--[=[
	Log de aviso
	
	@param message string
	@param ... any
	@return void
]=]
function Logger:Warn(message: string, ...: any): ()
	self:_log("WARN", message, ...)
end

--[=[
	Log de erro
	
	@param message string
	@param ... any
	@return void
]=]
function Logger:Error(message: string, ...: any): ()
	self:_log("ERROR", message, ...)
end

--[=[
	Log fatal
	
	@param message string
	@param ... any
	@return void
]=]
function Logger:Fatal(message: string, ...: any): ()
	self:_log("FATAL", message, ...)
end

--[=[
	Log com nível customizado
	
	@param level LogLevel
	@param message string
	@param ... any
	@return void
]=]
function Logger:_log(level: LogLevel, message: string, ...: any): ()
	-- Verificar se deve logar baseado no nível
	if LOG_LEVELS[level] < LOG_LEVELS[self._logLevel] then
		return
	end
	
	local timestamp = os.date("%Y-%m-%d %H:%M:%S")
	local color = LOG_COLORS[level] or ""
	local reset = LOG_COLORS.RESET or ""
	
	-- Formatar mensagem
	local formattedMessage = string.format(message, ...)
	local fullMessage = string.format(
		"%s%s [%s] %s: %s%s",
		color,
		self._prefix,
		timestamp,
		level,
		formattedMessage,
		reset
	)
	
	-- Imprimir no console
	print(fullMessage)
	
	-- Armazenar no histórico
	self:_addToHistory({
		timestamp = os.time(),
		level = level,
		message = formattedMessage,
		args = { ... },
	})
end

--[=[
	Adiciona log ao histórico
	
	@param logEntry { timestamp: number, level: LogLevel, message: string, args: { any } }
	@return void
]=]
function Logger:_addToHistory(logEntry: { timestamp: number, level: LogLevel, message: string, args: { any } }): ()
	table.insert(self._logs, logEntry)
	
	-- Limitar tamanho do histórico
	if #self._logs > self._maxLogs then
		table.remove(self._logs, 1)
	end
end

--[=[
	Obtém o histórico de logs
	
	@param level LogLevel?
	@param limit number?
	@return { { timestamp: number, level: LogLevel, message: string, args: { any } } }
]=]
function Logger:GetHistory(level: LogLevel?, limit: number?): { { timestamp: number, level: LogLevel, message: string, args: { any } } }
	limit = limit or 100
	
	local result = {}
	
	for i = #self._logs, math.max(1, #self._logs - limit + 1), -1 do
		local logEntry = self._logs[i]
		
		if not level or logEntry.level == level then
			table.insert(result, 1, logEntry)
		end
	end
	
	return result
end

--[=[
	Limpa o histórico de logs
	
	@return void
]=]
function Logger:ClearHistory(): ()
	self._logs = {}
end

--[=[
	Exporta logs como string formatada
	
	@param level LogLevel?
	@return string
]=]
function Logger:Export(level: LogLevel?): string
	local lines = {}
	
	for _, logEntry in ipairs(self:GetHistory(level)) do
		local timestamp = os.date("%Y-%m-%d %H:%M:%S", logEntry.timestamp)
		table.insert(lines, string.format("[%s] %s: %s", timestamp, logEntry.level, logEntry.message))
	end
	
	return table.concat(lines, "\n")
end

--[=[
	Obtém estatísticas de logs
	
	@return { total: number, byLevel: { [LogLevel]: number } }
]=]
function Logger:GetStats(): { total: number, byLevel: { [string]: number } }
	local stats = {
		total = #self._logs,
		byLevel = {
			DEBUG = 0,
			INFO = 0,
			WARN = 0,
			ERROR = 0,
			FATAL = 0,
		},
	}
	
	for _, logEntry in ipairs(self._logs) do
		stats.byLevel[logEntry.level] = (stats.byLevel[logEntry.level] or 0) + 1
	end
	
	return stats
end

--[=[
	Ativa modo debug
	
	@return void
]=]
function Logger:EnableDebug(): ()
	self._debugMode = true
	self._logLevel = "DEBUG"
	self:Info("Debug mode ativado")
end

--[=[
	Desativa modo debug
	
	@return void
]=]
function Logger:DisableDebug(): ()
	self._debugMode = false
	self._logLevel = "INFO"
	self:Info("Debug mode desativado")
end

return Logger
