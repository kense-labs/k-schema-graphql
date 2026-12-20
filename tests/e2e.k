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

    // Comments/blank lines, syntax errors, capacity limits, unclosed type & diagnostic
    assert(schema_graphql::parse_schema("# c\n\ntype A {\n  x: Int\n}", s) == 0 && s.type_count == 1);
    assert(schema_graphql::parse_schema("bad line", s) == 1);
    assert(schema_graphql::parse_schema("type  {", s) == 3);
    assert(schema_graphql::parse_schema("type A {\n  : Int\n}", s) == 3);
    assert(schema_graphql::parse_schema("type A {\n  x: Int", s) == 1);
    assert(schema_graphql::graphql_diagnostic(3) == "capacity_exceeded");
    print("E2E OK");
}
