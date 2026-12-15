--!strict
--[[
	Looks up a localized string by key and fills {placeholders}.
	Fallback order: requested locale -> source locale -> the key itself (so missing text is visible
	in development instead of crashing).
]]

export type Tables = { [string]: { [string]: string } }
export type Localizer = {
	locale: string,
	format: (self: Localizer, key: string, params: { [string]: any }?) -> string,
	has: (self: Localizer, key: string) -> boolean,
}

local Localizer = {}

function Localizer.new(tables: Tables, sourceLocale: string, locale: string?): Localizer
	local activeLocale = locale or sourceLocale
	local self = {} :: any
	self.locale = activeLocale

	local function lookup(key: string): string?
		local active = tables[activeLocale]
		if active and active[key] ~= nil then
			return active[key]
		end
		local source = tables[sourceLocale]
		return if source then source[key] else nil
	end

	function self.has(_: Localizer, key: string): boolean
		return lookup(key) ~= nil
	end

	function self.format(_: Localizer, key: string, params: { [string]: any }?): string
		local template = lookup(key)
		if template == nil then
			return key
		end
		if params == nil then
			return template
		end
		return (
			string.gsub(template, "{([%w_]+)}", function(name: string): string
				local value = params[name]
				if value == nil then
					return "{" .. name .. "}" -- leave the placeholder untouched
				end
				return tostring(value)
			end)
		)
	end

	return self :: Localizer
end

return Localizer
