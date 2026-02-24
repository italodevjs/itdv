# Guia de Troubleshooting do ITDV

Soluções para problemas comuns ao usar ITDV.

## Índice

- [Problemas de Inicialização](#problemas-de-inicialização)
- [Problemas de Dados](#problemas-de-dados)
- [Problemas de UI](#problemas-de-ui)
- [Problemas de Performance](#problemas-de-performance)
- [Problemas de Sincronização](#problemas-de-sincronização)

---

## Problemas de Inicialização

### ITDV não inicia

**Sintoma:** `ITDV:Start()` retorna `false`

**Solução:**

1. Verifique se o módulo foi carregado corretamente:
```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)
print("ITDV carregado:", ITDV ~= nil)
```

2. Verifique a mensagem de erro:
```lua
local success, err = ITDV:Start()
if not success then
    print("Erro:", err)
end
```

3. Verifique se a configuração é válida:
```lua
local valid, err = ITDV.Config:Validate()
if not valid then
    print("Erro de configuração:", err)
end
```

### Erro: "Configuração inválida"

**Solução:**

Verifique se todas as configurações têm valores válidos:

```lua
-- Verificar cada configuração
print("MaxAccessories:", ITDV.Config:Get("MaxAccessories"))
print("MaxSavedAvatars:", ITDV.Config:Get("MaxSavedAvatars"))
print("DataStoreEnabled:", ITDV.Config:Get("DataStoreEnabled"))

-- Resetar para padrões
ITDV.Config:Reset()
```

---

## Problemas de Dados

### DataStore não salva

**Sintoma:** Dados não persistem após reiniciar

**Solução:**

1. Verifique se DataStore está ativado:
```lua
local enabled = ITDV.Config:Get("DataStoreEnabled")
print("DataStore ativado:", enabled)
```

2. Verifique se há erros no salvamento:
```lua
local dataStore = ITDV:GetService("DataStore")
local success, err = dataStore:SaveData("TestStore", "test_key", { test = true })
if not success then
    print("Erro ao salvar:", err)
end
```

3. Ative modo debug para mais informações:
```lua
ITDV.Config:Set("Debug", true)
ITDV.Logger:EnableDebug()
```

### Avatar não carrega

**Sintoma:** Avatar salvo não é restaurado

**Solução:**

1. Verifique se o avatar existe:
```lua
local userProfileService = ITDV:GetService("UserProfileService")
local profile = userProfileService:GetOrCreateProfile(userId, "Player")
print("Avatares salvos:", #profile.SavedAvatars)
```

2. Verifique se o avatar é válido:
```lua
local avatar = profile.SavedAvatars[1]
local valid, err = Validators.IsValidAvatarData(avatar)
if not valid then
    print("Avatar inválido:", err)
end
```

3. Tente carregar manualmente:
```lua
local avatarManager = ITDV:GetService("AvatarManager")
local success, err = avatarManager:SetCurrentAvatar(avatar)
if not success then
    print("Erro ao carregar:", err)
end
```

---

## Problemas de UI

### UI não aparece

**Sintoma:** Interface não é visível mesmo após `ITDV:SetOpen(true)`

**Solução:**

1. Verifique se a UI foi inicializada:
```lua
local uiManager = ITDV:GetService("UIManager")
print("UI aberta:", uiManager:IsOpen())
```

2. Verifique se o ScreenGui foi criado:
```lua
local screenGui = uiManager:GetScreenGui()
print("ScreenGui existe:", screenGui ~= nil)
print("ScreenGui ativado:", screenGui.Enabled)
```

3. Verifique se há conflitos com outras UIs:
```lua
-- Aumentar DisplayOrder
local screenGui = uiManager:GetScreenGui()
screenGui.DisplayOrder = 9999
```

### Tema não muda

**Sintoma:** `SetTheme()` não altera as cores

**Solução:**

1. Verifique se o tema existe:
```lua
local themeManager = ITDV:GetService("ThemeManager")
local available = themeManager:GetAvailableThemes()
print("Temas disponíveis:", table.concat(available, ", "))
```

2. Tente definir manualmente:
```lua
local success, err = themeManager:SetTheme("Dark")
if not success then
    print("Erro:", err)
end
```

3. Verifique se o tema é válido:
```lua
local theme = themeManager:GetCurrentTheme()
print("Tema atual:", theme.Name)
```

---

## Problemas de Performance

### Lag ao equipar itens

**Sintoma:** Interface congela ao equipar muitos itens

**Solução:**

1. Reduza o limite de acessórios:
```lua
ITDV.Config:Set("MaxAccessories", 5)
```

2. Ative cache:
```lua
-- Cache já está ativado por padrão
-- Verifique se está funcionando
local catalogService = ITDV:GetService("CatalogService")
local stats = catalogService:GetStats()
print("Cache size:", stats.cacheSize)
```

3. Limpe o cache periodicamente:
```lua
task.spawn(function()
    while true do
        task.wait(300) -- A cada 5 minutos
        catalogService:_invalidateCache()
    end
end)
```

### Muita memória sendo usada

**Sintoma:** Uso de RAM continua aumentando

**Solução:**

1. Limpe o histórico de avatares:
```lua
local avatarManager = ITDV:GetService("AvatarManager")
avatarManager:ClearHistory()
```

2. Limpe o histórico de buscas:
```lua
local searchService = ITDV:GetService("SearchService")
searchService:ClearSearchHistory()
```

3. Limpe o cache de perfis:
```lua
local userProfileService = ITDV:GetService("UserProfileService")
userProfileService:ClearCache()
```

---

## Problemas de Sincronização

### Dados não sincronizam entre Client e Server

**Sintoma:** Alterações no cliente não aparecem no servidor

**Solução:**

1. Verifique se há eventos sendo emitidos:
```lua
ITDV.EventBus:On("AvatarUpdated", function(avatar)
    print("Avatar atualizado no servidor!")
end)
```

2. Verifique a conexão:
```lua
-- Teste uma chamada simples
local success, err = ITDV:GetService("DataStore"):SaveData("Test", "key", { test = true })
print("Conexão OK:", success)
```

3. Ative logs detalhados:
```lua
ITDV.Logger:EnableDebug()
local logs = ITDV.Logger:GetHistory("DEBUG", 100)
for _, log in ipairs(logs) do
    print(log.message)
end
```

### Avatar desaparece após reload

**Sintoma:** Avatar customizado é perdido ao recarregar

**Solução:**

1. Verifique se está sendo salvo:
```lua
local userProfileService = ITDV:GetService("UserProfileService")
local success, err = userProfileService:AddSavedAvatar(userId, avatar)
if not success then
    print("Erro ao salvar:", err)
end
```

2. Verifique se pode ser carregado:
```lua
local avatars = userProfileService:GetSavedAvatars(userId)
print("Avatares salvos:", #avatars)
```

3. Teste o ciclo completo:
```lua
-- Salvar
userProfileService:AddSavedAvatar(userId, avatar)

-- Carregar
local loaded = userProfileService:GetSavedAvatar(userId, avatar.AvatarId)
print("Avatar carregado:", loaded ~= nil)
```

---

## Debugging Avançado

### Ativar modo debug completo

```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

-- Ativar debug
ITDV.Config:Set("Debug", true)
ITDV.Logger:EnableDebug()

-- Iniciar
ITDV:Start()

-- Exportar logs
local logs = ITDV.Logger:Export()
print(logs)
```

### Obter informações de debug

```lua
-- Servidor
local debugInfo = ITDV:GetDebugInfo()
print("Debug Info:", debugInfo)

-- Cliente
local clientDebugInfo = ITDV:GetDebugInfo()
print("Client Debug Info:", clientDebugInfo)
```

### Monitorar eventos

```lua
-- Monitorar todos os eventos
local eventNames = ITDV.EventBus:GetEventNames()
for _, eventName in ipairs(eventNames) do
    ITDV.EventBus:On(eventName, function(...)
        print("Evento:", eventName, "Args:", ...)
    end)
end
```

### Verificar estatísticas

```lua
-- Estatísticas do logger
local logStats = ITDV.Logger:GetStats()
print("Log Stats:", logStats)

-- Estatísticas do catálogo
local catalogStats = ITDV:GetService("CatalogService"):GetStats()
print("Catalog Stats:", catalogStats)

-- Estatísticas do perfil
local profileStats = ITDV:GetService("UserProfileService"):GetStats()
print("Profile Stats:", profileStats)

-- Estatísticas de busca
local searchStats = ITDV:GetService("SearchService"):GetSearchStats()
print("Search Stats:", searchStats)
```

---

## Checklist de Troubleshooting

- [ ] ITDV foi carregado corretamente?
- [ ] Configuração é válida?
- [ ] DataStore está ativado (se necessário)?
- [ ] Modo debug está ativado?
- [ ] Logs mostram erros?
- [ ] Serviços estão registrados?
- [ ] Eventos estão sendo emitidos?
- [ ] Dados estão sendo salvos?
- [ ] Limite de recursos não foi excedido?

---

**Última atualização:** 24 de Fevereiro de 2026
