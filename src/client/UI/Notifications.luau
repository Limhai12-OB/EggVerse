--!strict
--[[
	Notifications — renders ToastQueue toasts in a container (stacking rules live in ToastQueue).
	Success/info toasts have a gold outline, errors a red one. Each toast stays ~3 s.
]]

local Theme = require(script.Parent.Theme)
local ToastQueue = require(script.Parent.ToastQueue)

local Notifications = {}

export type Notifications = { push: (text: string, kind: ToastQueue.Kind) -> () }

local DURATION = 3.2

function Notifications.new(container: Frame): Notifications
	local queue = ToastQueue.new(2, 4)

	local pump: () -> ()
	function pump()
		for _, toast in ToastQueue.take(queue) do
			local label = Instance.new("TextLabel")
			label.Name = "Toast"
			label.LayoutOrder = toast.id
			label.Size = UDim2.fromScale(1, 0)
			label.AutomaticSize = Enum.AutomaticSize.Y
			label.BackgroundColor3 = Theme.colors.panel
			label.BackgroundTransparency = 0.05
			label.TextColor3 = Theme.colors.text
			label.FontFace = Theme.font
			label.TextSize = Theme.text.body
			label.TextWrapped = true
			label.Text = toast.text
			label.ZIndex = Theme.z.toast
			Theme.corner(label, Theme.radius.m)
			Theme.padding(label, Theme.spacing.m)
			Theme.stroke(label, 2, if toast.kind == "error" then Theme.colors.danger else Theme.colors.accent)
			label.Parent = container
			task.delay(DURATION, function()
				label:Destroy()
				ToastQueue.finish(queue, toast.id)
				pump()
			end)
		end
	end

	return {
		push = function(text: string, kind: ToastQueue.Kind)
			ToastQueue.push(queue, text, kind)
			pump()
		end,
	}
end

return Notifications
