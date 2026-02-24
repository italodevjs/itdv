--[=[
	@class ThemeManager
	
	Gerenciador de temas para ITDV
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)
local Validators = require(script.Parent.Parent.Parent.Shared.Validators)
local Utils = require(script.Parent.Parent.Parent.Shared.Utils)

local DarkTheme = require(script.Parent.Themes.Dark)
local LightTheme = require(script.Parent.Themes.Light)

local ThemeManager = {
	_currentTheme = DarkTheme,
	_themes = {
		Dark = DarkTheme,
		Light = LightTheme,
	},
	_customThemes = {},
}

--[=[
	Inicializa o gerenciador de temas
	
	@param initialTheme any?
	@return void
]=]
function ThemeManager:Initialize(initialTheme: any?): ()
	Logger:Debug("Inicializando ThemeManager")
	
	if initialTheme then
		if type(initialTheme) == "string" then
			self:SetTheme(initialTheme)
		elseif type(initialTheme) == "table" then
			self:SetCustomTheme(initialTheme)
		end
	end
end

--[=[
	Obtém o tema atual
	
	@return any
]=]
function ThemeManager:GetCurrentTheme(): any
	return Utils.DeepClone(self._currentTheme)
end

--[=[
	Define um tema pré-configurado
	
	@param themeName string
	@return boolean, string?
]=]
function ThemeManager:SetTheme(themeName: string): (boolean, string?)
	if not themeName or type(themeName) ~= "string" then
		return false, "Nome do tema deve ser uma string"
	end
	
	-- Verificar temas pré-configurados
	if self._themes[themeName] then
		self._currentTheme = Utils.DeepClone(self._themes[themeName])
		Logger:Info("Tema alterado para: %s", themeName)
		EventBus:Emit("ThemeChanged", themeName)
		return true
	end
	
	-- Verificar temas customizados
	if self._customThemes[themeName] then
		self._currentTheme = Utils.DeepClone(self._customThemes[themeName])
		Logger:Info("Tema customizado ativado: %s", themeName)
		EventBus:Emit("ThemeChanged", themeName)
		return true
	end
	
	return false, "Tema não encontrado: " .. themeName
end

--[=[
	Define um tema customizado
	
	@param theme any
	@return boolean, string?
]=]
function ThemeManager:SetCustomTheme(theme: any): (boolean, string?)
	local valid, err = Validators.IsValidThemeConfig(theme)
	if not valid then
		return false, err
	end
	
	self._currentTheme = Utils.DeepClone(theme)
	
	-- Registrar como tema customizado
	if theme.Name then
		self._customThemes[theme.Name] = Utils.DeepClone(theme)
	end
	
	Logger:Info("Tema customizado definido")
	EventBus:Emit("ThemeChanged", theme.Name or "Custom")
	
	return true
end

--[=[
	Registra um novo tema customizado
	
	@param name string
	@param theme any
	@return boolean, string?
]=]
function ThemeManager:RegisterTheme(name: string, theme: any): (boolean, string?)
	if not name or type(name) ~= "string" then
		return false, "Nome do tema deve ser uma string"
	end
	
	local valid, err = Validators.IsValidThemeConfig(theme)
	if not valid then
		return false, err
	end
	
	self._customThemes[name] = Utils.DeepClone(theme)
	Logger:Debug("Tema registrado: %s", name)
	
	return true
end

--[=[
	Obtém uma cor do tema atual
	
	@param colorKey string
	@return Color3?
]=]
function ThemeManager:GetColor(colorKey: string): Color3?
	if not colorKey or type(colorKey) ~= "string" then
		return nil
	end
	
	if self._currentTheme.Colors and self._currentTheme.Colors[colorKey] then
		return self._currentTheme.Colors[colorKey]
	end
	
	return nil
end

--[=[
	Obtém uma fonte do tema atual
	
	@param fontKey string
	@return string?
]=]
function ThemeManager:GetFont(fontKey: string): string?
	if not fontKey or type(fontKey) ~= "string" then
		return nil
	end
	
	if self._currentTheme.Font and self._currentTheme.Font[fontKey] then
		return self._currentTheme.Font[fontKey]
	end
	
	return nil
end

--[=[
	Obtém um tamanho de fonte do tema atual
	
	@param sizeKey string
	@return number?
]=]
function ThemeManager:GetTextSize(sizeKey: string): number?
	if not sizeKey or type(sizeKey) ~= "string" then
		return nil
	end
	
	if self._currentTheme.TextSize and self._currentTheme.TextSize[sizeKey] then
		return self._currentTheme.TextSize[sizeKey]
	end
	
	return nil
end

--[=[
	Obtém um espaçamento do tema atual
	
	@param spacingKey string
	@return number?
]=]
function ThemeManager:GetSpacing(spacingKey: string): number?
	if not spacingKey or type(spacingKey) ~= "string" then
		return nil
	end
	
	if self._currentTheme.Spacing and self._currentTheme.Spacing[spacingKey] then
		return self._currentTheme.Spacing[spacingKey]
	end
	
	return nil
end

--[=[
	Obtém um raio de canto do tema atual
	
	@param radiusKey string
	@return UDim?
]=]
function ThemeManager:GetCornerRadius(radiusKey: string): UDim?
	if not radiusKey or type(radiusKey) ~= "string" then
		return nil
	end
	
	if self._currentTheme.CornerRadius and self._currentTheme.CornerRadius[radiusKey] then
		return self._currentTheme.CornerRadius[radiusKey]
	end
	
	return nil
end

--[=[
	Obtém todos os temas disponíveis
	
	@return { string }
]=]
function ThemeManager:GetAvailableThemes(): { string }
	local themes = {}
	
	for name in pairs(self._themes) do
		table.insert(themes, name)
	end
	
	for name in pairs(self._customThemes) do
		table.insert(themes, name)
	end
	
	return themes
end

--[=[
	Remove um tema customizado
	
	@param name string
	@return boolean
]=]
function ThemeManager:RemoveTheme(name: string): boolean
	if not self._customThemes[name] then
		return false
	end
	
	self._customThemes[name] = nil
	Logger:Debug("Tema removido: %s", name)
	
	return true
end

--[=[
	Exporta o tema atual como tabela
	
	@return string
]=]
function ThemeManager:ExportTheme(): string
	local success, result = pcall(function()
		return game:GetService("HttpService"):JSONEncode(self._currentTheme)
	end)
	
	if success then
		return result
	end
	
	return "{}"
end

--[=[
	Importa um tema de uma string JSON
	
	@param jsonString string
	@return boolean, string?
]=]
function ThemeManager:ImportTheme(jsonString: string): (boolean, string?)
	if type(jsonString) ~= "string" then
		return false, "JSON string inválido"
	end
	
	local success, result = pcall(function()
		return game:GetService("HttpService"):JSONDecode(jsonString)
	end)
	
	if not success then
		return false, "Erro ao decodificar JSON"
	end
	
	return self:SetCustomTheme(result)
end

return ThemeManager
