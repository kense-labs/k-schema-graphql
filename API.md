# API Reference (`schema_graphql`)

Namespace: `schema_graphql`

## Types

- `struct GqlField { owner: u8[..23] = "", name: u8[..23] = "", ftype: u8[..23] = "", required: bool = false }`
- `struct GqlSchema { types: u8[..23][8] = [""; 8], type_count: i64 = 0, fields: GqlField[16] = [GqlField { .. }; 16], field_count: i64 = 0 }`

## Functions

- `graphql_diagnostic(rc: i64) -> const u8[:]` — Maps a numeric error code to its diagnostic message.
- `type_known(s: GqlSchema&, tname: const u8[:]) -> bool` — Returns `true` if `tname` is a built-in scalar or declared type in `s`.
- `parse_schema(sdl: const u8[:], out: GqlSchema&) -> i64` — Parses a GraphQL SDL document into `out` (`0` on success).
- `has_type(s: const GqlSchema&, name: const u8[:]) -> bool` — Returns `true` if `name` is declared in `s`.
- `find_field(s: const GqlSchema&, owner: const u8[:], name: const u8[:]) -> i64` — Returns the index of `owner.name`, or `-1`.
- `fields_of_type(s: const GqlSchema&, owner: const u8[:]) -> i64` — Returns the number of fields belonging to `owner`.
- `is_required_field(s: const GqlSchema&, owner: const u8[:], name: const u8[:]) -> bool` — Returns `true` if `owner.name` is non-null (`!`).
