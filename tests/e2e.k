import std;
import schema_graphql from "..";

fn main() {
    var s = schema_graphql::GqlSchema { .. };
    let sdl = "type User {\n  id: ID!\n  name: String\n}\ntype Query {\n  me: User\n}";
    assert(schema_graphql::parse_schema(sdl, s) == 0 && s.type_count == 2 && s.field_count == 3);
    assert(s.fields[0].required && !s.fields[1].required);

    // Unresolved type reference rejected
    let bad = "type Query {\n  me: Ghost!\n}";
    let rc_u = schema_graphql::parse_schema(bad, s);
    assert(rc_u == 2 && schema_graphql::graphql_diagnostic(rc_u) == "unresolved_type_ref");
    assert(s.type_count == 2);
    print("E2E OK");
}
