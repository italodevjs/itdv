--[=[
	@class ViewportManager
	
	Gerenciador de viewport 3D para visualização de avatares
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)

local ViewportManager = {
	_viewport = nil,
	_camera = nil,
	_character = nil,
	_humanoid = nil,
	_rotation = 0,
	_zoom = 5,
	_minZoom = 2,
	_maxZoom = 15,
}

--[=[
	Inicializa o gerenciador de viewport
	
	@param parent Instance
	@return boolean, string?
]=]
function ViewportManager:Initialize(parent: Instance): (boolean, string?)
	if not parent then
		return false, "Parent não pode ser nil"
	end
	
	-- Criar ViewportFrame
	self._viewport = Instance.new("ViewportFrame")
	self._viewport.Name = "AvatarViewport"
	self._viewport.Size = UDim2.new(1, 0, 1, 0)
	self._viewport.Position = UDim2.new(0, 0, 0, 0)
	self._viewport.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
	self._viewport.BorderSizePixel = 0
	self._viewport.Parent = parent
	
	-- Criar câmera
	self._camera = Instance.new("Camera")
	self._camera.Parent = self._viewport
	self._viewport.CurrentCamera = self._camera
	
	Logger:Debug("ViewportManager inicializado")
	
	return true
end

--[=[
	Carrega um personagem no viewport
	
	@param character Instance
	@return boolean, string?
]=]
function ViewportManager:LoadCharacter(character: Instance): (boolean, string?)
	if not character then
		return false, "Personagem não pode ser nil"
	end
	
	-- Remover personagem anterior
	if self._character then
		self._character:Destroy()
	end
	
	-- Clonar personagem
	self._character = character:Clone()
	self._character.Parent = self._viewport
	
	-- Obter humanoid
	self._humanoid = self._character:FindFirstChild("Humanoid")
	if not self._humanoid then
		return false, "Humanoid não encontrado"
	end
	
	-- Posicionar câmera
	self:_updateCamera()
	
	Logger:Debug("Personagem carregado no viewport")
	EventBus:Emit("CharacterLoaded")
	
	return true
end

--[=[
	Rotaciona a câmera
	
	@param angle number (em graus)
	@return void
]=]
function ViewportManager:Rotate(angle: number): ()
	self._rotation = (self._rotation + angle) % 360
	self:_updateCamera()
	
	Logger:Debug("Câmera rotacionada: %f graus", self._rotation)
	EventBus:Emit("CameraRotated", self._rotation)
end

--[=[
	Define a rotação da câmera
	
	@param angle number (em graus)
	@return void
]=]
function ViewportManager:SetRotation(angle: number): ()
	self._rotation = angle % 360
	self:_updateCamera()
	
	Logger:Debug("Rotação definida: %f graus", self._rotation)
	EventBus:Emit("CameraRotated", self._rotation)
end

--[=[
	Faz zoom na câmera
	
	@param delta number
	@return void
]=]
function ViewportManager:Zoom(delta: number): ()
	self._zoom = math.clamp(self._zoom + delta, self._minZoom, self._maxZoom)
	self:_updateCamera()
	
	Logger:Debug("Zoom alterado: %f", self._zoom)
	EventBus:Emit("CameraZoomed", self._zoom)
end

--[=[
	Define o zoom da câmera
	
	@param zoom number
	@return void
]=]
function ViewportManager:SetZoom(zoom: number): ()
	self._zoom = math.clamp(zoom, self._minZoom, self._maxZoom)
	self:_updateCamera()
	
	Logger:Debug("Zoom definido: %f", self._zoom)
	EventBus:Emit("CameraZoomed", self._zoom)
end

--[=[
	Obtém o zoom atual
	
	@return number
]=]
function ViewportManager:GetZoom(): number
	return self._zoom
end

--[=[
	Obtém a rotação atual
	
	@return number
]=]
function ViewportManager:GetRotation(): number
	return self._rotation
end

--[=[
	Atualiza a posição e rotação da câmera
	
	@return void
]=]
function ViewportManager:_updateCamera(): ()
	if not self._camera or not self._character then
		return
	end
	
	-- Calcular posição da câmera
	local humanoidRootPart = self._character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return
	end
	
	local centerPosition = humanoidRootPart.Position
	local rotationRadians = math.rad(self._rotation)
	
	-- Calcular posição da câmera em torno do personagem
	local cameraDistance = self._zoom
	local cameraX = centerPosition.X + math.sin(rotationRadians) * cameraDistance
	local cameraY = centerPosition.Y + 3
	local cameraZ = centerPosition.Z + math.cos(rotationRadians) * cameraDistance
	
	self._camera.CFrame = CFrame.new(
		Vector3.new(cameraX, cameraY, cameraZ),
		centerPosition + Vector3.new(0, 2, 0)
	)
end

--[=[
	Limpa o viewport
	
	@return void
]=]
function ViewportManager:Clear(): ()
	if self._character then
		self._character:Destroy()
		self._character = nil
	end
	
	if self._viewport then
		self._viewport:Destroy()
		self._viewport = nil
	end
	
	self._camera = nil
	self._humanoid = nil
	
	Logger:Debug("Viewport limpo")
end

--[=[
	Tira uma screenshot do viewport
	
	@return string? (base64 encoded image)
]=]
function ViewportManager:Screenshot(): string?
	if not self._viewport then
		return nil
	end
	
	-- Nota: Esta é uma implementação simplificada
	-- Em produção, você usaria WriteMesh ou outra abordagem
	Logger:Debug("Screenshot solicitado")
	
	return nil
end

return ViewportManager
