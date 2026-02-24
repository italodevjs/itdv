# ITDV - Quick Start Guide

Comece a usar ITDV em menos de 5 minutos!

## 1. Instalação

### Via Wally

```bash
# Clone o repositório
git clone https://github.com/italodevjs/itdv.git
cd itdv

# Instale dependências
wally install
```

### Manual

1. Copie a pasta `src` para `ReplicatedStorage/Packages/itdv`
2. Pronto!

## 2. Uso Básico

### No Servidor

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

-- Configurar
ITDV:Configure({
    Theme = "dark",
    DataStoreEnabled = true,
})

-- Iniciar
local success, err = ITDV:Start()
if not success then
    print("Erro:", err)
end
```

### No Cliente

```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)

-- Configurar
ITDV:Configure({
    Theme = "dark",
})

-- Iniciar
ITDV:Start()

-- Abrir interface
ITDV:SetOpen(true)
```

## 3. Exemplos Comuns

### Customizar Avatar

```lua
local avatarManager = ITDV:GetService("AvatarManager")

-- Equipar item
avatarManager:EquipItem(12345)

-- Alterar escala
avatarManager:UpdateScale("Head", 1.5)

-- Alterar cor
avatarManager:UpdateColor("Torso", Color3.fromRGB(255, 0, 0))
```

### Alterar Tema

```lua
local themeManager = ITDV:GetService("ThemeManager")

-- Usar tema pré-configurado
themeManager:SetTheme("Dark")

-- Ou usar tema customizado
local customTheme = {
    Name = "MyTheme",
    Colors = { ... },
    -- ... mais propriedades
}
themeManager:SetCustomTheme(customTheme)
```

### Salvar Avatar

```lua
local userProfileService = ITDV:GetService("UserProfileService")
local avatarManager = ITDV:GetService("AvatarManager")

local userId = game.Players.LocalPlayer.UserId
local avatar = avatarManager:GetCurrentAvatar()

userProfileService:AddSavedAvatar(userId, avatar)
```

## 4. Próximos Passos

- 📖 Leia a [API Reference](docs/API.md)
- 🎨 Customize com [Customization Guide](docs/CUSTOMIZATION.md)
- 🐛 Resolva problemas com [Troubleshooting](docs/TROUBLESHOOTING.md)
- 🤝 Contribua com [Contributing Guide](CONTRIBUTING.md)

## 5. Estrutura de Arquivos

```
itdv/
├── src/
│   ├── Shared/          # Módulos compartilhados
│   ├── Client/          # Código do cliente
│   ├── Server/          # Código do servidor
│   └── init.luau        # Ponto de entrada
├── docs/                # Documentação
├── examples/            # Exemplos de uso
└── README.md            # Documentação principal
```

## 6. Configurações Comuns

```lua
ITDV:Configure({
    -- Interface
    Theme = "dark",                    -- "dark" ou "light"
    
    -- Dados
    DataStoreEnabled = true,           -- Ativar persistência
    AvatarSavingAllowed = true,        -- Permitir salvar avatares
    
    -- Limites
    MaxAccessories = 10,               -- Máximo de acessórios
    MaxSavedAvatars = 50,              -- Máximo de avatares salvos
    
    -- Funcionalidades
    EnableUGC = true,                  -- Ativar UGC
    EnableFeatured = true,             -- Ativar itens em destaque
    
    -- Debug
    Debug = false,                     -- Modo debug
})
```

## 7. Eventos

```lua
-- Ouvir eventos
ITDV.EventBus:On("AvatarUpdated", function(avatar)
    print("Avatar atualizado!")
end)

ITDV.EventBus:On("ItemEquipped", function(itemId)
    print("Item equipado:", itemId)
end)

-- Aguardar evento
local success = pcall(function()
    ITDV.EventBus:Wait("AvatarSaved", 30)
    print("Avatar foi salvo!")
end)
```

## 8. Troubleshooting

**ITDV não inicia?**
```lua
local success, err = ITDV:Start()
print("Erro:", err)
```

**Dados não salvam?**
```lua
local enabled = ITDV.Config:Get("DataStoreEnabled")
print("DataStore ativado:", enabled)
```

**UI não aparece?**
```lua
local uiManager = ITDV:GetService("UIManager")
print("UI aberta:", uiManager:IsOpen())
```

Veja [Troubleshooting Guide](docs/TROUBLESHOOTING.md) para mais soluções.

---

**Pronto para começar? Veja [README.md](README.md) para mais informações!**
