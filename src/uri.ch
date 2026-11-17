public namespace mongodb {

public struct Uri {
    internal var handle : *mut mongoc_uri_t = null;

    @constructor
    func make(h : *mut mongoc_uri_t) {
        return Uri { handle : h }
    }

    @make
    func from_ptr(ptr : *char) {
        return Uri { handle : unsafe(ffi::mongoc_uri_new(ptr)) }
    }

    @constructor
    func new(uri_string : std::string_view) {
        return Uri { handle : unsafe(ffi::mongoc_uri_new(uri_string.data())) }
    }

    func isValid(&self) : bool {
        return handle != null;
    }

    func isInvalid(&self) : bool {
        return handle == null;
    }

    @delete
    func delete(&mut self) {
        if(self.handle != null) {
            unsafe(ffi::mongoc_uri_destroy(self.handle));
            self.handle = null;
        }
    }
}

}
