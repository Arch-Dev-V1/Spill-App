//
//  ResponsesRequest.swift
//  Spill App
//
//  Created by Ashutosh Bhatt on 20/11/26.
//

// MARK: - Private OpenAI Wire Models

struct ResponsesRequest: Encodable {
    let model: String
    let reasoning: ReasoningConfig
    let instructions: String
    let input: String
    let text: TextConfig
    let maxOutputTokens: Int
    let store: Bool
    
    enum CodingKeys: String, CodingKey {
        case model, reasoning, instructions, input, text, store
        case maxOutputTokens = "max_output_tokens"
    }
    
    struct ReasoningConfig: Encodable {
        let effort: String
    }
    
    struct TextConfig: Encodable {
        let format: JSONSchemaFormat
    }
}
struct JSONSchemaFormat: Encodable {
    let type = "json_schema"
    let name: String
    let strict: Bool
    let schema: SchemaObject
    
    static let brainDumpSchema = JSONSchemaFormat(
        name: "brain_dump_organizer",
        strict: true,
        schema: SchemaObject(
            type: "object",
            properties: [
                "items": .array(
                    items: SchemaObject(
                        type: "object",
                        properties: [
                            "type": .stringEnum(["task", "reminder", "event", "shopping", "idea", "note", "follow_up"]),
                            "title": .primitive(["string"]),
                            "notes": .primitive(["string", "null"]),
                            "date": .primitive(["string", "null"]),
                            "time": .primitive(["string", "null"]),
                            "priority": .stringEnum(["low", "medium", "high"])
                        ],
                        required: ["type", "title", "notes", "date", "time", "priority"],
                        additionalProperties: false
                    )
                )
            ],
            required: ["items"],
            additionalProperties: false
        )
    )
}

indirect enum SchemaProperty: Encodable {
    case primitive([String])
    case stringEnum([String])
    case array(items: SchemaObject)
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .primitive(let types):
            if types.count == 1 {
                try container.encode(types[0], forKey: .type)
            } else {
                try container.encode(types, forKey: .type)
            }
        case .stringEnum(let values):
            try container.encode("string", forKey: .type)
            try container.encode(values, forKey: .enumValues)
        case .array(let items):
            try container.encode("array", forKey: .type)
            try container.encode(items, forKey: .items)
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case type, items
        case enumValues = "enum"
    }
}

struct SchemaObject: Encodable {
    let type: String
    let properties: [String: SchemaProperty]
    let required: [String]
    let additionalProperties: Bool
}


