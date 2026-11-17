using std::Result;

public namespace mongodb {

public struct Driver {

    @constructor
    func new() {
        unsafe(ffi::mongoc_init());
        return Driver{}
    }

    func get_version(&self) : *char {
        return unsafe(ffi::mongoc_get_version())
    }

    @delete
    func delete(&mut self) {
        unsafe(ffi::mongoc_cleanup());
    }

    public func create_client(&self, uri_str : *char) : Result<Client, Error> {
        var error : bson_error_t;
        var uri_handle = unsafe(ffi::mongoc_uri_new_with_error(uri_str, &raw mut error));
        if(uri_handle == null) {
            return Result.Err<Client, Error>(error_from_bson(&error))
        }
        
        var client_handle = unsafe(ffi::mongoc_client_new_from_uri_with_error(uri_handle, &raw mut error));
        unsafe(ffi::mongoc_uri_destroy(uri_handle));
        
        if(client_handle == null) {
            return Result.Err<Client, Error>(error_from_bson(&error))
        }
        return Result.Ok<Client, Error>(Client.make(client_handle))
    }

    public func create_client_from_uri(&self, uri : &Uri) : Result<Client, Error> {
        var error : bson_error_t;
        var client_handle = unsafe(ffi::mongoc_client_new_from_uri_with_error(uri.handle, &raw mut error));
        if(client_handle == null) {
            return Result.Err<Client, Error>(error_from_bson(&error))
        }
        return Result.Ok<Client, Error>(Client.make(client_handle))
    }
}


}