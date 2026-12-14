const InventoryServiceServer = {}

const Players = game:GetService('Players')
const RepStorage = game:GetService('ReplicatedStorage')
const ServerStorage = game:GetService('ServerStorage')

const Parts = ServerStorage.Parts

const InventoryService = RepStorage.InventoryService

const ItemAdded = InventoryService.ItemAdded
const ItemRemoved = InventoryService.ItemRemoved
const RemoveItem = InventoryService.RemoveItem
const GetItem = InventoryService.GetItem

const Inventory: {any} = {}

const self = InventoryServiceServer

-- initiating inventory for players
Players.PlayerAdded:Connect(function(player)
	const userId = player.UserId
	
	Inventory[userId] = {}
end)

for _, player in Players:GetPlayers() do
	const userId = player.UserId
	
	Inventory[userId] = {}
end
 
-- adding an item to player inventory
function self:AddItem(userId: any, item)
	const player = Players:GetPlayerByUserId(userId)

	if not player then return end

	table.insert(Inventory[userId], item)
	
	print(item, 'added to inventory of ', player.DisplayName)
	
	ItemAdded:FireClient(player, item)	
end

-- removing an item from player inventory
function self:RemoveItem(userId: number, item)
	const player = Players:GetPlayerByUserId(userId)

	if not player or not Inventory[userId] then return end
	
	for index, i in ipairs(Inventory[userId]) do
		if i == item then
			table.remove(Inventory[userId], index)
			
			break
		end
	end
	
	ItemRemoved:FireClient(player, item)
end

-- removing entire player inventory
function self:RemoveInventory(userId: any)
	const player = Players:GetPlayerByUserId(userId)

	if not player then return end

	if Inventory[userId] then Inventory[userId] = {} end
	
	ItemRemoved:FireClient(player)
end

-- getting player inventory
function self:GetInventory(userId: any)
	const player = Players:GetPlayerByUserId(userId)
	
	if not player then return end
	
	if Inventory[userId] then return Inventory[userId] end
end

-- getting an item from player inventory
function self:GetItem(userId: any, item: string)
	const player = Players:GetPlayerByUserId(userId)
	
	local result = false
	
	if not player or not Inventory[userId] then return end
	
	for _, i in Inventory[userId] do
		if i == item then
			item = i
			result = true
		end
	end
	
	if not result then return end
	
	return item
end

-- for when the client fires to get an item
GetItem.OnServerInvoke = function(player: Player, item)
	if not item then warn('item is false/nil for '..player.DisplayName) return end
	
	const Backpack = player:FindFirstChildOfClass('Backpack')

	const userId = player.UserId
	
	-- to see if player has item server data
	const itemVerify = self:GetItem(userId, item)
	
	if not itemVerify then
		warn('item does not exist for '..player.DisplayName)
		-- anticheat
		return
	end
	
	local tool = Backpack:FindFirstChild(item)
	
	if not tool then
		const template = Parts:FindFirstChild(item)
		
		if not template then return false end
		
		tool = template:Clone()
		
		tool.Parent = Backpack
	end
	
	const char = player.Character
	const humanoid = char and char:FindFirstChildOfClass('Humanoid')
	
	if not humanoid or humanoid.Health <= 0 then return false end
	
	if char:FindFirstChild(tool.Name) then
		humanoid:UnequipTools()
		
		return true
	end
	
	humanoid:UnequipTools()
	humanoid:EquipTool(tool)

	return Parts:FindFirstChild(tool.Name)
end

-- getting rid of an item from player backpack
RemoveItem.OnServerEvent:Connect(function(player: Player, item)
	const char = player.Character
	
	const userId = player.UserId
	
	if not item or not self:GetItem(userId, item) then
		warn('item does not exist for '..player.DisplayName)
		-- anticheat
		player:Kick()
		return
	end
	
	const backpack = player:FindFirstChildOfClass('Backpack')
	
	if not backpack then return end
	
	const tool = backpack:FindFirstChild(item)
	
	if not tool then return end
	
	tool:Destroy()
	
	const charTool = char and char:FindFirstChildOfClass('Tool')
	
	if charTool then
		charTool:Destroy()
	end
end)
	
return self
