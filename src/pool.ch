public namespace mongodb {

public struct ClientPool {
    internal var handle : *mut mongoc_client_pool_t = null;

    @constructor
    func make(h : *mut mongoc_client_pool_t) {
        return ClientPool { handle : h }
    }

    @constructor
    func new(uri : &Uri) {
        return ClientPool.make(unsafe(ffi::mongoc_client_pool_new(uri.handle)))
    }

    public func pop(&self) : Client {
        return Client.make(unsafe(ffi::mongoc_client_pool_pop(self.handle)))
    }

    public func push(&self, client : &mut Client) {
        unsafe(ffi::mongoc_client_pool_push(self.handle, client.release_handle()))
    }

    public func try_pop(&self) : std::Option<Client> {
        const h = unsafe(ffi::mongoc_client_pool_try_pop(self.handle));
        if(h == null) return std::Option.None<Client>();
        return std::Option.Some<Client>(Client.make(h))
    }

    public func set_appname(&self, name : std::string_view) : bool {
        return unsafe(ffi::mongoc_client_pool_set_appname(self.handle, name.data()))
    }

    @delete
    func delete(&mut self) {
        if(self.handle != null) {
            unsafe(ffi::mongoc_client_pool_destroy(self.handle));
            self.handle = null;
        }
    }
}

// The pool is libmongoc's own thread-safe pool: `mongoc_client_pool_pop` and
// `mongoc_client_pool_push` are documented as callable from several threads,
// and that is the entire point of using a pool instead of a single client.
//
// The struct is a bare handle, so the compiler has no way to see that; without
// these two impls every `router.add` closure that captures a pool is rejected
// as "the values it captures are not Send". `Client` deliberately stays
// non-Send: a popped client belongs to the thread that popped it, and the pool
// is how it gets back.
unsafe impl Send for ClientPool { }
unsafe impl Sync for ClientPool { }

}
