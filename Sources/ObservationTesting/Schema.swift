import Foundation
import SQLiteData

@Table("observationCounters")
struct SQLiteObservationCounter: Identifiable, Sendable {
    let id: Int64
    var count: Int
}

extension DependencyValues {
    mutating func bootstrapDatabase() throws {
        @Dependency(\.context) var context
        let path: String?
        if context == .live {
            let applicationSupport = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            path = applicationSupport.appendingPathComponent("observation-testing.sqlite").path
        } else {
            path = nil
        }

        let database = try SQLiteData.defaultDatabase(path: path)
        var migrator = DatabaseMigrator()
        migrator.registerMigration("Create counters") { db in
            try db.create(table: "observationCounters") { table in
                table.autoIncrementedPrimaryKey("id")
                table.column("count", .integer).notNull()
            }
        }
        try migrator.migrate(database)
        defaultDatabase = database
    }
}
