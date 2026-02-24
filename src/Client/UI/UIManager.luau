--[=[
	@class UIManager
	
	Gerenciador de interface de usuário para ITDV
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local ThemeManager = require(script.Parent.ThemeManager)

local UIManager = {
	_screenGui = nil,
	_screens = {},
	_currentScreen = nil,
	_isOpen = false,
}

--[=[
	Inicializa o gerenciador de UI
	
	@return boolean, string?
]=]
function UIManager:Initialize(): (boolean, string?)
	Logger:Debug("Inicializando UIManager")
	
	-- Criar ScreenGui
	local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	
	self._screenGui = Instance.new("ScreenGui")
	self._screenGui.Name = "ITDVGui"
	self._screenGui.ResetOnSpawn = false
	self._screenGui.DisplayOrder = 999
	self._screenGui.Parent = playerGui
	
	Logger:Info("UIManager inicializado")
	
	return true
end

--[=[
	Abre a interface
	
	@return void
]=]
function UIManager:Open(): ()
	if self._isOpen then
		return
	end
	
	if self._screenGui then
		self._screenGui.Enabled = true
	end
	
	self._isOpen = true
	Logger:Debug("UI aberta")
	EventBus:Emit("UIOpened")
end

--[=[
	Fecha a interface
	
	@return void
]=]
function UIManager:Close(): ()
	if not self._isOpen then
		return
	end
	
	if self._screenGui then
		self._screenGui.Enabled = false
	end
	
	self._isOpen = false
	Logger:Debug("UI fechada")
	EventBus:Emit("UIClosed")
end

--[=[
	Alterna a interface
	
	@return void
]=]
function UIManager:Toggle(): ()
	if self._isOpen then
		self:Close()
	else
		self:Open()
	end
end

--[=[
	Verifica se a interface está aberta
	
	@return boolean
]=]
function UIManager:IsOpen(): boolean
	return self._isOpen
end

--[=[
	Registra uma tela
	
	@param name string
	@param screen Instance
	@return void
]=]
function UIManager:RegisterScreen(name: string, screen: Instance): ()
	if not name or type(name) ~= "string" then
		error("Nome da tela deve ser uma string")
	end
	
	if not screen then
		error("Tela não pode ser nil")
	end
	
	self._screens[name] = screen
	Logger:Debug("Tela registrada: %s", name)
end

--[=[
	Mostra uma tela
	
	@param name string
	@return boolean, string?
]=]
function UIManager:ShowScreen(name: string): (boolean, string?)
	if not name or type(name) ~= "string" then
		return false, "Nome da tela deve ser uma string"
	end
	
	if not self._screens[name] then
		return false, "Tela não encontrada: " .. name
	end
	
	-- Ocultar tela atual
	if self._currentScreen then
		self._currentScreen.Visible = false
	end
	
	-- Mostrar nova tela
	self._currentScreen = self._screens[name]
	self._currentScreen.Visible = true
	
	Logger:Debug("Tela exibida: %s", name)
	EventBus:Emit("ScreenChanged", name)
	
	return true
end

--[=[
	Obtém a tela atual
	
	@return string?
]=]
function UIManager:GetCurrentScreen(): string?
	for name, screen in pairs(self._screens) do
		if screen == self._currentScreen then
			return name
		end
	end
	
	return nil
end

--[=[
	Obtém o ScreenGui
	
	@return ScreenGui?
]=]
function UIManager:GetScreenGui(): ScreenGui?
	return self._screenGui
end

--[=[
	Limpa a UI
	
	@return void
]=]
function UIManager:Clear(): ()
	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
	
	self._screens = {}
	self._currentScreen = nil
	self._isOpen = false
	
	Logger:Debug("UI limpa")
end

return UIManager
