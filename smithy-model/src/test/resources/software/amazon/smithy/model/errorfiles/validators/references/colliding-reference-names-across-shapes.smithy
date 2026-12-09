$version: "2.0"

namespace smithy.example

@references([{resource: Key, name: "key"}])
string KeyId

@references([{resource: Alias, name: "key"}])
string AliasId

resource Key {
    identifiers: {keyId: String}
}

resource Alias {
    identifiers: {aliasId: String}
}

// `KeyId` and `AliasId` each project a handle named `key` into this structure, so the
// two would overwrite each other.
structure GetThingInput {
    keyId: KeyId
    aliasId: AliasId
}
