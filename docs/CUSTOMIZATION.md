# Guia de Customização do ITDV

Este guia mostra como customizar o ITDV para suas necessidades específicas.

## Índice

- [Temas](#temas)
- [Configurações](#configurações)
- [Componentes de UI](#componentes-de-ui)
- [Serviços Customizados](#serviços-customizados)
- [Eventos](#eventos)

---

## Temas

### Criar um Tema Customizado

```lua
local customTheme = {
    Name = "MyAwesomeTheme",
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

-- Usar o tema
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
ITDV:Start()

local themeManager = ITDV:GetService("ThemeManager")
themeManager:SetCustomTheme(customTheme)
```

### Registrar um Tema para Reutilização

```lua
local themeManager = ITDV:GetService("ThemeManager")

-- Registrar o tema
local success, err = themeManager:RegisterTheme("MyAwesomeTheme", customTheme)
if success then
    print("Tema registrado!")
end

-- Usar o tema registrado
themeManager:SetTheme("MyAwesomeTheme")
```

### Acessar Cores do Tema Atual

```lua
local themeManager = ITDV:GetService("ThemeManager")

local primaryColor = themeManager:GetColor("Primary")
local baseSpacing = themeManager:GetSpacing("Base")
local baseTextSize = themeManager:GetTextSize("Base")
local baseRadius = themeManager:GetCornerRadius("Base")
```

---

## Configurações

### Configurar na Inicialização

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

ITDV:Configure({
    Theme = "dark",
    DataStoreEnabled = true,
    AvatarSavingAllowed = true,
    MaxAccessories = 15,
    MaxSavedAvatars = 100,
    EnableUGC = true,
    EnableFeatured = true,
    HiddenCoreGui = { "PlayerList", "Captures", "Emotes", "TouchControls" },
    EditModes = { "Marketplace", "Inventory", "Customize" },
    Debug = false,
})

ITDV:Start()
```

### Alterar Configurações em Tempo de Execução

```lua
-- Definir uma configuração
ITDV.Config:Set("MaxAccessories", 20)

-- Atualizar múltiplas configurações
ITDV.Config:Update({
    MaxAccessories = 20,
    MaxSavedAvatars = 200,
})

-- Observar mudanças
local unwatch = ITDV.Config:Watch("MaxAccessories", function(newValue, oldValue)
    print("MaxAccessories mudou de", oldValue, "para", newValue)
end)

-- Parar de observar
unwatch()
```

### Resetar Configurações Padrão

```lua
ITDV.Config:Reset()
```

---

## Componentes de UI

### Criar um Botão Customizado

```lua
local CreateButton = require(script.Parent.Parent.Packages.itdv.src.Client.UI.Components.Button)

local button = CreateButton(parent, {
    Name = "MyButton",
    Text = "Clique aqui",
    Size = UDim2.new(0, 200, 0, 50),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundColor3 = Color3.fromRGB(100, 150, 255),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    CornerRadius = UDim.new(0, 8),
    Padding = UDim.new(0, 10),
    OnClick = function()
        print("Botão clicado!")
    end,
})
```

### Criar um Painel Customizado

```lua
local CreatePanel = require(script.Parent.Parent.Packages.itdv.src.Client.UI.Components.Panel)

local panel = CreatePanel(parent, {
    Name = "MyPanel",
    Size = UDim2.new(0, 400, 0, 300),
    Position = UDim2.new(0, 50, 0, 50),
    BackgroundColor3 = Color3.fromRGB(40, 40, 60),
    CornerRadius = UDim.new(0, 12),
    Padding = UDim.new(0, 16),
    ListLayout = {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Vertical,
    },
})
```

### Criar um Texto Customizado

```lua
local CreateText = require(script.Parent.Parent.Packages.itdv.src.Client.UI.Components.Text)

local text = CreateText(parent, {
    Name = "MyText",
    Text = "Olá, Mundo!",
    Size = UDim2.new(1, 0, 0, 30),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Gotham,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
})
```

---

## Serviços Customizados

### Criar um Serviço Customizado

```lua
local MyCustomService = {
    _data = {},
}

function MyCustomService:Initialize()
    print("Meu serviço foi inicializado!")
end

function MyCustomService:DoSomething()
    print("Fazendo algo...")
end

function MyCustomService:Stop()
    print("Meu serviço foi parado!")
end

return MyCustomService
```

### Registrar um Serviço Customizado

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)
local MyCustomService = require(script.MyCustomService)

ITDV:Start()

-- Registrar o serviço
ITDV:RegisterService("MyCustomService", MyCustomService)

-- Usar o serviço
local myService = ITDV:GetService("MyCustomService")
myService:DoSomething()
```

---

## Eventos

### Criar um Evento Customizado

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
ITDV:Start()

-- Emitir um evento customizado
ITDV.EventBus:Emit("MyCustomEvent", "arg1", "arg2")
```

### Ouvir um Evento Customizado

```lua
-- Ouvir uma vez
ITDV.EventBus:Once("MyCustomEvent", function(arg1, arg2)
    print("Evento customizado recebido:", arg1, arg2)
end)

-- Ouvir múltiplas vezes
local connection = ITDV.EventBus:On("MyCustomEvent", function(arg1, arg2)
    print("Evento customizado recebido:", arg1, arg2)
end)

-- Desconectar
connection:Disconnect()
```

### Aguardar um Evento

```lua
local success = pcall(function()
    local arg1, arg2 = ITDV.EventBus:Wait("MyCustomEvent", 30)
    print("Evento recebido:", arg1, arg2)
end)

if not success then
    print("Timeout aguardando evento")
end
```

---

## Exemplos Avançados

### Exemplo 1: Tema Dinâmico Baseado em Hora

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
ITDV:Start()

local themeManager = ITDV:GetService("ThemeManager")
local hour = os.date("*t").hour

if hour >= 6 and hour < 18 then
    themeManager:SetTheme("Light")
else
    themeManager:SetTheme("Dark")
end
```

### Exemplo 2: Sincronizar Tema com Preferências do Usuário

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)
ITDV:Start()

local userProfileService = ITDV:GetService("UserProfileService")
local userId = game.Players:GetPlayers()[1].UserId

local profile = userProfileService:GetOrCreateProfile(userId, "Player")
local theme = profile.Preferences.Theme

-- Aplicar tema
local clientITDV = require(game.Players:GetPlayers()[1].PlayerScripts.Packages.itdv)
clientITDV:GetService("ThemeManager"):SetTheme(theme)
```

### Exemplo 3: Validar Configurações Customizadas

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

local success, err = ITDV.Config:Update({
    MaxAccessories = 50,
    MaxSavedAvatars = 500,
})

if success then
    print("Configurações validadas e aplicadas!")
else
    print("Erro na configuração:", err)
end

-- Validar toda a configuração
local valid, err = ITDV.Config:Validate()
if valid then
    print("Configuração é válida!")
else
    print("Erro na validação:", err)
end
```

---

## Boas Práticas

1. **Sempre validar dados**: Use os validadores fornecidos
2. **Usar o EventBus**: Para comunicação entre módulos
3. **Observar configurações**: Use watchers para reagir a mudanças
4. **Logar informações**: Use o Logger para debugging
5. **Tratar erros**: Sempre verificar os retornos (success, err)
6. **Limpar recursos**: Desconectar listeners quando não forem mais necessários
7. **Cachear dados**: Usar o cache para melhorar performance
8. **Documentar código**: Adicionar comentários em código customizado

---

**Última atualização:** 24 de Fevereiro de 2026
