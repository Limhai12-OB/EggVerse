--!strict
--[[
	ToastQueue — pure notification stacking rules (no Roblox APIs; unit-tested under Lune).

	- At most `maxVisible` toasts on screen; extra ones wait in a queue of at most `maxQueued`
	  (the oldest waiting toast is dropped first, never an on-screen one).
	- Duplicate text already visible or waiting is not queued twice (spamming a blocked action
	  shows one message, not a pile).
	- Errors jump ahead of waiting info toasts so failures are seen promptly.
]]

export type Kind = "info" | "success" | "error"

export type Toast = { id: number, text: string, kind: Kind }

export type ToastQueue = {
	maxVisible: number,
	maxQueued: number,
	visible: { Toast },
	waiting: { Toast },
	nextId: number,
}

local ToastQueue = {}

function ToastQueue.new(maxVisible: number, maxQueued: number): ToastQueue
	return { maxVisible = maxVisible, maxQueued = maxQueued, visible = {}, waiting = {}, nextId = 0 }
end

local function contains(list: { Toast }, text: string): boolean
	for _, toast in list do
		if toast.text == text then
			return true
		end
	end
	return false
end

-- Adds a toast. Returns false if it was a duplicate and ignored.
function ToastQueue.push(queue: ToastQueue, text: string, kind: Kind): boolean
	if contains(queue.visible, text) or contains(queue.waiting, text) then
		return false
	end
	queue.nextId += 1
	local toast: Toast = { id = queue.nextId, text = text, kind = kind }
	if kind == "error" then
		local index = 1
		while index <= #queue.waiting and queue.waiting[index].kind == "error" do
			index += 1
		end
		table.insert(queue.waiting, index, toast)
	else
		table.insert(queue.waiting, toast)
	end
	while #queue.waiting > queue.maxQueued do
		-- Drop the oldest waiting info/success toast; only drop errors when nothing else is left.
		local drop = 1
		for index, waiting in queue.waiting do
			if waiting.kind ~= "error" then
				drop = index
				break
			end
		end
		table.remove(queue.waiting, drop)
	end
	return true
end

-- Moves waiting toasts onto the screen while there is room; returns the ones to show now.
function ToastQueue.take(queue: ToastQueue): { Toast }
	local shown = {}
	while #queue.visible < queue.maxVisible and #queue.waiting > 0 do
		local toast = table.remove(queue.waiting, 1) :: Toast
		table.insert(queue.visible, toast)
		table.insert(shown, toast)
	end
	return shown
end

-- Marks an on-screen toast as finished (its timer expired).
function ToastQueue.finish(queue: ToastQueue, id: number)
	for index, toast in queue.visible do
		if toast.id == id then
			table.remove(queue.visible, index)
			return
		end
	end
end

return ToastQueue
