import MCP

public protocol SchemaElement {
    var name: String { get }
    var mcpValue: Value { get }
    var isRequired: Bool { get }
    func required() -> Self
}

public struct StringProperty: SchemaElement {
    public let name: String
    public let description: String?
    public let isRequired: Bool
    
    public var mcpValue: Value {
        var dict: [String: Value] = ["type": .string("string")]
        if let description {
            dict["description"] = .string(description)
        }
        return .object(dict)
    }
    public func required() -> Self {
        Self(name: name, description: description, isRequired: true)
    }
}

public struct IntegerProperty: SchemaElement {
    public let name: String
    public let description: String?
    public let isRequired: Bool
    
    public var mcpValue: Value {
        var dict: [String: Value] = ["type": .string("integer")]
        if let description {
            dict["description"] = .string(description)
        }
        return .object(dict)
    }
    public func required() -> Self {
        Self(name: name, description: description, isRequired: true)
    }
}


public struct BooleanProperty: SchemaElement {
    public let name: String
    public let description: String?
    public let isRequired: Bool
    
    public var mcpValue: Value {
        var dict: [String: Value] = ["type": .string("boolean")]
        if let description {
            dict["description"] = .string(description)
        }
        return .object(dict)
    }
    public func required() -> Self {
        Self(name: name, description: description, isRequired: true)
    }
}

public struct ArrayProperty: SchemaElement {
    public let name: String
    public let description: String?
    public let isRequired: Bool
    public let items: SchemaElement
    
    public var mcpValue: Value {
        var dict: [String: Value] = [
            "type": .string("array"),
            "items": items.mcpValue
        ]
        if let description {
            dict["description"] = .string(description)
        }
        return .object(dict)
    }
    
    public func required() -> Self {
        Self(name: name, description: description, isRequired: true, items: items)
    }
}

public struct ObjectProperty: SchemaElement {
    public let name: String
    public let description: String?
    public let properties: [String: Value]
    public let requiredFields: [String]
    public let isRequired: Bool
    
    init(
        name: String,
        description: String?,
        properties: [String : Value],
        requiredFields: [String] = [],
        isRequired: Bool = false
    ) {
        self.name = name
        self.description = description
        self.properties = properties
        self.requiredFields = requiredFields
        self.isRequired = isRequired
    }
    
    public var mcpValue: Value {
        var dict: [String: Value] = [
            "type": .string("object"),
            "properties": .object(properties)
        ]
        if let description {
            dict["description"] = .string(description)
        }
        if !requiredFields.isEmpty {
            dict["required"] = .array(requiredFields.map { .string($0) })
        }
        return .object(dict)
    }
    
    public func required() -> Self {
        Self(
            name: name,
            description: description,
            properties: properties,
            requiredFields: requiredFields,
            isRequired: true
        )
    }
}

@resultBuilder
public struct SchemaBuilder {
    public static func buildBlock(_ components: SchemaElement...) -> [String: SchemaElement] {
        var dict = [String: SchemaElement]()
        for component in components {
            dict[component.name] = component
        }
        return dict
    }
}

public struct Schema {
    public static func object(
        required: [String] = [],
        @SchemaBuilder _ properties: () -> [String: SchemaElement]
    ) -> Value {
        let props = properties()
        let mcpValues = props.mapValues { $0.mcpValue }
        
        let fields = props.map(\.value).filter { $0.isRequired }.map(\.name)
        let requiredFields = Array(Set(required).union(fields))
        
        var dict: [String: Value] = [
            "type": .string("object"),
            "properties": .object(mcpValues)
        ]
        if !requiredFields.isEmpty {
            dict["required"] = .array(requiredFields.map { .string($0) })
        }
        return .object(dict)
    }

    public static func array(description: String? = nil, items: SchemaElement) -> Value {
        var dict: [String: Value] = [
            "type": .string("array"),
            "items": items.mcpValue
        ]
        if let description {
            dict["description"] = .string(description)
        }
        return .object(dict)
    }
}


public func string(_ name: String, _ description: String? = nil, required: Bool = false) -> StringProperty {
    StringProperty(name: name, description: description, isRequired: required)
}

public func integer(_ name: String, _ description: String? = nil, required: Bool = false) -> IntegerProperty {
    IntegerProperty(name: name, description: description, isRequired: required)
}

public func boolean(_ name: String, _ description: String? = nil, required: Bool = false) -> BooleanProperty {
    BooleanProperty(name: name, description: description, isRequired: required)
}

public func array<Element: SchemaElement>(
    _ name: String,
    _ description: String? = nil,
    required: Bool = false,
    items: () -> Element
) -> ArrayProperty {
    ArrayProperty(name: name, description: description, isRequired: required, items: items())
}

public func array(
    _ name: String,
    _ description: String? = nil,
    required: Bool = false,
    items: SchemaElement
) -> ArrayProperty {
    ArrayProperty(name: name, description: description, isRequired: required, items: items)
}

public func object(
    _ name: String,
    _ description: String? = nil,
    required isRequired: Bool = false,
    requiredFields fields: [String] = [],
    @SchemaBuilder _ properties: () -> [String: SchemaElement]
) -> ObjectProperty {
    let props = properties()
        
    let mcpValues = props.mapValues { $0.mcpValue }
    let required = props.map(\.value).filter { $0.isRequired }.map(\.name)
    let requiredFields = Array(Set(fields).union(required))
    
    return ObjectProperty(
        name: name,
        description: description,
        properties: mcpValues,
        requiredFields: requiredFields,
        isRequired: isRequired
    )
}


infix operator <-: TernaryPrecedence
postfix operator *

public func <-(lhs: StringProperty, rhs: String) -> StringProperty {
    StringProperty(name: lhs.name, description: rhs, isRequired: lhs.isRequired)
}

public func <-(lhs: IntegerProperty, rhs: String) -> IntegerProperty {
    IntegerProperty(name: lhs.name, description: rhs, isRequired: lhs.isRequired)
}

public func <-(lhs: BooleanProperty, rhs: String) -> BooleanProperty {
    BooleanProperty(name: lhs.name, description: rhs, isRequired: lhs.isRequired)
}

public func <-(lhs: ArrayProperty, rhs: String) -> ArrayProperty {
    ArrayProperty(name: lhs.name, description: rhs, isRequired: lhs.isRequired, items: lhs.items)
}

public postfix func * <T: SchemaElement>(element: T) -> T {
    element.required()
}
