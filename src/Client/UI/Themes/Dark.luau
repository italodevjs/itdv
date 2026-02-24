--[=[
	@class DarkTheme
	
	Tema escuro profissional para ITDV
]=]

local DarkTheme = {
	Name = "Dark",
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

return DarkTheme
