--[=[
	Exemplo Básico de Uso do ITDV
	
	Este exemplo mostra como usar ITDV em um jogo Roblox
]=]

-- ============================================================================
-- SERVIDOR
-- ============================================================================

local ServerScript = [[
	local ITDV = require(game.ServerScriptService.Packages.itdv)
	
	-- Configurar ITDV
	ITDV:Configure({
		Theme = "dark",
		DataStoreEnabled = true,
		AvatarSavingAllowed = true,
		MaxAccessories = 10,
		MaxSavedAvatars = 50,
		EnableUGC = true,
		EnableFeatured = true,
		Debug = false,
	})
	
	-- Iniciar ITDV
	local success, err = ITDV:Start()
	if not success then
		print("Erro ao iniciar ITDV:", err)
		return
	end
	
	-- Registrar listeners para eventos
	ITDV.EventBus:On("AvatarUpdated", function()
		print("Avatar foi atualizado!")
	end)
	
	ITDV.EventBus:On("ItemEquipped", function(itemId)
		print("Item equipado:", itemId)
	end)
	
	-- Acessar informações de debug
	local debugInfo = ITDV:GetDebugInfo()
	print("Debug Info:", debugInfo)
]]

-- ============================================================================
-- CLIENTE
-- ============================================================================

local ClientScript = [[
	local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
	
	-- Configurar ITDV
	ITDV:Configure({
		Theme = "dark",
		Debug = false,
	})
	
	-- Iniciar ITDV
	local success, err = ITDV:Start()
	if not success then
		print("Erro ao iniciar ITDV:", err)
		return
	end
	
	-- Abrir interface
	ITDV:SetOpen(true)
	
	-- Ou alternar
	-- ITDV:ToggleOpen()
	
	-- Registrar listeners para eventos
	ITDV.EventBus:On("UIOpened", function()
		print("Interface aberta!")
	end)
	
	ITDV.EventBus:On("UIClosed", function()
		print("Interface fechada!")
	end)
	
	-- Acessar informações de debug
	local debugInfo = ITDV:GetDebugInfo()
	print("Debug Info:", debugInfo)
	
	-- Aguardar um evento com timeout
	task.spawn(function()
		local success = pcall(function()
			ITDV.EventBus:Wait("AvatarUpdated", 30)
			print("Avatar foi atualizado!")
		end)
		
		if not success then
			print("Timeout aguardando avatar update")
		end
	end)
]]

-- ============================================================================
-- EXEMPLO COM TEMAS CUSTOMIZADOS
-- ============================================================================

local CustomThemeExample = [[
	local ITDV = require(game.ServerScriptService.Packages.itdv)
	
	-- Criar tema customizado
	local CustomTheme = {
		Name = "MyCustomTheme",
		Colors = {
			Primary = Color3.fromRGB(100, 150, 255),
			Secondary = Color3.fromRGB(200, 100, 255),
			Accent = Color3.fromRGB(255, 150, 100),
			Background = Color3.fromRGB(20, 20, 30),
			Surface = Color3.fromRGB(40, 40, 60),
			Text = Color3.fromRGB(255, 255, 255),
			TextSecondary = Color3.fromRGB(200, 200, 200),
			Success = Color3.fromRGB(100, 200, 100),
			Warning = Color3.fromRGB(255, 200, 100),
			Error = Color3.fromRGB(255, 100, 100),
			Info = Color3.fromRGB(100, 200, 255),
		},
		Font = {
			Body = "rbxasset://fonts/families/Montserrat.json",
			Heading = "rbxasset://fonts/families/Montserrat.json",
			Monospace = "rbxasset://fonts/families/Courier.json",
		},
		FontWeight = {
			Body = Enum.FontWeight.Regular,
			Bold = Enum.FontWeight.Bold,
			Heading = Enum.FontWeight.Bold,
		},
		TextSize = {
			Small = 12,
			Base = 14,
			Large = 16,
			XLarge = 18,
		},
		CornerRadius = {
			Small = UDim.new(0, 4),
			Base = UDim.new(0, 8),
			Large = UDim.new(0, 12),
		},
		Spacing = {
			XSmall = 4,
			Small = 8,
			Base = 16,
			Large = 24,
			XLarge = 32,
		},
	}
	
	-- Usar tema customizado
	ITDV:Configure({
		Theme = CustomTheme,
	})
	
	ITDV:Start()
]]

-- ============================================================================
-- EXEMPLO COM LOGGING AVANÇADO
-- ============================================================================

local AdvancedLoggingExample = [[
	local ITDV = require(game.ServerScriptService.Packages.itdv)
	
	-- Iniciar com debug ativado
	ITDV:Configure({
		Debug = true,
	})
	
	ITDV:Start()
	
	-- Ativar modo debug
	ITDV.Logger:EnableDebug()
	
	-- Fazer alguns logs
	ITDV.Logger:Debug("Mensagem de debug")
	ITDV.Logger:Info("Mensagem de informação")
	ITDV.Logger:Warn("Mensagem de aviso")
	ITDV.Logger:Error("Mensagem de erro")
	
	-- Obter histórico de logs
	local history = ITDV.Logger:GetHistory("DEBUG", 50)
	for _, logEntry in ipairs(history) do
		print(logEntry.level .. ": " .. logEntry.message)
	end
	
	-- Exportar logs
	local logsString = ITDV.Logger:Export()
	print(logsString)
	
	-- Obter estatísticas
	local stats = ITDV.Logger:GetStats()
	print("Total de logs:", stats.total)
	print("Por nível:", stats.byLevel)
]]

print("Exemplos de uso do ITDV criados!")
print("Veja os comentários acima para entender como usar cada funcionalidade.")
