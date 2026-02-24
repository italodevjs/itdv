# ITDV - Item Catalog for Roblox

Uma plataforma profissional e moderna de customização de avatares do Roblox, construída em Lua/Luau com arquitetura robusta, interface polida e zero bugs.

## 🎯 Características Principais

- **Autenticação Integrada**: Sistema seguro de gerenciamento de perfis e avatares salvos
- **Catálogo Completo**: Suporte para todas as categorias de itens do Roblox
- **Visualizador 3D**: Preview em tempo real com rotação e zoom
- **Editor Avançado**: Drag-and-drop para equipar/desequipar itens
- **Busca Inteligente**: Filtros por categoria, preço, tipo e ordenação
- **Temas Personalizáveis**: Dark/Light com paleta de cores configurável
- **Dashboard Admin**: Gerenciamento de itens em destaque e moderação
- **Sistema de Monetização**: Rastreamento de vendas UGC e comissões

## 📦 Estrutura do Projeto

```
itdv/
├── src/
│   ├── Shared/              # Código compartilhado (Client + Server)
│   │   ├── Constants/       # Constantes e enums
│   │   ├── Types/           # Definições de tipos
│   │   ├── Utils/           # Funções utilitárias
│   │   └── Validators/      # Validadores de dados
│   ├── Client/              # Código do lado do cliente
│   │   ├── API/             # Interface pública do cliente
│   │   ├── UI/              # Componentes de interface
│   │   │   ├── Components/  # Componentes reutilizáveis
│   │   │   ├── Screens/     # Telas principais
│   │   │   ├── Themes/      # Temas visuais
│   │   │   └── States/      # Estados Fusion
│   │   ├── Avatar/          # Gerenciamento de avatar
│   │   ├── Services/        # Serviços do cliente
│   │   └── Managers/        # Gerenciadores de funcionalidades
│   └── Server/              # Código do lado do servidor
│       ├── API/             # Interface pública do servidor
│       ├── Services/        # Serviços do servidor
│       ├── Database/        # Persistência de dados
│       └── Managers/        # Gerenciadores de funcionalidades
├── docs/                    # Documentação
├── examples/                # Exemplos de uso
└── wally.toml              # Dependências Wally
```

## 🚀 Início Rápido

### Instalação via Wally

```toml
[dependencies]
itdv = "italodevjs/itdv@0.1.0"
```

### Uso Básico

**Server:**
```lua
local ITDV = require(game.ServerScriptService.Packages.itdv)

ITDV:Configure({
    Theme = "dark",
    DataStoreEnabled = true,
    AvatarSavingAllowed = true,
    Limits = {
        Accessories = 10,
    },
})

ITDV:Start()
```

**Client:**
```lua
local ITDV = require(game.Players.LocalPlayer.PlayerScripts.Packages.itdv)

ITDV:Configure({
    Theme = "dark",
})

ITDV:Start()

-- Alternar interface
ITDV:ToggleOpen()
```

## 🏗️ Arquitetura

### Padrões Utilizados

- **Fusion**: Reatividade e gerenciamento de estado
- **OnyxUI**: Sistema de componentes de UI
- **Signal**: Padrão de eventos
- **Bootloader**: Inicialização modular

### Fluxo de Dados

```
User Input → UI Component → State (Fusion) → Service → Server → DataStore
```

## 🎨 Temas

ITDV suporta temas personalizáveis com controle total sobre cores, tipografia e espaçamento.

### Temas Pré-configurados

- **Dark**: Tema escuro otimizado para sessões longas
- **Light**: Tema claro para ambientes bem iluminados

### Customização

```lua
local CustomTheme = {
    Colors = {
        Primary = Color3.fromRGB(100, 150, 255),
        Secondary = Color3.fromRGB(200, 100, 255),
        -- ... mais cores
    },
    Font = {
        Body = "rbxasset://fonts/families/Montserrat.json",
        Heading = "rbxasset://fonts/families/Montserrat.json",
    },
    -- ... mais configurações
}

ITDV:Configure({ Theme = CustomTheme })
```

## 📊 Sistema de Dados

### Persistência

- **DataStore**: Salva avatares e preferências do usuário
- **Cache Local**: Melhora performance com cache em memória
- **Sincronização**: Sincronização automática entre cliente e servidor

### Estrutura de Avatar

```lua
{
    Accessories = { ... },
    Clothing = { ... },
    BodyParts = { ... },
    Scales = {
        Head = 1.0,
        Torso = 1.0,
        LeftArm = 1.0,
        RightArm = 1.0,
        LeftLeg = 1.0,
        RightLeg = 1.0,
    },
    Colors = { ... },
}
```

## 🔒 Segurança

- Validação de todos os dados no servidor
- Proteção contra exploits de escala
- Limite de acessórios configurável
- Verificação de propriedade de itens

## 📝 Documentação Completa

Veja a pasta `docs/` para documentação detalhada sobre:

- [API Reference](docs/api.md)
- [Customização](docs/customization.md)
- [Exemplos](docs/examples.md)
- [Troubleshooting](docs/troubleshooting.md)

## 🤝 Contribuindo

Contribuições são bem-vindas! Por favor, leia [CONTRIBUTING.md](CONTRIBUTING.md) para detalhes.

## 📄 Licença

MIT License - veja [LICENSE](LICENSE) para detalhes.

## 🙏 Créditos

Construído sobre os fundamentos do Avalog, completamente refatorado e melhorado para oferecer a melhor experiência em customização de avatares Roblox.

---

**ITDV** - Transformando a forma como os jogadores customizam seus avatares no Roblox.
