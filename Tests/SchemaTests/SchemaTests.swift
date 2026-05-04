import Testing
@testable import Schema
import MCP

let mcp = Value.object(
    [
        "type": .string("object"),
        "properties": .object([
            "title": .object([
                "type": .string("string"),
                "description": .string("Some title description")
            ]),
            "message": .object([
                "type": .string("string"),
                "description": .string("Some message description")
            ]),
        ]),
        "required": .array([.string("message")])
    ]
)

@Suite struct DSL {

    @Test func requiredFieldsInConstructor() async throws {
        let dsl = Schema.object(required: ["message"]) {
            string("title") <- "Some title description"
            string("message") <- "Some message description"
        }
        
        #expect(mcp == dsl)
    }
    
    @Test func requiredFieldsInField() async throws {
        let dsl = Schema.object() {
            string("title") <- "Some title description"
            string("message")* <- "Some message description"
        }
        
        #expect(mcp == dsl)
    }
    
    @Test func arrayAsRootObject() async throws {
        let dsl = Schema.array(description: "List of user tags", items: string("tag"))
        
        let mcp = Value.object([
            "type": .string("array"),
            "description": .string("List of user tags"),
            "items": .object([
                "type": .string("string")
            ])
        ])
        
        #expect(dsl == mcp)
    }
    
    @Test func operators() async throws {
        _ = Schema.object {
            string("title")* <- "Title of notification"
            string("message")* <- "Short message to display"
            boolean("isSilent") <- "Whether to play sound"
            
            array("tags") {
                string("name")
            }* <- "Notification tags"
            
            object("metadata", "Advanced settings") {
                integer("priority")* <- "Priority level"
                string("category") <- "Optional category"
            }
        }
    }
}
