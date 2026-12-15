--!strict
--[[
	Client-side access to the server's remotes (created at runtime in ReplicatedStorage.EggVerseRemotes).

	- `request(name, payload)` adds a fresh `requestId` (GUID) for mutating contracts, invokes the
	  RemoteFunction inside pcall, and shape-checks the answer. The client never trusts a malformed
	  response; any failure becomes { ok = false, code = "InternalError" }.
	- `onEvent(name, callback)` listens to a server push.
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local Remote = {}

local folder: Instance? = nil

local function getFolder(): Instance?
	if folder == nil then
		folder =
			ReplicatedStorage:WaitForChild(GameConfig.remotesFolderName, GameConfig.handshake.remotesTimeoutSeconds)
	end
	return folder
end

function Remote.request(name: string, payload: { [string]: any }?): Contracts.Response
	local contract = Contracts.get(name)
	local remotes = getFolder()
	local remote = if remotes then remotes:FindFirstChild(name) else nil
	if contract == nil or remote == nil or not remote:IsA("RemoteFunction") then
		return Contracts.failure("NotImplemented")
	end
	local body: { [string]: any }? = payload
	if contract.mutating then
		local withId: { [string]: any } = if payload then table.clone(payload) else {}
		withId.requestId = HttpService:GenerateGUID(false)
		body = withId
	end
	local ok, response = pcall(function()
		return (remote :: RemoteFunction):InvokeServer(body)
	end)
	if ok and Contracts.isResponse(response) then
		return response
	end
	return Contracts.failure("InternalError")
end

function Remote.onEvent(name: string, callback: (any) -> ()): RBXScriptConnection?
	local remotes = getFolder()
	local remote = if remotes then remotes:WaitForChild(name, 10) else nil
	if remote == nil or not remote:IsA("RemoteEvent") then
		return nil
	end
	return (remote :: RemoteEvent).OnClientEvent:Connect(callback)
end

return Remote
