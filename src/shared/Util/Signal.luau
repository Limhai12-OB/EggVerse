--!strict
--[[
	Minimal synchronous signal for in-process events between modules.
	Not for networking. Listeners run in connection order; a failing listener does not stop others.
]]

export type Connection = {
	connected: boolean,
	disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	fire: (self: Signal<T...>, T...) -> (),
	destroy: (self: Signal<T...>) -> (),
	listenerCount: (self: Signal<T...>) -> number,
}

local Signal = {}

function Signal.new<T...>(onError: ((err: string) -> ())?): Signal<T...>
	local listeners: { { callback: (T...) -> (), connection: Connection } } = {}

	local self = {} :: any

	local function makeConnection(callback: (T...) -> ()): Connection
		local connection = { connected = true } :: any
		function connection.disconnect(conn: Connection)
			if not conn.connected then
				return
			end
			conn.connected = false
			for index, entry in listeners do
				if entry.connection == conn then
					table.remove(listeners, index)
					break
				end
			end
		end
		table.insert(listeners, { callback = callback, connection = connection })
		return connection :: Connection
	end

	function self.connect(_: Signal<T...>, callback: (T...) -> ()): Connection
		return makeConnection(callback)
	end

	function self.once(_: Signal<T...>, callback: (T...) -> ()): Connection
		local connection: Connection
		connection = makeConnection(function(...: T...)
			connection:disconnect()
			callback(...)
		end)
		return connection
	end

	function self.fire(_: Signal<T...>, ...: T...)
		local snapshot = table.clone(listeners)
		for _, entry in snapshot do
			if entry.connection.connected then
				local ok, err = pcall(entry.callback :: any, ...)
				if not ok and onError then
					onError(tostring(err))
				end
			end
		end
	end

	function self.destroy(_: Signal<T...>)
		for _, entry in listeners do
			entry.connection.connected = false
		end
		table.clear(listeners)
	end

	function self.listenerCount(_: Signal<T...>): number
		return #listeners
	end

	return self :: Signal<T...>
end

return Signal
