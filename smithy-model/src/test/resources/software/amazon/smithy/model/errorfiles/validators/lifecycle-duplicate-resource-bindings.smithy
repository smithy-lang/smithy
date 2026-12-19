$version: "2"

metadata suppressions = [
    { id: "UnstableTrait", namespace: "com.example" }
]

namespace com.example

resource Table {
    identifiers: { tableName: TableName }
}

resource Index {
    identifiers: { indexName: IndexName }
}

string TableName

string IndexName

// The bindings disagree on noReplace.
@putsResources([
    {
        resource: Table
        identifiers: { tableName: { path: "tableName" } }
        noReplace: true
    }
    {
        resource: Table
        identifiers: { tableName: { path: "tableName" } }
    }
])
@idempotent
operation CreateTable {
    input := {
        @required
        tableName: TableName
    }
}

// Reported once for each repeated resource, no matter how often it's repeated.
@deletesResources([
    {
        resource: Table
        identifiers: { tableName: { path: "first" } }
    }
    {
        resource: Index
        identifiers: { indexName: { path: "index" } }
    }
    {
        resource: Table
        identifiers: { tableName: { path: "second" } }
    }
    {
        resource: Table
        identifiers: { tableName: { path: "third" } }
    }
])
@idempotent
operation DeleteTables {
    input := {
        first: TableName
        second: TableName
        third: TableName
        index: IndexName
    }
}

// Different resources in one trait, and the same resource in different traits, are fine.
@readsResources([
    {
        resource: Table
        identifiers: { tableName: { path: "tableName" } }
    }
    {
        resource: Index
        identifiers: { indexName: { path: "indexName" } }
    }
])
@deletesResources([
    {
        resource: Table
        identifiers: { tableName: { path: "tableName" } }
    }
])
@idempotent
operation ArchiveTable {
    input := {
        @required
        tableName: TableName

        indexName: IndexName
    }
}
