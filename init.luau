-- ObjectReference: a simple observable roblox object reference module.
const objectReference = {};
--[=[
	@interface .objectReference
	@arguments <T>
	.observe: (self, callback) -> ();
	.setValue: (self, newValue: T);
	._value: T;
	observeEventConnections: {callback};
]=]
export type objectReference<T> = {
	observe: (self: objectReference<T>, callback: any) -> ();
	setValue: (self: objectReference<T>, newValue: T) -> ();
	_value: T;
	observeEventConnections: { (oldValue: T, newValue: T) -> () };
};
const function isCallable (thing: any): boolean
	if type(thing) == 'table' or (type(thing) == 'userdata') then
		const ok, err: any = xpcall(function ()
			return getmetatable(thing);	
		end, function (errorText: any)
			return '[parsing exception] [isCallable] error:\n'..tostring(errorText);	
		end);
		if ok == false then
			warn(err);
			return false;
		end;
		if type(err) == 'table' and type(err.__call) == 'function' then
			return true;
		end;
	end;
	if type(thing) == 'function' then
		return true;
	end;
	return false;
end;
--[=[
	Adds a observation callback to the current object reference.
	When value is set using objectReference#setValue, then it triggers all the observation callbacks in
	observeEventConnections.
	@object objectMethod
	@defineType T -> generic;
	@param callback callback
	@error nonCallable - The <@param callback> is not callable.
]=]
function objectReference.observe <T> (self: objectReference<T>, callback: any)
	assert(isCallable(callback), 'supplied argument "callback" is not a callable object.');
	table.insert(self.observeEventConnections, callback);
end;
--[=[
	Sets the value of the current object reference.
	@object objectMethod
	@defineType T -> generic;
	@param newValue T
	:::warning
	doesnt catch callback errors.
	:::
]=]
function objectReference.setValue <T> (self: objectReference<T>, newValue: T)
	const oldValue = self._value;
	self._value = newValue;
	for _, callback in self.observeEventConnections do
		callback(oldValue, newValue);
	end;
end;
--[=[
	Creates a new object reference with the given starter value.
	@object createObjectMethod
	@defineType T -> generic;
	@param starterValue T
	@return objectReference<T>
]=]
function objectReference.new <T> (starterValue: T): objectReference<T>
	const self = setmetatable({}, { __index = objectReference });
	self.observeEventConnections = {};
	self._value = starterValue;
	return self :: objectReference<T>;
end;
return objectReference;
