import Foundation
import SQLiteData
import SwiftUI

struct SQLiteDataExercise: View {
    @Dependency(\.defaultDatabase) var database
    @FetchAll(SQLiteObservationCounter.order(by: \.id)) var counters: [SQLiteObservationCounter]
    @State var errorMessage: String?

    var body: some View {
        List {
            if counters.isEmpty {
                Text("Tap Add to insert a counter.")
            }

            ForEach(counters) { counter in
                let id = counter.id
                HStack {
                    Text("Counter \(id): \(counter.count)")
                    Spacer()
                    Button("Increment") {
                        write { db in
                            try SQLiteObservationCounter.find(id).update {
                                $0.count = $0.count + 1
                            }
                            .execute(db)
                        }
                    }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("sqlite-counter-increment-\(id)")
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .navigationTitle("SQLiteData")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add") {
                    write { db in
                        try SQLiteObservationCounter.insert {
                            SQLiteObservationCounter.Draft(count: 0)
                        }
                        .execute(db)
                    }
                }
                .accessibilityIdentifier("sqlite-counter-add")
            }
        }
    }

    func write(_ update: @escaping @Sendable (Database) throws -> Void) {
        Task {
            do {
                try await database.write(update)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
