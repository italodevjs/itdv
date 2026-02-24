--[=[
	@class SearchService
	
	Serviço de busca avançada com filtros e sugestões
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)

local SearchService = {
	_catalogService = nil,
	_searchHistory = {},
	_maxHistorySize = 100,
	_suggestions = {},
}

--[=[
	Inicializa o serviço
	
	@param catalogService any
	@return void
]=]
function SearchService:Initialize(catalogService: any): ()
	self._catalogService = catalogService
	Logger:Debug("SearchService inicializado")
end

--[=[
	Busca itens com filtros avançados
	
	@param query Types.SearchQuery
	@return Types.SearchResult?, string?
]=]
function SearchService:Search(query: any): (any?, string?)
	if not self._catalogService then
		return nil, "CatalogService não inicializado"
	end
	
	local valid, err = Validators.IsValidSearchQuery(query)
	if not valid then
		return nil, err
	end
	
	-- Executar busca no catálogo
	local result, searchErr = self._catalogService:SearchItems(query)
	if not result then
		return nil, searchErr
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(query)
	
	Logger:Debug("Busca realizada: %d resultados", #result.Items)
	EventBus:Emit("SearchCompleted", query, result)
	
	return result
end

--[=[
	Obtém sugestões de busca
	
	@param term string
	@param limit number?
	@return { string }
]=]
function SearchService:GetSuggestions(term: string, limit: number?): { string }
	limit = limit or 10
	
	if not term or #term < 2 then
		return {}
	end
	
	local suggestions = {}
	local termLower = term:lower()
	
	-- Buscar no histórico
	for _, query in ipairs(self._searchHistory) do
		if query.SearchTerm and string.find(query.SearchTerm:lower(), termLower, 1, true) then
			if not Utils.Contains(suggestions, query.SearchTerm) then
				table.insert(suggestions, query.SearchTerm)
				
				if #suggestions >= limit then
					break
				end
			end
		end
	end
	
	Logger:Debug("Sugestões obtidas: %d", #suggestions)
	
	return suggestions
end

--[=[
	Obtém filtros disponíveis
	
	@return { categories: { string }, assetTypes: { Enum.AvatarAssetType }, priceRanges: { { min: number, max: number } } }
]=]
function SearchService:GetAvailableFilters(): any
	return {
		categories = {
			"Acessórios",
			"Roupas",
			"Partes do Corpo",
			"Emotes",
			"Animações",
		},
		assetTypes = {
			Enum.AvatarAssetType.Hat,
			Enum.AvatarAssetType.Shirt,
			Enum.AvatarAssetType.Pants,
			Enum.AvatarAssetType.BackAccessory,
			Enum.AvatarAssetType.FaceAccessory,
		},
		priceRanges = {
			{ min = 0, max = 100 },
			{ min = 100, max = 500 },
			{ min = 500, max = 1000 },
			{ min = 1000, max = math.huge },
		},
	}
end

--[=[
	Obtém itens populares
	
	@param limit number?
	@return { Types.CatalogItem }
]=]
function SearchService:GetPopularItems(limit: number?): { any }
	limit = limit or 20
	
	if not self._catalogService then
		return {}
	end
	
	-- Buscar itens em destaque
	local featured = self._catalogService:GetFeaturedItems()
	
	-- Limitar resultados
	local result = {}
	for i = 1, math.min(limit, #featured) do
		table.insert(result, featured[i])
	end
	
	Logger:Debug("Itens populares obtidos: %d", #result)
	
	return result
end

--[=[
	Obtém itens recentes
	
	@param limit number?
	@return { Types.CatalogItem }
]=]
function SearchService:GetRecentItems(limit: number?): { any }
	limit = limit or 20
	
	-- Buscar itens recentes (ordenados por data de criação)
	local query = {
		SortBy = "newest",
		SortOrder = "desc",
		Limit = limit,
		Offset = 0,
	}
	
	local result = self:Search(query)
	if result then
		return result.Items
	end
	
	return {}
end

--[=[
	Adiciona busca ao histórico
	
	@param query Types.SearchQuery
	@return void
]=]
function SearchService:_addToHistory(query: any): ()
	table.insert(self._searchHistory, {
		query = query,
		timestamp = os.time(),
	})
	
	-- Limitar tamanho do histórico
	if #self._searchHistory > self._maxHistorySize then
		table.remove(self._searchHistory, 1)
	end
end

--[=[
	Obtém o histórico de buscas
	
	@param limit number?
	@return { { query: Types.SearchQuery, timestamp: number } }
]=]
function SearchService:GetSearchHistory(limit: number?): { any }
	limit = limit or 50
	
	local result = {}
	
	for i = math.max(1, #self._searchHistory - limit + 1), #self._searchHistory do
		table.insert(result, self._searchHistory[i])
	end
	
	return result
end

--[=[
	Limpa o histórico de buscas
	
	@return void
]=]
function SearchService:ClearSearchHistory(): ()
	self._searchHistory = {}
	Logger:Debug("Histórico de buscas limpo")
end

--[=[
	Obtém estatísticas de busca
	
	@return { totalSearches: number, uniqueTerms: number, averageResults: number }
]=]
function SearchService:GetSearchStats(): { totalSearches: number, uniqueTerms: number, averageResults: number }
	local uniqueTerms = {}
	local totalResults = 0
	
	for _, entry in ipairs(self._searchHistory) do
		if entry.query.SearchTerm then
			uniqueTerms[entry.query.SearchTerm] = true
		end
		totalResults = totalResults + (entry.query.Limit or 0)
	end
	
	local uniqueCount = 0
	for _ in pairs(uniqueTerms) do
		uniqueCount = uniqueCount + 1
	end
	
	return {
		totalSearches = #self._searchHistory,
		uniqueTerms = uniqueCount,
		averageResults = #self._searchHistory > 0 and (totalResults / #self._searchHistory) or 0,
	}
end

return SearchService
