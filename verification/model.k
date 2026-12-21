import std;
import schema_graphql from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ref_i in 4 {
        for def_item in 2 {
            for close_ok in 2 {
                var sdl = str("");
                if def_item == 1 {
                    sdl.append("type Item {\n  id: ID!\n}\n");
                }
                sdl.append("type Query {\n  x: ");
                if ref_i == 0 { sdl.append("String!"); }
                else if ref_i == 1 { sdl.append("Item"); }
                else if ref_i == 2 { sdl.append("Int"); }
                else { sdl.append("Unknown"); }
                sdl.append("\n");
                if close_ok == 1 { sdl.append("}"); }
                let ref_ok = ref_i == 0 || ref_i == 2 || (ref_i == 1 && def_item == 1);
                let expected = close_ok == 1 && ref_ok;
                var s = schema_graphql::GqlSchema { .. };
                let rc = schema_graphql::parse_schema(sdl[..], s);
                let actual = rc == 0;
                let post = if expected {
                    s.type_count == 1 + def_item && s.field_count == 1 + def_item
                } else {
                    s.type_count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var qs = schema_graphql::GqlSchema { .. };
    let qok = schema_graphql::parse_schema("type User {\n  id: ID!\n  name: String\n}\ntype Query {\n  me: User\n}", qs) == 0;
    law(idx, true, qok && schema_graphql::has_type(qs, "User"), schema_graphql::fields_of_type(qs, "User") == 2 && schema_graphql::is_required_field(qs, "User", "id") && !schema_graphql::is_required_field(qs, "User", "name"));
}
