--[=[
	@class Panel
	
	Componente de painel reutilizável para ITDV
]=]

--[=[
	Cria um painel
	
	@param parent Instance
	@param config { Size: UDim2?, Position: UDim2?, BackgroundColor3: Color3?, BorderSizePixel: number?, CornerRadius: UDim?, Padding: UDim? }
	@return Frame
]=]
local function CreatePanel(parent: Instance, config: any): Frame
	if not parent then
		error("Parent não pode ser nil")
	end
	
	config = config or {}
	
	local panel = Instance.new("Frame")
	panel.Name = config.Name or "Panel"
	panel.Parent = parent
	panel.Size = config.Size or UDim2.new(1, 0, 1, 0)
	panel.Position = config.Position or UDim2.new(0, 0, 0, 0)
	panel.BackgroundColor3 = config.BackgroundColor3 or Color3.fromRGB(40, 40, 60)
	panel.BorderSizePixel = config.BorderSizePixel or 0
	
	-- Adicionar corner radius se fornecido
	if config.CornerRadius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = config.CornerRadius
		corner.Parent = panel
	end
	
	-- Adicionar padding se fornecido
	if config.Padding then
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = config.Padding
		padding.PaddingRight = config.Padding
		padding.PaddingTop = config.Padding
		padding.PaddingBottom = config.Padding
		padding.Parent = panel
	end
	
	-- Adicionar list layout se fornecido
	if config.ListLayout then
		local listLayout = Instance.new("UIListLayout")
		listLayout.Padding = config.ListLayout.Padding or UDim.new(0, 8)
		listLayout.FillDirection = config.ListLayout.FillDirection or Enum.FillDirection.Vertical
		listLayout.HorizontalAlignment = config.ListLayout.HorizontalAlignment or Enum.HorizontalAlignment.Left
		listLayout.VerticalAlignment = config.ListLayout.VerticalAlignment or Enum.VerticalAlignment.Top
		listLayout.SortOrder = config.ListLayout.SortOrder or Enum.SortOrder.LayoutOrder
		listLayout.Parent = panel
	end
	
	return panel
end

return CreatePanel
