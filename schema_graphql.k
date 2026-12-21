namespace schema_graphql;

import std;
import .internal.schema_graphql_core;

struct GqlField {
    owner:    u8[..23] = "",
    name:     u8[..23] = "",
    ftype:    u8[..23] = "",
    required: bool     = false,
}

struct GqlSchema {
    types:       u8[..23][8]  = [""; 8],
    type_count:  i64          = 0,
    fields:      GqlField[16] = [GqlField { .. }; 16],
    field_count: i64          = 0,
}

inline fn graphql_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "syntax_error"; }
    if rc == 2 { return "unresolved_type_ref"; }
    return "capacity_exceeded";
}

inline fn type_known(s: GqlSchema&, tname: const u8[:]) -> bool {
    if schema_graphql_core::is_builtin_scalar(tname) {
        return true;
    }
    for i in s.type_count {
        if s.types[i][..] == tname {
            return true;
        }
    }
    return false;
}

fn parse_schema(sdl: const u8[:], out: GqlSchema&) -> i64 {
    var next = GqlSchema { .. };
    var in_type = false;
    var cur_owner: u8[..23] = "";

    for raw in split(sdl, '\n') {
        let line = trim(raw);
        if line.len == 0 || line[0] == 35 {
            continue;
        }
        if !in_type {
            if !starts_with(line, "type ") || !ends_with(line, "{") {
                return 1;
            }
            let tname = trim(line[5..line.len - 1]);
            if tname.len == 0 || tname.len > 23 || next.type_count >= 8 {
                return 3;
            }
            next.types[next.type_count] = tname;
            next.type_count += 1;
            cur_owner = tname;
            in_type = true;
        } else if line == "}" {
            in_type = false;
            cur_owner = "";
        } else {
            let fn_raw, ft_raw, ok = split_once(line, ':');
            if !ok { return 1; }
            let fname = trim(fn_raw);
            let ftype_full = trim(ft_raw);
            let base_t, req = schema_graphql_core::strip_nonnull(ftype_full);
            if fname.len == 0 || fname.len > 23 || base_t.len == 0 || base_t.len > 23 || next.field_count >= 16 {
                return 3;
            }
            next.fields[(next.field_count) & 15] = GqlField { owner: cur_owner[..], name: fname, ftype: base_t, required: req };
            next.field_count += 1;
        }
    }
    if in_type || next.type_count == 0 {
        return 1;
    }
    // Second pass: resolve every referenced field type
    for i in next.field_count {
        let resolved = type_known(next, next.fields[(i) & 15].ftype[..]);
        if !resolved {
            return 2;
        }
    }
    out = next;
    return 0;
}

inline fn has_type(s: const GqlSchema&, name: const u8[:]) -> bool {
    for i in s.type_count {
        if s.types[i][..] == name { return true; }
    }
    return false;
}

inline fn find_field(s: const GqlSchema&, owner: const u8[:], name: const u8[:]) -> i64 {
    for i in s.field_count {
        if s.fields[i].owner[..] == owner && s.fields[i].name[..] == name { return i; }
    }
    return -1;
}

inline fn fields_of_type(s: const GqlSchema&, owner: const u8[:]) -> i64 {
    var n: i64 = 0;
    for i in s.field_count {
        if s.fields[i].owner[..] == owner { n += 1; }
    }
    return n;
}

inline fn is_required_field(s: const GqlSchema&, owner: const u8[:], name: const u8[:]) -> bool {
    let idx = find_field(s, owner, name);
    if idx < 0 { return false; }
    return s.fields[idx].required;
}
