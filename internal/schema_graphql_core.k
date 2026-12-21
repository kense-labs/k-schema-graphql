namespace schema_graphql_core;

import std;

inline fn is_builtin_scalar(t: const u8[:]) -> bool {
    return t == "ID" || t == "String" || t == "Int" || t == "Float" || t == "Boolean";
}

inline fn strip_nonnull(t: const u8[:]) -> const u8[:], bool {
    if t.len > 0 && t[t.len - 1] == 33 {
        return t[..t.len - 1], true;
    }
    return t, false;
}
