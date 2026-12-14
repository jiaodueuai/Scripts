const InventoryServiceClient = {}

const Players = game:GetService('Players')
const RepStorage = game:GetService('ReplicatedStorage')
const UserInputService = game:GetService('UserInputService')

const player = Players.LocalPlayer

const playerGui = player:FindFirstChildOfClass('PlayerGui')
const ScreenGui = playerGui:FindFirstChild('ScreenGui')

const Hotbar = ScreenGui:WaitForChild('Hotbar')
const InventoryFrame = ScreenGui:WaitForChild('InventoryFrame')
const Main = InventoryFrame:WaitForChild('Main')

const ItemTemplate = script:WaitForChild('ItemTemplate')
const HotbarTemplate = script:WaitForChild('HotbarTemplate')

const InventoryService = RepStorage:WaitForChild('InventoryService')

const ItemAdded = InventoryService.ItemAdded
const ItemRemoved = InventoryService.ItemRemoved
const RemoveItem = InventoryService.RemoveItem
const GetItem = InventoryService.GetItem

local hotbarButtons = {}
local itemFrames = {}

local hotbarLayoutOrder = 0
local itemLayoutOrder = 0

const function invokeServer(item, hasTool)
	if hasTool then
		RemoveItem:FireServer(item)
	end
	
	const result = GetItem:InvokeServer(item)
	
	if not result then return end
	print('item gotten')
end

const function getHotbarButton(item)
	local result
	
	for _, button in hotbarButtons do
		if button.Name == item then
			result = button
			
			break
		end
	end
	
	return result
end

-- to make a main frame/hotbar button
const function makeFrame(item, template, parent, layoutOrder)
	const newTemplate = template:Clone()
	
	if newTemplate:IsA('TextButton') then
		newTemplate.Text = item
	else
		newTemplate.Text.Text = item
	end
	
	newTemplate.Name = item
	newTemplate.LayoutOrder = layoutOrder

	newTemplate.Parent = parent
	newTemplate.Visible = true
	
	return newTemplate
end

const function deleteFrame(frame)
	frame:Destroy()
end

-- when the hotbar button is pressed
const function activateHotbarButton(button: TextButton)	
	button.MouseButton1Click:Connect(function()		
		print('invoked, '..button.Name)
		invokeServer(button.Name)
	end)
end

-- to make a hotbar button when the main frame button is clicked
const function makeHotbarButton(button: TextButton, item)
	local equipped = false
	
	button.MouseButton1Click:Connect(function()
		equipped = not equipped
		
		if equipped  then
			const newButton: TextButton = makeFrame(item, HotbarTemplate, Hotbar, hotbarLayoutOrder)
						
			hotbarLayoutOrder += 1

			button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			button.Text = 'Equipped'

			activateHotbarButton(newButton)

			table.insert(hotbarButtons, newButton)
		else
			const hotbarButton = getHotbarButton(item)
			
			button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
			button.Text = 'Equip'
			
			hotbarButton:Destroy()
			
			table.remove(hotbarButtons, table.find(hotbarButtons, hotbarButton))
			
			hotbarLayoutOrder -= 1
						
			-- strictly for removing an from the players backpack to be cloned again
			RemoveItem:FireServer(item)
		end
	end)
end

function InventoryServiceClient:Init()
	-- creating main frames when the item is added to player inventory
	ItemAdded.OnClientEvent:Connect(function(item)
		const newFrame = makeFrame(item, ItemTemplate, Main, itemLayoutOrder)
		
		if not newFrame then warn('no frame') return end
						
		makeHotbarButton(newFrame:FindFirstChild('Button'), item)
				
		table.insert(itemFrames, newFrame)
		
		itemLayoutOrder += 1
	end)
	
	-- removing hotbar buttons and main frames when the item is removed from player inventory
	ItemRemoved.OnClientEvent:Connect(function(item)
		-- for removing entire inventory
		if not item then
			for index, frame in hotbarButtons do
				deleteFrame(frame)
				
				table.remove(hotbarButtons, index)
			end
			
			for index, frame in itemFrames do
				deleteFrame(frame)
				
				table.remove(itemFrames, index)
			end
			
			hotbarButtons = {}
			itemFrames = {}
			
			hotbarLayoutOrder = 0
			itemLayoutOrder = 0
						
			return
		end
		
		-- for individual elements
		for index, frame in itemFrames do
			if frame.Name == item then
				deleteFrame(frame)
				
				table.remove(itemFrames, index)
				
				itemLayoutOrder += 1
				
				break
			end
		end
		
		for index, frame in hotbarButtons do
			if frame.Name == item then
				deleteFrame(frame)
				
				table.remove(hotbarButtons, index)
				
				hotbarLayoutOrder -= 1
								
				break
			end
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	
	const keycode = input.KeyCode.Value - Enum.KeyCode.Zero.Value
	
	if not keycode or keycode > 10 then warn('no keycode') return end

	const button = hotbarButtons[keycode]
	
	 if button then
		invokeServer(button.Name)
	end
end)

return InventoryServiceClient