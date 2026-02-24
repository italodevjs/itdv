--[=[
	@class CatalogService
	
	Serviço de gerenciamento do catálogo de itens
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)

local CatalogService = {
	_items = {},
	_featuredItems = {},
	_cache = {},
	_cacheExpiry = 3600, -- 1 hora
}

--[=[
	Inicializa o serviço
	
	@return void
]=]
function CatalogService:Initialize(): ()
	Logger:Debug("CatalogService inicializado")
	self:_loadDefaultCatalog()
end

--[=[
	Carrega catálogo padrão
	
	@return void
]=]
function CatalogService:_loadDefaultCatalog(): ()
	-- Este é um exemplo. Em produção, isso viria de um DataStore ou API
	Logger:Debug("Carregando catálogo padrão")
end

--[=[
	Adiciona um item ao catálogo
	
	@param item Types.CatalogItem
	@return boolean, string?
]=]
function CatalogService:AddItem(item: any): (boolean, string?)
	if type(item) ~= "table" then
		return false, "Item deve ser uma tabela"
	end
	
	if not item.Id or not Validators.IsValidItemId(item.Id) then
		return false, "ID do item inválido"
	end
	
	if self._items[item.Id] then
		return false, "Item já existe"
	end
	
	self._items[item.Id] = Utils.DeepClone(item)
	self:_invalidateCache()
	
	Logger:Debug("Item adicionado: %d", item.Id)
	EventBus:Emit("ItemAdded", item.Id)
	
	return true
end

--[=[
	Remove um item do catálogo
	
	@param itemId number
	@return boolean
]=]
function CatalogService:RemoveItem(itemId: number): boolean
	if not Validators.IsValidItemId(itemId) then
		return false
	end
	
	if not self._items[itemId] then
		return false
	end
	
	self._items[itemId] = nil
	self:_invalidateCache()
	
	Logger:Debug("Item removido: %d", itemId)
	EventBus:Emit("ItemRemoved", itemId)
	
	return true
end

--[=[
	Obtém um item do catálogo
	
	@param itemId number
	@return Types.CatalogItem?
]=]
function CatalogService:GetItem(itemId: number): any?
	if not Validators.IsValidItemId(itemId) then
		return nil
	end
	
	if self._items[itemId] then
		return Utils.DeepClone(self._items[itemId])
	end
	
	return nil
end

--[=[
	Busca itens no catálogo
	
	@param query Types.SearchQuery
	@return Types.SearchResult?, string?
]=]
function CatalogService:SearchItems(query: any): (any?, string?)
	local valid, err = Validators.IsValidSearchQuery(query)
	if not valid then
		return nil, err
	end
	
	-- Verificar cache
	local cacheKey = self:_generateCacheKey(query)
	if self._cache[cacheKey] and (os.time() - self._cache[cacheKey].timestamp) < self._cacheExpiry then
		return Utils.DeepClone(self._cache[cacheKey].result)
	end
	
	-- Filtrar itens
	local results = {}
	
	for itemId, item in pairs(self._items) do
		-- Filtrar por termo de busca
		if query.SearchTerm and not string.find(item.Name:lower(), query.SearchTerm:lower()) then
			goto continue
		end
		
		-- Filtrar por tipo de ativo
		if query.AssetType and item.AssetType ~= query.AssetType then
			goto continue
		end
		
		-- Filtrar por tipo de item
		if query.ItemType and item.ItemType ~= query.ItemType then
			goto continue
		end
		
		-- Filtrar por preço
		if query.MinPrice and item.Price < query.MinPrice then
			goto continue
		end
		
		if query.MaxPrice and item.Price > query.MaxPrice then
			goto continue
		end
		
		table.insert(results, item)
		
		::continue::
	end
	
	-- Ordenar resultados
	if query.SortBy then
		results = Utils.SortBy(results, query.SortBy, query.SortOrder or "asc")
	end
	
	-- Paginar resultados
	local limit = query.Limit or Constants.DEFAULT_MAX_SEARCH_RESULTS
	local offset = query.Offset or 0
	local paginatedResults, total = Utils.Paginate(results, limit, offset)
	
	local searchResult = {
		Items = paginatedResults,
		Total = total,
		HasMore = (offset + limit) < total,
	}
	
	-- Armazenar em cache
	self._cache[cacheKey] = {
		result = searchResult,
		timestamp = os.time(),
	}
	
	Logger:Debug("Busca realizada: %d resultados", #paginatedResults)
	
	return searchResult
end

--[=[
	Marca um item como destaque
	
	@param itemId number
	@return boolean
]=]
function CatalogService:MarkAsFeatured(itemId: number): boolean
	if not Validators.IsValidItemId(itemId) then
		return false
	end
	
	local item = self._items[itemId]
	if not item then
		return false
	end
	
	item.IsFeatured = true
	table.insert(self._featuredItems, itemId)
	self:_invalidateCache()
	
	Logger:Debug("Item marcado como destaque: %d", itemId)
	EventBus:Emit("ItemFeatured", itemId)
	
	return true
end

--[=[
	Remove destaque de um item
	
	@param itemId number
	@return boolean
]=]
function CatalogService:UnmarkAsFeatured(itemId: number): boolean
	if not Validators.IsValidItemId(itemId) then
		return false
	end
	
	local item = self._items[itemId]
	if not item then
		return false
	end
	
	item.IsFeatured = false
	self._featuredItems = Utils.Remove(self._featuredItems, itemId)
	self:_invalidateCache()
	
	Logger:Debug("Destaque removido do item: %d", itemId)
	EventBus:Emit("ItemUnfeatured", itemId)
	
	return true
end

--[=[
	Obtém itens em destaque
	
	@return { Types.CatalogItem }
]=]
function CatalogService:GetFeaturedItems(): { any }
	local featured = {}
	
	for _, itemId in ipairs(self._featuredItems) do
		local item = self._items[itemId]
		if item then
			table.insert(featured, Utils.DeepClone(item))
		end
	end
	
	return featured
end

--[=[
	Gera chave de cache para uma query
	
	@param query Types.SearchQuery
	@return string
]=]
function CatalogService:_generateCacheKey(query: any): string
	local parts = {
		query.SearchTerm or "",
		tostring(query.AssetType or ""),
		tostring(query.ItemType or ""),
		tostring(query.MinPrice or ""),
		tostring(query.MaxPrice or ""),
		query.SortBy or "",
		query.SortOrder or "",
		tostring(query.Limit or ""),
		tostring(query.Offset or ""),
	}
	
	return table.concat(parts, "|")
end

--[=[
	Invalida o cache
	
	@return void
]=]
function CatalogService:_invalidateCache(): ()
	self._cache = {}
	Logger:Debug("Cache invalidado")
end

--[=[
	Obtém estatísticas do catálogo
	
	@return { totalItems: number, featuredItems: number, cacheSize: number }
]=]
function CatalogService:GetStats(): { totalItems: number, featuredItems: number, cacheSize: number }
	return {
		totalItems = Utils.FindIndex(self._items, function() return true end) or 0,
		featuredItems = #self._featuredItems,
		cacheSize = Utils.FindIndex(self._cache, function() return true end) or 0,
	}
end

return CatalogService
