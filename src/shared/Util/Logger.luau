--!strict
--[[
	Structured logger.

	Produces records such as:
		[EggVerse][INFO][Server/NetworkService] Remote created contract=Handshake

	- Sinks are injectable (tests capture records instead of printing).
	- Field keys that look sensitive are redacted before reaching any sink.
	- Never log full player profiles; log identifiers and counts only.
]]

export type Level = "debug" | "info" | "warn" | "error"
export type Fields = { [string]: any }

export type Record = {
	level: Level,
	scope: string,
	message: string,
	fields: Fields?,
	timestamp: number,
}

export type Sink = (record: Record) -> ()

export type Options = {
	minLevel: Level?,
	sink: Sink?,
	clock: (() -> number)?,
}

export type Logger = {
	scope: string,
	debug: (self: Logger, message: string, fields: Fields?) -> (),
	info: (self: Logger, message: string, fields: Fields?) -> (),
	warn: (self: Logger, message: string, fields: Fields?) -> (),
	error: (self: Logger, message: string, fields: Fields?) -> (),
	child: (self: Logger, scope: string) -> Logger,
}

local LEVEL_RANK: { [Level]: number } = {
	debug = 10,
	info = 20,
	warn = 30,
	error = 40,
}

local SENSITIVE_KEY_PATTERNS = { "token", "secret", "password", "apikey", "api_key", "cookie" }

local Logger = {}

function Logger.isSensitiveKey(key: string): boolean
	local lowered = string.lower(key)
	for _, pattern in SENSITIVE_KEY_PATTERNS do
		if string.find(lowered, pattern, 1, true) then
			return true
		end
	end
	return false
end

local function redact(fields: Fields?): Fields?
	if fields == nil then
		return nil
	end
	local copy: Fields = {}
	for key, value in fields do
		if type(key) == "string" and Logger.isSensitiveKey(key) then
			copy[key] = "[REDACTED]"
		else
			copy[key] = value
		end
	end
	return copy
end

local function formatValue(value: any): string
	local kind = typeof(value)
	if kind == "string" then
		if string.find(value, '[%s="]') then
			return string.format("%q", value)
		end
		return value
	elseif kind == "number" or kind == "boolean" or kind == "nil" then
		return tostring(value)
	elseif kind == "table" then
		return "<table>"
	end
	return "<" .. kind .. ">"
end

function Logger.format(record: Record): string
	local parts = {
		string.format("[EggVerse][%s][%s] %s", string.upper(record.level), record.scope, record.message),
	}
	local fields = record.fields
	if fields then
		local keys = {}
		for key in fields do
			table.insert(keys, tostring(key))
		end
		table.sort(keys)
		for _, key in keys do
			table.insert(parts, key .. "=" .. formatValue(fields[key]))
		end
	end
	return table.concat(parts, " ")
end

function Logger.defaultSink(record: Record)
	local line = Logger.format(record)
	if record.level == "warn" or record.level == "error" then
		warn(line)
	else
		print(line)
	end
end

function Logger.new(scope: string, options: Options?): Logger
	local opts: Options = options or {}
	local minLevel: Level = opts.minLevel or "info"
	local minRank = LEVEL_RANK[minLevel]
	local sink: Sink = opts.sink or Logger.defaultSink
	local clock: () -> number = opts.clock or os.clock

	local function emit(level: Level, message: string, fields: Fields?)
		if LEVEL_RANK[level] < minRank then
			return
		end
		sink({
			level = level,
			scope = scope,
			message = message,
			fields = redact(fields),
			timestamp = clock(),
		})
	end

	local self = {} :: any
	self.scope = scope
	function self.debug(_: Logger, message: string, fields: Fields?)
		emit("debug", message, fields)
	end
	function self.info(_: Logger, message: string, fields: Fields?)
		emit("info", message, fields)
	end
	function self.warn(_: Logger, message: string, fields: Fields?)
		emit("warn", message, fields)
	end
	function self.error(_: Logger, message: string, fields: Fields?)
		emit("error", message, fields)
	end
	function self.child(_: Logger, childScope: string): Logger
		return Logger.new(scope .. "/" .. childScope, opts)
	end
	return self :: Logger
end

return Logger
