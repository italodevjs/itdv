# Guia de Contribuição

Obrigado por considerar contribuir para o ITDV! Este documento fornece diretrizes e instruções para contribuir.

## Código de Conduta

Todos os contribuidores devem seguir nosso código de conduta:

- Ser respeitoso com outros contribuidores
- Aceitar críticas construtivas
- Focar no que é melhor para a comunidade
- Mostrar empatia com outros membros da comunidade

## Como Contribuir

### Reportar Bugs

Antes de criar um relatório de bug, verifique se o problema já foi reportado. Se encontrar um bug, crie um issue com as seguintes informações:

- **Título descritivo**: Use um título que descreva claramente o problema
- **Descrição**: Descreva o comportamento exato que você observou e qual era o comportamento esperado
- **Passos para reproduzir**: Forneça passos específicos para reproduzir o problema
- **Exemplos**: Forneça exemplos específicos para demonstrar os passos
- **Ambiente**: Inclua informações sobre seu ambiente (versão do Roblox, SO, etc.)

### Sugerir Melhorias

Sugestões de melhorias são sempre bem-vindas! Para sugerir uma melhoria:

- Use um título descritivo
- Forneça uma descrição detalhada da melhoria sugerida
- Explique por que essa melhoria seria útil
- Liste exemplos de como essa melhoria funcionaria

### Pull Requests

1. **Fork o repositório** e crie sua branch a partir de `main`
2. **Faça suas mudanças** seguindo os padrões de código
3. **Adicione testes** se aplicável
4. **Atualize a documentação** se necessário
5. **Envie um pull request** com uma descrição clara

## Padrões de Código

### Estilo

- Use Luau (Lua com tipos)
- Nomes de variáveis em camelCase
- Nomes de funções em PascalCase
- Nomes de constantes em UPPER_SNAKE_CASE
- Indentação com tabs

### Documentação

Todo módulo deve ter:

```lua
--[=[
	@class ModuleName
	
	Descrição breve do módulo
]=]
```

Toda função deve ter:

```lua
--[=[
	Descrição da função
	
	@param paramName type
	@return returnType
]=]
function Module:FunctionName(paramName: type): returnType
```

### Exemplo

```lua
--[=[
	@class MyModule
	
	Um módulo exemplo para demonstrar padrões de código
]=]

local Logger = require(script.Parent.Logger)

local MyModule = {
	_data = {},
}

--[=[
	Inicializa o módulo
	
	@return void
]=]
function MyModule:Initialize(): ()
	Logger:Debug("MyModule inicializado")
end

--[=[
	Adiciona um item
	
	@param name string
	@param value any
	@return boolean, string?
]=]
function MyModule:AddItem(name: string, value: any): (boolean, string?)
	if not name or type(name) ~= "string" then
		return false, "Nome deve ser uma string"
	end
	
	self._data[name] = value
	return true
end

return MyModule
```

## Estrutura de Commits

Use mensagens de commit descritivas:

```
feat: adicionar nova funcionalidade
fix: corrigir bug específico
docs: atualizar documentação
test: adicionar testes
refactor: refatorar código
perf: melhorar performance
style: mudanças de formatação
```

Exemplo:

```
feat: adicionar suporte a temas customizados

- Adicionar ThemeManager.luau
- Suportar registro de temas customizados
- Adicionar exemplos de uso
```

## Processo de Review

1. Um mantenedor revisará seu PR
2. Mudanças podem ser solicitadas
3. Após aprovação, seu PR será mergeado
4. Seu nome será adicionado à lista de contribuidores

## Configuração de Desenvolvimento

### Pré-requisitos

- Roblox Studio
- Git
- Wally (para gerenciar dependências)

### Setup

```bash
# Clone o repositório
git clone https://github.com/italodevjs/itdv.git
cd itdv

# Instale dependências
wally install

# Abra em Roblox Studio
# Copie os arquivos para ReplicatedStorage/Packages/itdv
```

## Testes

Ao adicionar novas funcionalidades:

1. Crie testes unitários
2. Teste manualmente em Roblox Studio
3. Verifique se não quebra funcionalidades existentes

## Documentação

Ao adicionar novas funcionalidades:

1. Atualize o README.md se necessário
2. Adicione exemplos em docs/
3. Atualize o CHANGELOG.md
4. Atualize a API.md com novos métodos

## Licença

Ao contribuir, você concorda que suas contribuições serão licenciadas sob a MIT License.

## Perguntas?

Sinta-se livre para abrir uma issue com a tag `question` se tiver dúvidas!

---

**Obrigado por contribuir! 🎉**
