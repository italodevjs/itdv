--[=[
	@class Constants
	
	Constantes centralizadas para ITDV
]=]

local Constants = {}

-- Limites padrão
Constants.DEFAULT_MAX_ACCESSORIES = 10
Constants.DEFAULT_MAX_SAVED_AVATARS = 50
Constants.DEFAULT_MAX_SEARCH_RESULTS = 100

-- Tamanhos de escala
Constants.SCALE_LIMITS = {
	Head = { Min = 0.5, Max = 1.5 },
	Torso = { Min = 0.5, Max = 1.5 },
	LeftArm = { Min = 0.5, Max = 1.5 },
	RightArm = { Min = 0.5, Max = 1.5 },
	LeftLeg = { Min = 0.5, Max = 1.5 },
	RightLeg = { Min = 0.5, Max = 1.5 },
}

-- Tipos de edição
Constants.EDIT_MODES = {
	MARKETPLACE = "Marketplace",
	INVENTORY = "Inventory",
	CUSTOMIZE = "Customize",
}

-- Tipos de ordenação
Constants.SORT_OPTIONS = {
	NAME = "name",
	PRICE = "price",
	NEWEST = "newest",
	POPULAR = "popular",
}

-- Ordem de ordenação
Constants.SORT_ORDERS = {
	ASCENDING = "asc",
	DESCENDING = "desc",
}

-- Temas
Constants.THEMES = {
	DARK = "dark",
	LIGHT = "light",
}

-- Idiomas suportados
Constants.LANGUAGES = {
	PORTUGUESE = "pt",
	ENGLISH = "en",
	SPANISH = "es",
}

-- Mensagens de erro
Constants.ERRORS = {
	AVATAR_NOT_FOUND = "Avatar não encontrado",
	USER_NOT_FOUND = "Usuário não encontrado",
	ITEM_NOT_FOUND = "Item não encontrado",
	INVALID_SCALE = "Escala inválida",
	MAX_ACCESSORIES_EXCEEDED = "Limite máximo de acessórios excedido",
	INSUFFICIENT_PERMISSIONS = "Permissões insuficientes",
	DATASTORE_UNAVAILABLE = "DataStore indisponível",
	NETWORK_ERROR = "Erro de conexão",
	UNKNOWN_ERROR = "Erro desconhecido",
}

-- Mensagens de sucesso
Constants.SUCCESS = {
	AVATAR_SAVED = "Avatar salvo com sucesso",
	AVATAR_DELETED = "Avatar deletado com sucesso",
	ITEM_EQUIPPED = "Item equipado com sucesso",
	ITEM_UNEQUIPPED = "Item desequipado com sucesso",
	SETTINGS_UPDATED = "Configurações atualizadas com sucesso",
}

-- Eventos
Constants.EVENTS = {
	AVATAR_UPDATED = "AvatarUpdated",
	ITEM_EQUIPPED = "ItemEquipped",
	ITEM_UNEQUIPPED = "ItemUnequipped",
	AVATAR_SAVED = "AvatarSaved",
	AVATAR_DELETED = "AvatarDeleted",
	THEME_CHANGED = "ThemeChanged",
	SEARCH_COMPLETED = "SearchCompleted",
}

-- Timeouts
Constants.TIMEOUTS = {
	DATASTORE_SAVE = 30,
	SEARCH_QUERY = 10,
	ITEM_LOAD = 5,
}

-- DataStore keys
Constants.DATASTORE_KEYS = {
	USER_PROFILE = "UserProfile_",
	AVATAR_DATA = "AvatarData_",
	USER_PREFERENCES = "UserPreferences_",
}

return Constants
