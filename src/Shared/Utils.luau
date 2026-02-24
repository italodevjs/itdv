--[=[
	@class Utils
	
	Funções utilitárias para ITDV
]=]

local Utils = {}

--[=[
	Deep clone de uma tabela
	
	@param tbl table
	@return table
]=]
function Utils.DeepClone(tbl: table): table
	if type(tbl) ~= "table" then
		return tbl
	end
	
	local clone = {}
	
	for key, value in pairs(tbl) do
		if type(value) == "table" then
			clone[key] = Utils.DeepClone(value)
		else
			clone[key] = value
		end
	end
	
	return clone
end

--[=[
	Merge duas tabelas (shallow)
	
	@param tbl1 table
	@param tbl2 table
	@return table
]=]
function Utils.Merge(tbl1: table, tbl2: table): table
	local result = Utils.DeepClone(tbl1)
	
	for key, value in pairs(tbl2) do
		result[key] = value
	end
	
	return result
end

--[=[
	Verifica se dois valores são iguais (deep comparison)
	
	@param a any
	@param b any
	@return boolean
]=]
function Utils.DeepEquals(a: any, b: any): boolean
	if type(a) ~= type(b) then
		return false
	end
	
	if type(a) == "table" then
		for key, value in pairs(a) do
			if not Utils.DeepEquals(value, b[key]) then
				return false
			end
		end
		
		for key in pairs(b) do
			if a[key] == nil then
				return false
			end
		end
		
		return true
	end
	
	return a == b
end

--[=[
	Filtra uma tabela baseado em um predicado
	
	@param tbl table
	@param predicate function
	@return table
]=]
function Utils.Filter(tbl: table, predicate: (any, number) -> boolean): table
	local result = {}
	
	for i, value in ipairs(tbl) do
		if predicate(value, i) then
			table.insert(result, value)
		end
	end
	
	return result
end

--[=[
	Map uma tabela com uma função
	
	@param tbl table
	@param mapper function
	@return table
]=]
function Utils.Map(tbl: table, mapper: (any, number) -> any): table
	local result = {}
	
	for i, value in ipairs(tbl) do
		table.insert(result, mapper(value, i))
	end
	
	return result
end

--[=[
	Encontra um valor em uma tabela
	
	@param tbl table
	@param predicate function
	@return any?
]=]
function Utils.Find(tbl: table, predicate: (any, number) -> boolean): any?
	for i, value in ipairs(tbl) do
		if predicate(value, i) then
			return value
		end
	end
	
	return nil
end

--[=[
	Encontra o índice de um valor em uma tabela
	
	@param tbl table
	@param predicate function
	@return number?
]=]
function Utils.FindIndex(tbl: table, predicate: (any, number) -> boolean): number?
	for i, value in ipairs(tbl) do
		if predicate(value, i) then
			return i
		end
	end
	
	return nil
end

--[=[
	Verifica se um valor está em uma tabela
	
	@param tbl table
	@param value any
	@return boolean
]=]
function Utils.Contains(tbl: table, value: any): boolean
	for _, v in ipairs(tbl) do
		if v == value then
			return true
		end
	end
	
	return false
end

--[=[
	Remove um valor de uma tabela
	
	@param tbl table
	@param value any
	@return table
]=]
function Utils.Remove(tbl: table, value: any): table
	local result = {}
	
	for _, v in ipairs(tbl) do
		if v ~= value then
			table.insert(result, v)
		end
	end
	
	return result
end

--[=[
	Ordena uma tabela de items por um campo
	
	@param items table
	@param field string
	@param order string
	@return table
]=]
function Utils.SortBy(items: table, field: string, order: string): table
	local result = Utils.DeepClone(items)
	
	table.sort(result, function(a, b)
		local aVal = a[field]
		local bVal = b[field]
		
		if order == "desc" then
			return aVal > bVal
		else
			return aVal < bVal
		end
	end)
	
	return result
end

--[=[
	Pagina uma tabela
	
	@param items table
	@param limit number
	@param offset number
	@return table, number
]=]
function Utils.Paginate(items: table, limit: number, offset: number): (table, number)
	local total = #items
	local result = {}
	
	for i = offset + 1, math.min(offset + limit, total) do
		table.insert(result, items[i])
	end
	
	return result, total
end

--[=[
	Gera um UUID simples
	
	@return string
]=]
function Utils.GenerateId(): string
	local template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
	
	return string.gsub(template, "[xy]", function(c)
		local v = (c == "x") and math.random(0, 0xf) or math.random(8, 0xb)
		return string.format("%x", v)
	end)
end

--[=[
	Converte timestamp para data formatada
	
	@param timestamp number
	@return string
]=]
function Utils.FormatDate(timestamp: number): string
	return os.date("%d/%m/%Y %H:%M:%S", timestamp)
end

--[=[
	Calcula tempo decorrido em formato legível
	
	@param timestamp number
	@return string
]=]
function Utils.FormatTimeAgo(timestamp: number): string
	local now = os.time()
	local diff = now - timestamp
	
	if diff < 60 then
		return "agora mesmo"
	elseif diff < 3600 then
		local minutes = math.floor(diff / 60)
		return minutes .. " minuto" .. (minutes > 1 and "s" or "") .. " atrás"
	elseif diff < 86400 then
		local hours = math.floor(diff / 3600)
		return hours .. " hora" .. (hours > 1 and "s" or "") .. " atrás"
	elseif diff < 604800 then
		local days = math.floor(diff / 86400)
		return days .. " dia" .. (days > 1 and "s" or "") .. " atrás"
	else
		local weeks = math.floor(diff / 604800)
		return weeks .. " semana" .. (weeks > 1 and "s" or "") .. " atrás"
	end
end

--[=[
	Formata número com separador de milhares
	
	@param num number
	@return string
]=]
function Utils.FormatNumber(num: number): string
	local formatted = tostring(num)
	local k
	
	while true do
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		if k == 0 then
			break
		end
	end
	
	return formatted
end

--[=[
	Trunca string com ellipsis
	
	@param str string
	@param maxLength number
	@return string
]=]
function Utils.Truncate(str: string, maxLength: number): string
	if #str > maxLength then
		return str:sub(1, maxLength - 3) .. "..."
	end
	
	return str
end

--[=[
	Cria um debounce para uma função
	
	@param func function
	@param delay number
	@return function
]=]
function Utils.Debounce(func: (any) -> (), delay: number): (any) -> ()
	local lastCall = 0
	
	return function(...)
		local now = os.clock()
		
		if now - lastCall >= delay then
			lastCall = now
			func(...)
		end
	end
end

--[=[
	Cria um throttle para uma função
	
	@param func function
	@param interval number
	@return function
]=]
function Utils.Throttle(func: (any) -> (), interval: number): (any) -> ()
	local lastCall = 0
	
	return function(...)
		local now = os.clock()
		
		if now - lastCall >= interval then
			lastCall = now
			func(...)
		end
	end
end

return Utils
