# ITDV API Reference

Documentação completa da API do ITDV.

## Índice

- [Inicialização](#inicialização)
- [Configuração](#configuração)
- [Eventos](#eventos)
- [Avatar Manager](#avatar-manager)
- [Theme Manager](#theme-manager)
- [UI Manager](#ui-manager)
- [Logger](#logger)
- [Data Store](#data-store)

---

## Inicialização

### Server

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

-- Configurar
ITDV:Configure({
    Theme = "dark",
    DataStoreEnabled = true,
    MaxAccessories = 10,
})

-- Iniciar
local success, err = ITDV:Start()
if not success then
    print("Erro:", err)
end
```

### Client

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)

-- Configurar
ITDV:Configure({
    Theme = "dark",
})

-- Iniciar
local success, err = ITDV:Start()
if not success then
    print("Erro:", err)
end

-- Abrir UI
ITDV:SetOpen(true)
```

---

## Configuração

### `Config:Get(key: string?): any`

Obtém uma configuração.

```lua
local allConfig = ITDV.Config:Get()
local maxAccessories = ITDV.Config:Get("MaxAccessories")
```

### `Config:Set(key: string, value: any): (boolean, string?)`

Define uma configuração.

```lua
local success, err = ITDV.Config:Set("MaxAccessories", 15)
if not success then
    print("Erro:", err)
end
```

### `Config:Update(newConfig: table): (boolean, string?)`

Atualiza múltiplas configurações.

```lua
local success, err = ITDV.Config:Update({
    MaxAccessories = 15,
    MaxSavedAvatars = 100,
})
```

### `Config:Watch(key: string, callback: function): function`

Observa mudanças em uma configuração.

```lua
local unwatch = ITDV.Config:Watch("MaxAccessories", function(newValue, oldValue)
    print("MaxAccessories mudou de", oldValue, "para", newValue)
end)

-- Parar de observar
unwatch()
```

---

## Eventos

### `EventBus:On(eventName: string, listener: function): EventConnection`

Registra um listener para um evento.

```lua
local connection = ITDV.EventBus:On("AvatarUpdated", function(avatar)
    print("Avatar atualizado!")
end)

-- Desconectar
connection:Disconnect()
```

### `EventBus:Once(eventName: string, listener: function): EventConnection`

Registra um listener que dispara apenas uma vez.

```lua
ITDV.EventBus:Once("ItemEquipped", function(itemId)
    print("Item equipado:", itemId)
end)
```

### `EventBus:Emit(eventName: string, ...: any): void`

Dispara um evento.

```lua
ITDV.EventBus:Emit("CustomEvent", "arg1", "arg2")
```

### `EventBus:Wait(eventName: string, timeout: number?): ...any`

Aguarda um evento.

```lua
local success = pcall(function()
    local itemId = ITDV.EventBus:Wait("ItemEquipped", 30)
    print("Item equipado:", itemId)
end)

if not success then
    print("Timeout aguardando item")
end
```

### Eventos Disponíveis

- `AvatarUpdated` - Avatar foi atualizado
- `ItemEquipped` - Item foi equipado
- `ItemUnequipped` - Item foi desequipado
- `AvatarSaved` - Avatar foi salvo
- `AvatarDeleted` - Avatar foi deletado
- `ThemeChanged` - Tema foi alterado
- `UIOpened` - Interface foi aberta
- `UIClosed` - Interface foi fechada
- `ScreenChanged` - Tela foi alterada

---

## Avatar Manager

### `AvatarManager:GetCurrentAvatar(): AvatarData`

Obtém o avatar atual.

```lua
local avatar = ITDV:GetService("AvatarManager"):GetCurrentAvatar()
print("Avatar:", avatar.Name)
```

### `AvatarManager:SetCurrentAvatar(avatar: AvatarData): (boolean, string?)`

Define o avatar atual.

```lua
local success, err = ITDV:GetService("AvatarManager"):SetCurrentAvatar(newAvatar)
```

### `AvatarManager:EquipItem(itemId: number, assetType: Enum.AvatarAssetType): (boolean, string?)`

Equipa um item.

```lua
local success, err = ITDV:GetService("AvatarManager"):EquipItem(12345, Enum.AvatarAssetType.Hat)
if success then
    print("Item equipado!")
end
```

### `AvatarManager:UnequipItem(itemId: number): (boolean, string?)`

Desequipa um item.

```lua
local success, err = ITDV:GetService("AvatarManager"):UnequipItem(12345)
```

### `AvatarManager:UpdateScale(bodyPart: string, scale: number): (boolean, string?)`

Atualiza a escala de uma parte do corpo.

```lua
local success, err = ITDV:GetService("AvatarManager"):UpdateScale("Head", 1.2)
```

### `AvatarManager:UpdateColor(bodyPart: string, color: Color3): (boolean, string?)`

Atualiza a cor de uma parte do corpo.

```lua
local success, err = ITDV:GetService("AvatarManager"):UpdateColor("Torso", Color3.fromRGB(255, 0, 0))
```

### `AvatarManager:Undo(): boolean`

Desfaz a última ação.

```lua
if ITDV:GetService("AvatarManager"):Undo() then
    print("Undo executado")
end
```

### `AvatarManager:Redo(): boolean`

Refaz a última ação desfeita.

```lua
if ITDV:GetService("AvatarManager"):Redo() then
    print("Redo executado")
end
```

---

## Theme Manager

### `ThemeManager:SetTheme(themeName: string): (boolean, string?)`

Define um tema pré-configurado.

```lua
local success, err = ITDV:GetService("ThemeManager"):SetTheme("Dark")
```

### `ThemeManager:SetCustomTheme(theme: table): (boolean, string?)`

Define um tema customizado.

```lua
local customTheme = {
    Name = "MyTheme",
    Colors = { ... },
    -- ... mais propriedades
}

local success, err = ITDV:GetService("ThemeManager"):SetCustomTheme(customTheme)
```

### `ThemeManager:GetColor(colorKey: string): Color3?`

Obtém uma cor do tema atual.

```lua
local primaryColor = ITDV:GetService("ThemeManager"):GetColor("Primary")
```

### `ThemeManager:GetSpacing(spacingKey: string): number?`

Obtém um espaçamento do tema atual.

```lua
local baseSpacing = ITDV:GetService("ThemeManager"):GetSpacing("Base")
```

---

## UI Manager

### `UIManager:Open(): void`

Abre a interface.

```lua
ITDV:GetService("UIManager"):Open()
```

### `UIManager:Close(): void`

Fecha a interface.

```lua
ITDV:GetService("UIManager"):Close()
```

### `UIManager:Toggle(): void`

Alterna a interface.

```lua
ITDV:GetService("UIManager"):Toggle()
```

### `UIManager:IsOpen(): boolean`

Verifica se a interface está aberta.

```lua
if ITDV:GetService("UIManager"):IsOpen() then
    print("UI está aberta")
end
```

---

## Logger

### `Logger:Debug(message: string, ...: any): void`

Log de debug.

```lua
ITDV.Logger:Debug("Valor: %d", 42)
```

### `Logger:Info(message: string, ...: any): void`

Log de informação.

```lua
ITDV.Logger:Info("Avatar salvo com sucesso")
```

### `Logger:Warn(message: string, ...: any): void`

Log de aviso.

```lua
ITDV.Logger:Warn("Limite de acessórios próximo")
```

### `Logger:Error(message: string, ...: any): void`

Log de erro.

```lua
ITDV.Logger:Error("Falha ao salvar: %s", err)
```

### `Logger:GetHistory(level: LogLevel?, limit: number?): table`

Obtém o histórico de logs.

```lua
local logs = ITDV.Logger:GetHistory("ERROR", 50)
for _, log in ipairs(logs) do
    print(log.message)
end
```

---

## Data Store

### `DataStore:SaveData(storeName: string, key: string, data: any): (boolean, string?)`

Salva dados.

```lua
local success, err = ITDV:GetService("DataStore"):SaveData("Users", "player_123", avatarData)
```

### `DataStore:LoadData(storeName: string, key: string): (any?, string?)`

Carrega dados.

```lua
local data, err = ITDV:GetService("DataStore"):LoadData("Users", "player_123")
if data then
    print("Dados carregados!")
end
```

### `DataStore:RemoveData(storeName: string, key: string): (boolean, string?)`

Remove dados.

```lua
local success, err = ITDV:GetService("DataStore"):RemoveData("Users", "player_123")
```

---

## Tipos

### AvatarData

```lua
type AvatarData = {
    UserId: number,
    AvatarId: string,
    Name: string,
    Accessories: { number },
    Clothing: { number },
    BodyParts: { number },
    Scales: {
        Head: number,
        Torso: number,
        LeftArm: number,
        RightArm: number,
        LeftLeg: number,
        RightLeg: number,
    },
    Colors: {
        Head: Color3,
        Torso: Color3,
        LeftArm: Color3,
        RightArm: Color3,
        LeftLeg: Color3,
        RightLeg: Color3,
    },
    CreatedAt: number,
    UpdatedAt: number,
    IsPublic: boolean,
}
```

### ThemeConfig

```lua
type ThemeConfig = {
    Name: string,
    Colors: { [string]: Color3 },
    Font: { [string]: string },
    FontWeight: { [string]: Enum.FontWeight },
    TextSize: { [string]: number },
    CornerRadius: { [string]: UDim },
    Spacing: { [string]: number },
}
```

---

## Exemplos Completos

### Exemplo 1: Customizar Avatar

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
ITDV:Start()

local avatarManager = ITDV:GetService("AvatarManager")

-- Equipar item
avatarManager:EquipItem(12345, Enum.AvatarAssetType.Hat)

-- Alterar escala
avatarManager:UpdateScale("Head", 1.5)

-- Alterar cor
avatarManager:UpdateColor("Torso", Color3.fromRGB(255, 0, 0))

-- Desfazer
avatarManager:Undo()
```

### Exemplo 2: Alternar Tema

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)
ITDV:Start()

local themeManager = ITDV:GetService("ThemeManager")

-- Alternar entre temas
themeManager:SetTheme("Dark")
task.wait(2)
themeManager:SetTheme("Light")
```

### Exemplo 3: Salvar e Carregar Avatar

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)
ITDV:Start()

local dataStore = ITDV:GetService("DataStore")
local avatarManager = ITDV:GetService("AvatarManager")

-- Salvar avatar
local avatar = avatarManager:GetCurrentAvatar()
dataStore:SaveData("Avatars", "player_123", avatar)

-- Carregar avatar
local loadedAvatar = dataStore:LoadData("Avatars", "player_123")
if loadedAvatar then
    avatarManager:SetCurrentAvatar(loadedAvatar)
end
```

---

**Última atualização:** 2026-02-24
