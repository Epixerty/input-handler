--!strict
local UserInputService = game:GetService("UserInputService")

local Input = {}
Input.__index = Input

type Trigger = GuiButton | Enum.KeyCode | Enum.UserInputType

type TriggerCallback = (input: InputObject?) -> ()

type Input = {
	new: () -> Input,

	_enabled: boolean,

	_connections: { RBXScriptConnection },
	_triggers: { Trigger },

	_onPressedCallbacks: { TriggerCallback },
	_onChangedCallbacks: { TriggerCallback },
	_onReleasedCallbacks: { TriggerCallback },

	Enable: (self: Input) -> Input,
	Disable: (self: Input) -> Input,
	OnPressed: (self: Input, callback: TriggerCallback) -> Input,
	OnChanged: (self: Input, callback: TriggerCallback) -> Input,
	OnReleased: (self: Input, callback: TriggerCallback) -> Input,
	AddTrigger: (self: Input, trigger: Trigger) -> Input,
	Destroy: (self: Input) -> (),
}

function Input.new(): Input
	local self = (setmetatable({}, Input) :: any) :: Input

	self._enabled = true

	self._triggers = {}
	self._connections = {}
	self._onPressedCallbacks = {}
	self._onChangedCallbacks = {}
	self._onReleasedCallbacks = {}

	local inputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		if not self._enabled then
			return
		end

		for _, trigger in self._triggers do
			if typeof(trigger) ~= "EnumItem" then
				continue
			end

			if trigger.EnumType == Enum.KeyCode then
				if input.KeyCode ~= trigger then
					continue
				end
			elseif trigger.EnumType == Enum.UserInputType then
				if input.UserInputType ~= trigger then
					continue
				end
			end

			for _, callback in self._onPressedCallbacks do
				task.spawn(callback, input)
			end
		end
	end)

	local inputChanged = UserInputService.InputChanged:Connect(function(input, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		if not self._enabled then
			return
		end

		for _, trigger in self._triggers do
			if typeof(trigger) ~= "EnumItem" then
				continue
			end

			if trigger.EnumType == Enum.KeyCode then
				if input.KeyCode ~= trigger then
					continue
				end
			elseif trigger.EnumType == Enum.UserInputType then
				if input.UserInputType ~= trigger then
					continue
				end
			end

			for _, callback in self._onChangedCallbacks do
				task.spawn(callback, input)
			end
		end
	end)

	local inputEnded = UserInputService.InputEnded:Connect(function(input, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		if not self._enabled then
			return
		end

		for _, trigger in self._triggers do
			if typeof(trigger) ~= "EnumItem" then
				continue
			end

			if trigger.EnumType == Enum.KeyCode then
				if input.KeyCode ~= trigger then
					continue
				end
			elseif trigger.EnumType == Enum.UserInputType then
				if input.UserInputType ~= trigger then
					continue
				end
			end

			for _, callback in self._onReleasedCallbacks do
				task.spawn(callback, input)
			end
		end
	end)

	table.insert(self._connections, inputBegan)
	table.insert(self._connections, inputChanged)
	table.insert(self._connections, inputEnded)

	return self
end

function Input.Enable(self: Input): Input
	self._enabled = true

	return self
end

function Input.Disable(self: Input, triggerRelease: boolean?): Input
	self._enabled = false

	if not triggerRelease then
		return self
	end

	for _, callback in self._onReleasedCallbacks do
		task.spawn(callback)
	end

	return self
end

function Input.OnPressed(self: Input, callback: TriggerCallback): Input
	table.insert(self._onPressedCallbacks, callback)

	return self
end

function Input.OnChanged(self: Input, callback: TriggerCallback): Input
	table.insert(self._onChangedCallbacks, callback)

	return self
end

function Input.OnReleased(self: Input, callback: TriggerCallback): Input
	table.insert(self._onReleasedCallbacks, callback)

	return self
end

function Input.AddTrigger(self: Input, trigger: Trigger): Input
	if typeof(trigger) == "EnumItem" then
		local enumType = trigger.EnumType

		if enumType ~= Enum.KeyCode and enumType ~= Enum.UserInputType then
			return self
		end
	elseif typeof(trigger) == "Instance" and trigger:IsA("GuiButton") then
		local MB1Down = trigger.MouseButton1Down:Connect(function()
			if not self._enabled then
				return
			end

			for _, callback in self._onPressedCallbacks do
				task.spawn(callback)
			end
		end)

		local MB1Up = trigger.MouseButton1Up:Connect(function()
			if not self._enabled then
				return
			end

			for _, callback in self._onReleasedCallbacks do
				task.spawn(callback)
			end
		end)

		table.insert(self._connections, MB1Up)
		table.insert(self._connections, MB1Down)
	end

	table.insert(self._triggers, trigger)

	return self
end

function Input.Destroy(self: Input): ()
	for _, connection in self._connections do
		connection:Disconnect()
	end
end

return Input
