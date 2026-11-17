using std::Result;

public namespace mongodb {

public struct Client {
    internal var handle : *mut mongoc_client_t = null;

    @constructor
    func make(h : *mut mongoc_client_t) {
        return Client { handle : h }
    }

    public func get_database(&self, name : std::string_view) : Database {
        if(self.handle == null) return Database.make(null)
        return Database.make(unsafe(ffi::mongoc_client_get_database(self.handle, name.data())))
    }

    public func get_collection(&self, db : std::string_view, collection : std::string_view) : Collection {      
        if(self.handle == null) return Collection.make(null)
        return Collection.make(unsafe(ffi::mongoc_client_get_collection(self.handle, db.data(), collection.data())))    
    }

    public func command_simple(&self, db_name : std::string_view, command : &Document, read_prefs : &ReadPrefs = &EmptyReadPrefs) : Result<Document, Error> {
        if(self.handle == null || command.handle == null) return Result.Err<Document, Error>(Error.Runtime("Invalid handle"))
        var reply : bson_t;
        var error : bson_error_t;
        const res = unsafe(ffi::mongoc_client_command_simple(self.handle, db_name.data(), command.handle, read_prefs.handle, &raw mut reply, &raw mut error));
        if(!res) {
            return Result.Err<Document, Error>(error_from_bson(&error))
        }
        return Result.Ok<Document, Error>(Document.make(unsafe(ffi::bson_copy(&raw mut reply)), true))
    }

    public func get_database_names(&self, opts : &Document = &EmptyOpts) : Result<std::vector<std::string>, Error> {
        if(self.handle == null) return Result.Err<std::vector<std::string>, Error>(Error.Runtime("Invalid client handle"))
        var error : bson_error_t;
        const strv = unsafe(ffi::mongoc_client_get_database_names_with_opts(self.handle, opts.handle, &raw mut error));
        if(strv == null) {
            return Result.Err<std::vector<std::string>, Error>(error_from_bson(&error))
        }

        var vec = std::vector<std::string>();
        // Manual pointer iteration for the null-terminated `char**` libbson
        // returns. `bson_strfreev` frees the whole array, so nothing else owns
        // it; pointer arithmetic advances by one element, not by 8 bytes.
        var curr = strv;
        var entry = unsafe(curr[0]);
        while(entry != null) {
            vec.push_back(unsafe(std::string.make_no_len(entry)));
            curr = unsafe(curr + 1);
            entry = unsafe(curr[0]);
        }
        unsafe(ffi::bson_strfreev(strv));
        return Result.Ok<std::vector<std::string>, Error>(vec);
    }

    public func watch(&self, pipeline : &Document, opts : &Document = &EmptyOpts) : ChangeStream {
        if(self.handle == null || pipeline.handle == null) return ChangeStream.make(null)
        return ChangeStream.make(unsafe(ffi::mongoc_client_watch(self.handle, pipeline.handle, opts.handle)))
    }

    public func is_null(&self) : bool {
        return self.handle == null;
    }

    public func is_valid(&self) : bool {
        return self.handle != null;
    }
    internal func release_handle(&mut self) : *mut mongoc_client_t {
        const h = self.handle;
        self.handle = null;
        return h;
    }

    @delete
    func delete(&mut self) {
        if(self.handle != null) {
            unsafe(ffi::mongoc_client_destroy(self.handle));
            self.handle = null;
        }
    }
}

}
