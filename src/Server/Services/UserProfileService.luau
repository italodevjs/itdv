--[=[
	@class UserProfileService
	
	Serviço de gerenciamento de perfis de usuário
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local Constants = require(script.Parent.Parent.Parent.Shared.Constants)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)

local UserProfileService = {
	_profiles = {},
	_dataStore = nil,
}

--[=[
	Inicializa o serviço
	
	@param dataStore any
	@return void
]=]
function UserProfileService:Initialize(dataStore: any): ()
	self._dataStore = dataStore
	Logger:Debug("UserProfileService inicializado")
end

--[=[
	Cria um perfil de usuário padrão
	
	@param userId number
	@param username string
	@return Types.UserProfile
]=]
function UserProfileService:_createDefaultProfile(userId: number, username: string): any
	return {
		UserId = userId,
		Username = username,
		Avatars = {},
		SavedAvatars = {},
		Preferences = {
			Theme = "dark",
			Language = "pt",
			NotificationsEnabled = true,
		},
		CreatedAt = os.time(),
		UpdatedAt = os.time(),
		LastSignIn = os.time(),
	}
end

--[=[
	Obtém ou cria um perfil de usuário
	
	@param userId number
	@param username string
	@return Types.UserProfile?, string?
]=]
function UserProfileService:GetOrCreateProfile(userId: number, username: string): (any?, string?)
	if not Validators.IsValidUserId(userId) then
		return nil, "UserId inválido"
	end
	
	-- Verificar cache
	if self._profiles[userId] then
		return Utils.DeepClone(self._profiles[userId])
	end
	
	-- Carregar do DataStore
	if self._dataStore then
		local profile, err = self._dataStore:LoadData(
			Constants.DATASTORE_KEYS.USER_PROFILE,
			tostring(userId)
		)
		
		if profile then
			self._profiles[userId] = profile
			return Utils.DeepClone(profile)
		end
	end
	
	-- Criar novo perfil
	local newProfile = self:_createDefaultProfile(userId, username)
	self._profiles[userId] = newProfile
	
	-- Salvar no DataStore
	if self._dataStore then
		self._dataStore:SaveData(
			Constants.DATASTORE_KEYS.USER_PROFILE,
			tostring(userId),
			newProfile
		)
	end
	
	Logger:Debug("Novo perfil criado para usuário: %d", userId)
	EventBus:Emit("ProfileCreated", userId)
	
	return Utils.DeepClone(newProfile)
end

--[=[
	Atualiza as preferências do usuário
	
	@param userId number
	@param preferences table
	@return boolean, string?
]=]
function UserProfileService:UpdatePreferences(userId: number, preferences: any): (boolean, string?)
	if not Validators.IsValidUserId(userId) then
		return false, "UserId inválido"
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return false, "Perfil não encontrado"
	end
	
	-- Mesclar preferências
	profile.Preferences = Utils.Merge(profile.Preferences, preferences)
	profile.UpdatedAt = os.time()
	
	-- Salvar no DataStore
	if self._dataStore then
		self._dataStore:SaveData(
			Constants.DATASTORE_KEYS.USER_PREFERENCES,
			tostring(userId),
			profile.Preferences
		)
	end
	
	Logger:Debug("Preferências atualizadas para usuário: %d", userId)
	EventBus:Emit("PreferencesUpdated", userId, profile.Preferences)
	
	return true
end

--[=[
	Adiciona um avatar salvo
	
	@param userId number
	@param avatar Types.AvatarData
	@return boolean, string?
]=]
function UserProfileService:AddSavedAvatar(userId: number, avatar: any): (boolean, string?)
	if not Validators.IsValidUserId(userId) then
		return false, "UserId inválido"
	end
	
	local valid, err = Validators.IsValidAvatarData(avatar)
	if not valid then
		return false, err
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return false, "Perfil não encontrado"
	end
	
	-- Verificar limite de avatares salvos
	if #profile.SavedAvatars >= Constants.DEFAULT_MAX_SAVED_AVATARS then
		return false, "Limite de avatares salvos atingido"
	end
	
	-- Adicionar avatar
	table.insert(profile.SavedAvatars, Utils.DeepClone(avatar))
	table.insert(profile.Avatars, avatar.AvatarId)
	profile.UpdatedAt = os.time()
	
	-- Salvar no DataStore
	if self._dataStore then
		self._dataStore:SaveData(
			Constants.DATASTORE_KEYS.AVATAR_DATA,
			tostring(userId),
			profile.SavedAvatars
		)
	end
	
	Logger:Debug("Avatar salvo para usuário: %d", userId)
	EventBus:Emit("AvatarSaved", userId, avatar.AvatarId)
	
	return true
end

--[=[
	Remove um avatar salvo
	
	@param userId number
	@param avatarId string
	@return boolean, string?
]=]
function UserProfileService:RemoveSavedAvatar(userId: number, avatarId: string): (boolean, string?)
	if not Validators.IsValidUserId(userId) then
		return false, "UserId inválido"
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return false, "Perfil não encontrado"
	end
	
	-- Encontrar e remover avatar
	local index = Utils.FindIndex(profile.SavedAvatars, function(avatar)
		return avatar.AvatarId == avatarId
	end)
	
	if not index then
		return false, "Avatar não encontrado"
	end
	
	table.remove(profile.SavedAvatars, index)
	profile.Avatars = Utils.Remove(profile.Avatars, avatarId)
	profile.UpdatedAt = os.time()
	
	-- Salvar no DataStore
	if self._dataStore then
		self._dataStore:SaveData(
			Constants.DATASTORE_KEYS.AVATAR_DATA,
			tostring(userId),
			profile.SavedAvatars
		)
	end
	
	Logger:Debug("Avatar removido para usuário: %d", userId)
	EventBus:Emit("AvatarDeleted", userId, avatarId)
	
	return true
end

--[=[
	Obtém todos os avatares salvos
	
	@param userId number
	@return { Types.AvatarData }?, string?
]=]
function UserProfileService:GetSavedAvatars(userId: number): ({ any }?, string?)
	if not Validators.IsValidUserId(userId) then
		return nil, "UserId inválido"
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return nil, "Perfil não encontrado"
	end
	
	return Utils.DeepClone(profile.SavedAvatars)
end

--[=[
	Obtém um avatar salvo específico
	
	@param userId number
	@param avatarId string
	@return Types.AvatarData?, string?
]=]
function UserProfileService:GetSavedAvatar(userId: number, avatarId: string): (any?, string?)
	if not Validators.IsValidUserId(userId) then
		return nil, "UserId inválido"
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return nil, "Perfil não encontrado"
	end
	
	local avatar = Utils.Find(profile.SavedAvatars, function(a)
		return a.AvatarId == avatarId
	end)
	
	if not avatar then
		return nil, "Avatar não encontrado"
	end
	
	return Utils.DeepClone(avatar)
end

--[=[
	Atualiza o último login
	
	@param userId number
	@return boolean
]=]
function UserProfileService:UpdateLastSignIn(userId: number): boolean
	if not Validators.IsValidUserId(userId) then
		return false
	end
	
	local profile = self._profiles[userId]
	if not profile then
		return false
	end
	
	profile.LastSignIn = os.time()
	profile.UpdatedAt = os.time()
	
	return true
end

--[=[
	Limpa o cache de um usuário
	
	@param userId number?
	@return void
]=]
function UserProfileService:ClearCache(userId: number?): ()
	if userId then
		self._profiles[userId] = nil
	else
		self._profiles = {}
	end
	
	Logger:Debug("Cache limpo")
end

--[=[
	Obtém estatísticas do serviço
	
	@return { cachedProfiles: number, totalAvatars: number }
]=]
function UserProfileService:GetStats(): { cachedProfiles: number, totalAvatars: number }
	local cachedProfiles = 0
	local totalAvatars = 0
	
	for _, profile in pairs(self._profiles) do
		cachedProfiles = cachedProfiles + 1
		totalAvatars = totalAvatars + #profile.SavedAvatars
	end
	
	return {
		cachedProfiles = cachedProfiles,
		totalAvatars = totalAvatars,
	}
end

return UserProfileService
