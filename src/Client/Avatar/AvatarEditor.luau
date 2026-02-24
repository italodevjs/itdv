--[=[
	@class AvatarEditor
	
	Editor de avatar com suporte a drag-and-drop e ajustes
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)

local AvatarEditor = {
	_avatarManager = nil,
	_viewportManager = nil,
	_selectedItem = nil,
	_isDragging = false,
}

--[=[
	Inicializa o editor de avatar
	
	@param avatarManager any
	@param viewportManager any
	@return void
]=]
function AvatarEditor:Initialize(avatarManager: any, viewportManager: any): ()
	self._avatarManager = avatarManager
	self._viewportManager = viewportManager
	
	Logger:Debug("AvatarEditor inicializado")
end

--[=[
	Equipa um item via drag-and-drop
	
	@param itemId number
	@param assetType Enum.AvatarAssetType
	@return boolean, string?
]=]
function AvatarEditor:EquipItemDragDrop(itemId: number, assetType: Enum.AvatarAssetType): (boolean, string?)
	if not self._avatarManager then
		return false, "AvatarManager não inicializado"
	end
	
	if not Validators.IsValidItemId(itemId) then
		return false, "ID de item inválido"
	end
	
	self._isDragging = true
	self._selectedItem = itemId
	
	Logger:Debug("Item selecionado para drag-drop: %d", itemId)
	EventBus:Emit("ItemDragStarted", itemId)
	
	return true
end

--[=[
	Completa o drag-and-drop
	
	@return boolean, string?
]=]
function AvatarEditor:CompleteDragDrop(): (boolean, string?)
	if not self._isDragging or not self._selectedItem then
		return false, "Nenhum item sendo arrastado"
	end
	
	local success, err = self._avatarManager:EquipItem(self._selectedItem)
	
	self._isDragging = false
	self._selectedItem = nil
	
	if success then
		Logger:Debug("Drag-drop completado com sucesso")
		EventBus:Emit("ItemDragCompleted", true)
		return true
	else
		Logger:Warn("Erro ao completar drag-drop: %s", err)
		EventBus:Emit("ItemDragCompleted", false)
		return false, err
	end
end

--[=[
	Cancela o drag-and-drop
	
	@return void
]=]
function AvatarEditor:CancelDragDrop(): ()
	self._isDragging = false
	self._selectedItem = nil
	
	Logger:Debug("Drag-drop cancelado")
	EventBus:Emit("ItemDragCancelled")
end

--[=[
	Ajusta a escala de uma parte do corpo
	
	@param bodyPart string
	@param scale number
	@return boolean, string?
]=]
function AvatarEditor:AdjustScale(bodyPart: string, scale: number): (boolean, string?)
	if not self._avatarManager then
		return false, "AvatarManager não inicializado"
	end
	
	local success, err = self._avatarManager:UpdateScale(bodyPart, scale)
	
	if success then
		Logger:Debug("Escala ajustada: %s = %f", bodyPart, scale)
		EventBus:Emit("ScaleAdjusted", bodyPart, scale)
		return true
	else
		return false, err
	end
end

--[=[
	Ajusta a cor de uma parte do corpo
	
	@param bodyPart string
	@param color Color3
	@return boolean, string?
]=]
function AvatarEditor:AdjustColor(bodyPart: string, color: Color3): (boolean, string?)
	if not self._avatarManager then
		return false, "AvatarManager não inicializado"
	end
	
	local success, err = self._avatarManager:UpdateColor(bodyPart, color)
	
	if success then
		Logger:Debug("Cor ajustada: %s", bodyPart)
		EventBus:Emit("ColorAdjusted", bodyPart, color)
		return true
	else
		return false, err
	end
end

--[=[
	Rotaciona o avatar no viewport
	
	@param angle number
	@return void
]=]
function AvatarEditor:RotateAvatar(angle: number): ()
	if not self._viewportManager then
		return
	end
	
	self._viewportManager:Rotate(angle)
	Logger:Debug("Avatar rotacionado: %f graus", angle)
end

--[=[
	Faz zoom no avatar
	
	@param delta number
	@return void
]=]
function AvatarEditor:ZoomAvatar(delta: number): ()
	if not self._viewportManager then
		return
	end
	
	self._viewportManager:Zoom(delta)
	Logger:Debug("Zoom alterado: %f", delta)
end

--[=[
	Desfaz a última ação
	
	@return boolean
]=]
function AvatarEditor:Undo(): boolean
	if not self._avatarManager then
		return false
	end
	
	local success = self._avatarManager:Undo()
	
	if success then
		Logger:Debug("Undo executado")
		EventBus:Emit("AvatarUndone")
	end
	
	return success
end

--[=[
	Refaz a última ação desfeita
	
	@return boolean
]=]
function AvatarEditor:Redo(): boolean
	if not self._avatarManager then
		return false
	end
	
	local success = self._avatarManager:Redo()
	
	if success then
		Logger:Debug("Redo executado")
		EventBus:Emit("AvatarRedone")
	end
	
	return success
end

--[=[
	Reseta o avatar para o padrão
	
	@return void
]=]
function AvatarEditor:ResetAvatar(): ()
	if not self._avatarManager then
		return
	end
	
	self._avatarManager:Reset()
	Logger:Debug("Avatar resetado")
	EventBus:Emit("AvatarReset")
end

--[=[
	Obtém o estado atual do editor
	
	@return { isDragging: boolean, selectedItem: number?, canUndo: boolean, canRedo: boolean }
]=]
function AvatarEditor:GetState(): { isDragging: boolean, selectedItem: number?, canUndo: boolean, canRedo: boolean }
	return {
		isDragging = self._isDragging,
		selectedItem = self._selectedItem,
		canUndo = self._avatarManager and self._avatarManager:CanUndo() or false,
		canRedo = self._avatarManager and self._avatarManager:CanRedo() or false,
	}
end

return AvatarEditor
