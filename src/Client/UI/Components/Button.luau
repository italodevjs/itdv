--[=[
	@class Button
	
	Componente de botão reutilizável para ITDV
]=]

local Logger = require(script.Parent.Parent.Parent.Shared.Logger)
local EventBus = require(script.Parent.Parent.Parent.Shared.EventBus)

--[=[
	Cria um botão
	
	@param parent Instance
	@param config { Text: string, OnClick: function, Size: UDim2?, Position: UDim2?, BackgroundColor3: Color3?, TextColor3: Color3?, Font: string?, TextSize: number?, CornerRadius: UDim? }
	@return TextButton
]=]
local function CreateButton(parent: Instance, config: any): TextButton
	if not parent then
		error("Parent não pode ser nil")
	end
	
	config = config or {}
	
	local button = Instance.new("TextButton")
	button.Name = config.Name or "Button"
	button.Parent = parent
	button.Text = config.Text or "Button"
	button.Size = config.Size or UDim2.new(0, 100, 0, 40)
	button.Position = config.Position or UDim2.new(0, 0, 0, 0)
	button.BackgroundColor3 = config.BackgroundColor3 or Color3.fromRGB(100, 150, 255)
	button.TextColor3 = config.TextColor3 or Color3.fromRGB(255, 255, 255)
	button.Font = config.Font or Enum.Font.GothamBold
	button.TextSize = config.TextSize or 14
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	
	-- Adicionar corner radius se fornecido
	if config.CornerRadius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = config.CornerRadius
		corner.Parent = button
	end
	
	-- Adicionar padding se fornecido
	if config.Padding then
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = config.Padding
		padding.PaddingRight = config.Padding
		padding.PaddingTop = config.Padding
		padding.PaddingBottom = config.Padding
		padding.Parent = button
	end
	
	-- Conectar click
	if config.OnClick and type(config.OnClick) == "function" then
		button.MouseButton1Click:Connect(function()
			pcall(config.OnClick)
		end)
	end
	
	return button
end

return CreateButton
