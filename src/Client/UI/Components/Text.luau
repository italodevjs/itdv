--[=[
	@class Text
	
	Componente de texto reutilizável para ITDV
]=]

--[=[
	Cria um rótulo de texto
	
	@param parent Instance
	@param config { Text: string, Size: UDim2?, Position: UDim2?, TextColor3: Color3?, BackgroundColor3: Color3?, Font: string?, TextSize: number?, TextXAlignment: Enum.TextXAlignment?, TextYAlignment: Enum.TextYAlignment? }
	@return TextLabel
]=]
local function CreateText(parent: Instance, config: any): TextLabel
	if not parent then
		error("Parent não pode ser nil")
	end
	
	config = config or {}
	
	local text = Instance.new("TextLabel")
	text.Name = config.Name or "Text"
	text.Parent = parent
	text.Text = config.Text or "Text"
	text.Size = config.Size or UDim2.new(1, 0, 0, 30)
	text.Position = config.Position or UDim2.new(0, 0, 0, 0)
	text.TextColor3 = config.TextColor3 or Color3.fromRGB(255, 255, 255)
	text.BackgroundColor3 = config.BackgroundColor3 or Color3.fromRGB(40, 40, 60)
	text.BackgroundTransparency = config.BackgroundTransparency or 1
	text.Font = config.Font or Enum.Font.Gotham
	text.TextSize = config.TextSize or 14
	text.TextXAlignment = config.TextXAlignment or Enum.TextXAlignment.Left
	text.TextYAlignment = config.TextYAlignment or Enum.TextYAlignment.Center
	text.BorderSizePixel = 0
	text.TextWrapped = config.TextWrapped or false
	
	return text
end

return CreateText
