import Foundation
import SQLite3

class Database: ObservableObject {
    private var db: OpaquePointer?

    init() {
        openDatabase()
        createTable()
    }

    // MARK: - Open database
    private func openDatabase() {
        let fileURL = try! FileManager.default
            .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("echolocation.sqlite")
        
        if sqlite3_open(fileURL.path, &db) != SQLITE_OK {
            print("Failed to open database")
        } else {
            print("Database path:", fileURL.path)  // prints exact path for checking
        }
    }

    // MARK: - Create table
    private func createTable() {
        let query = """
        CREATE TABLE IF NOT EXISTS echolocation_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            start_time TEXT,
            end_time TEXT
        );
        """
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {
            if sqlite3_step(stmt) == SQLITE_DONE {
                print("Table created or already exists")
            }
        } else {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            print("Failed to create table: \(errmsg)")
        }
        sqlite3_finalize(stmt)
    }

    // MARK: - Insert event
    func insertEvent(start: Date, end: Date) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let startString = formatter.string(from: start)
        let endString = formatter.string(from: end)

        let query = "INSERT INTO echolocation_events (start_time, end_time) VALUES (?, ?);"
        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {
            sqlite3_bind_text(stmt, 1, startString, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            sqlite3_bind_text(stmt, 2, endString, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))

            if sqlite3_step(stmt) == SQLITE_DONE {
                print("Event saved: \(startString) → \(endString)")
            } else {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("Failed to save event: \(errmsg)")
            }
        } else {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            print("Failed to prepare statement: \(errmsg)")
        }

        sqlite3_finalize(stmt)
    }

    // MARK: - Print all events
    func printAllEvents() {
        let query = "SELECT * FROM echolocation_events;"
        var stmt: OpaquePointer?

        if sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK {
            print("All Events:")
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_int(stmt, 0)
                let start = String(cString: sqlite3_column_text(stmt, 1))
                let end = String(cString: sqlite3_column_text(stmt, 2))
                print("\(id) | \(start) | \(end)")
            }
        } else {
            let errmsg = String(cString: sqlite3_errmsg(db)!)
            print("Failed to read events: \(errmsg)")
        }

        sqlite3_finalize(stmt)
    }
}
