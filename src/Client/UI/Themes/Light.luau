--[=[
	@class LightTheme
	
	Tema claro profissional para ITDV
]=]

local LightTheme = {
	Name = "Light",
	Colors = {
		Primary = Color3.fromRGB(50, 100, 200),
		Secondary = Color3.fromRGB(150, 50, 200),
		Accent = Color3.fromRGB(200, 100, 50),
		Background = Color3.fromRGB(245, 245, 250),
		Surface = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(30, 30, 40),
		TextSecondary = Color3.fromRGB(100, 100, 120),
		Success = Color3.fromRGB(50, 150, 50),
		Warning = Color3.fromRGB(200, 150, 50),
		Error = Color3.fromRGB(200, 50, 50),
		Info = Color3.fromRGB(50, 150, 200),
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

return LightTheme
