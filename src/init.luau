--[=[
	@class ITDV
	
	Ponto de entrada principal para ITDV
	
	## Uso Básico
	
	**Server:**
	```lua
	local ITDV = require(game.ServerScriptService.Packages.itdv)
	
	ITDV:Configure({
		Theme = "dark",
		DataStoreEnabled = true,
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
	ITDV:ToggleOpen()
	```
]=]

local RunService = game:GetService("RunService")

local ITDV

if RunService:IsServer() then
	ITDV = require(script.Server.API)
else
	ITDV = require(script.Client.API)
end

return ITDV
