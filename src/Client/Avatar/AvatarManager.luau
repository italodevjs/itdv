--[=[
	@class AvatarManager
	
	Gerenciador de avatares do cliente
]=]

local Types = require(script.Parent.Parent.Parent.Shared.Types)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)
local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)

local AvatarManager = {
	_currentAvatar = nil,
	_avatarHistory = {},
	_undoStack = {},
	_redoStack = {},
	_maxHistorySize = 50,
}

--[=[
	Inicializa o gerenciador de avatar
	
	@return void
]=]
function AvatarManager:Initialize(): ()
	Logger:Debug("Inicializando AvatarManager")
	
	-- Criar avatar padrão
	self._currentAvatar = self:_createDefaultAvatar()
end

--[=[
	Cria um avatar padrão
	
	@return Types.AvatarData
]=]
function AvatarManager:_createDefaultAvatar(): Types.AvatarData
	return {
		UserId = 0,
		AvatarId = Utils.GenerateId(),
		Name = "Novo Avatar",
		Accessories = {},
		Clothing = {},
		BodyParts = {},
		Scales = {
			Head = 1.0,
			Torso = 1.0,
			LeftArm = 1.0,
			RightArm = 1.0,
			LeftLeg = 1.0,
			RightLeg = 1.0,
		},
		Colors = {
			Head = Color3.fromRGB(255, 255, 255),
			Torso = Color3.fromRGB(255, 255, 255),
			LeftArm = Color3.fromRGB(255, 255, 255),
			RightArm = Color3.fromRGB(255, 255, 255),
			LeftLeg = Color3.fromRGB(255, 255, 255),
			RightLeg = Color3.fromRGB(255, 255, 255),
		},
		CreatedAt = os.time(),
		UpdatedAt = os.time(),
		IsPublic = false,
	}
end

--[=[
	Obtém o avatar atual
	
	@return Types.AvatarData
]=]
function AvatarManager:GetCurrentAvatar(): Types.AvatarData
	return Utils.DeepClone(self._currentAvatar)
end

--[=[
	Define o avatar atual
	
	@param avatar Types.AvatarData
	@return boolean, string?
]=]
function AvatarManager:SetCurrentAvatar(avatar: any): (boolean, string?)
	-- Validar avatar
	local valid, err = Validators.IsValidAvatarData(avatar)
	if not valid then
		return false, err
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(self._currentAvatar)
	
	-- Limpar redo stack
	self._redoStack = {}
	
	-- Definir novo avatar
	self._currentAvatar = Utils.DeepClone(avatar)
	self._currentAvatar.UpdatedAt = os.time()
	
	Logger:Debug("Avatar atual alterado")
	EventBus:Emit("AvatarUpdated", self._currentAvatar)
	
	return true
end

--[=[
	Equipa um item no avatar
	
	@param itemId number
	@param assetType Enum.AvatarAssetType
	@return boolean, string?
]=]
function AvatarManager:EquipItem(itemId: number, assetType: Enum.AvatarAssetType): (boolean, string?)
	if not Validators.IsValidItemId(itemId) then
		return false, "ID de item inválido"
	end
	
	-- Verificar limite de acessórios
	if #self._currentAvatar.Accessories >= 10 then
		return false, "Limite máximo de acessórios atingido"
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(self._currentAvatar)
	
	-- Adicionar item
	if not Utils.Contains(self._currentAvatar.Accessories, itemId) then
		table.insert(self._currentAvatar.Accessories, itemId)
	end
	
	self._currentAvatar.UpdatedAt = os.time()
	
	Logger:Debug("Item equipado: %d", itemId)
	EventBus:Emit("ItemEquipped", itemId)
	
	return true
end

--[=[
	Desequipa um item do avatar
	
	@param itemId number
	@return boolean, string?
]=]
function AvatarManager:UnequipItem(itemId: number): (boolean, string?)
	if not Validators.IsValidItemId(itemId) then
		return false, "ID de item inválido"
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(self._currentAvatar)
	
	-- Remover item
	self._currentAvatar.Accessories = Utils.Remove(self._currentAvatar.Accessories, itemId)
	self._currentAvatar.UpdatedAt = os.time()
	
	Logger:Debug("Item desequipado: %d", itemId)
	EventBus:Emit("ItemUnequipped", itemId)
	
	return true
end

--[=[
	Atualiza a escala de uma parte do corpo
	
	@param bodyPart string
	@param scale number
	@return boolean, string?
]=]
function AvatarManager:UpdateScale(bodyPart: string, scale: number): (boolean, string?)
	if not Validators.IsValidScale(scale, bodyPart) then
		return false, "Escala inválida para " .. bodyPart
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(self._currentAvatar)
	
	-- Atualizar escala
	self._currentAvatar.Scales[bodyPart] = scale
	self._currentAvatar.UpdatedAt = os.time()
	
	Logger:Debug("Escala atualizada: %s = %f", bodyPart, scale)
	EventBus:Emit("ScaleUpdated", bodyPart, scale)
	
	return true
end

--[=[
	Atualiza a cor de uma parte do corpo
	
	@param bodyPart string
	@param color Color3
	@return boolean, string?
]=]
function AvatarManager:UpdateColor(bodyPart: string, color: Color3): (boolean, string?)
	if not Validators.IsValidColor(color) then
		return false, "Cor inválida"
	end
	
	if not self._currentAvatar.Colors[bodyPart] then
		return false, "Parte do corpo inválida"
	end
	
	-- Adicionar ao histórico
	self:_addToHistory(self._currentAvatar)
	
	-- Atualizar cor
	self._currentAvatar.Colors[bodyPart] = color
	self._currentAvatar.UpdatedAt = os.time()
	
	Logger:Debug("Cor atualizada: %s", bodyPart)
	EventBus:Emit("ColorUpdated", bodyPart, color)
	
	return true
end

--[=[
	Desfaz a última ação
	
	@return boolean
]=]
function AvatarManager:Undo(): boolean
	if #self._undoStack == 0 then
		return false
	end
	
	-- Adicionar ao redo stack
	table.insert(self._redoStack, Utils.DeepClone(self._currentAvatar))
	
	-- Restaurar avatar anterior
	self._currentAvatar = table.remove(self._undoStack)
	
	Logger:Debug("Undo executado")
	EventBus:Emit("AvatarUpdated", self._currentAvatar)
	
	return true
end

--[=[
	Refaz a última ação desfeita
	
	@return boolean
]=]
function AvatarManager:Redo(): boolean
	if #self._redoStack == 0 then
		return false
	end
	
	-- Adicionar ao undo stack
	table.insert(self._undoStack, Utils.DeepClone(self._currentAvatar))
	
	-- Restaurar avatar do redo stack
	self._currentAvatar = table.remove(self._redoStack)
	
	Logger:Debug("Redo executado")
	EventBus:Emit("AvatarUpdated", self._currentAvatar)
	
	return true
end

--[=[
	Verifica se pode fazer undo
	
	@return boolean
]=]
function AvatarManager:CanUndo(): boolean
	return #self._undoStack > 0
end

--[=[
	Verifica se pode fazer redo
	
	@return boolean
]=]
function AvatarManager:CanRedo(): boolean
	return #self._redoStack > 0
end

--[=[
	Reseta o avatar para o padrão
	
	@return void
]=]
function AvatarManager:Reset(): ()
	self:_addToHistory(self._currentAvatar)
	self._currentAvatar = self:_createDefaultAvatar()
	self._redoStack = {}
	
	Logger:Debug("Avatar resetado")
	EventBus:Emit("AvatarUpdated", self._currentAvatar)
end

--[=[
	Adiciona avatar ao histórico
	
	@param avatar Types.AvatarData
	@return void
]=]
function AvatarManager:_addToHistory(avatar: any): ()
	if not avatar then
		return
	end
	
	table.insert(self._undoStack, Utils.DeepClone(avatar))
	
	-- Limitar tamanho do histórico
	if #self._undoStack > self._maxHistorySize then
		table.remove(self._undoStack, 1)
	end
end

--[=[
	Obtém o histórico de avatares
	
	@return { Types.AvatarData }
]=]
function AvatarManager:GetHistory(): { any }
	return Utils.DeepClone(self._undoStack)
end

--[=[
	Limpa o histórico
	
	@return void
]=]
function AvatarManager:ClearHistory(): ()
	self._undoStack = {}
	self._redoStack = {}
	
	Logger:Debug("Histórico de avatares limpo")
end

return AvatarManager
