--[[
	Foundation smoke test: every shared and server ModuleScript loads without error and returns a value.
	Client modules are excluded because they construct engine objects (Color3, Enum) at load time;
	they are covered by `rojo build`, Selene, luau-lsp analysis and the manual Studio smoke test.
]]
return function(t, shim)
	local expect = t.expect

	for _, root in { "ReplicatedStorage/Shared", "ServerScriptService/Server" } do
		t.describe("loads " .. root, function()
			local modules = shim.listModules(root)
			t.it("finds modules", function()
				expect(#modules > 0).toBe(true)
			end)
			for _, modulePath in modules do
				t.it(modulePath, function()
					local value = shim.module(modulePath)
					expect(value ~= nil).toBe(true)
				end)
			end
		end)
	end
end
