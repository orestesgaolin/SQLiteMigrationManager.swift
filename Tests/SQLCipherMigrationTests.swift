#if SQLCipher
import Foundation
import XCTest
import SQLiteMigrationManager
import SQLite

final class SQLCipherMigrationTests: XCTestCase {
  private var databaseURL: URL!

  override func setUp() {
    super.setUp()
    databaseURL = FileManager.default.temporaryDirectory
      .appendingPathComponent("sqlcipher-\(UUID().uuidString).sqlite3")
  }

  override func tearDown() {
    try? FileManager.default.removeItem(at: databaseURL)
    super.tearDown()
  }

  func test_migrateDatabase_writesAnEncryptedDatabase_whenTheConnectionIsKeyed() throws {
    let db = try Connection(databaseURL.path)
    try db.key("secret")
    XCTAssertNotNil(db.cipherVersion, "links SQLCipher")

    let subject = SQLiteMigrationManager(db: db, migrations: [CreateTable(version: 1), AddRow(version: 2)])
    try subject.createMigrationsTable()
    try subject.migrateDatabase()
    XCTAssertEqual(subject.currentVersion(), 2)

    let reopened = try Connection(databaseURL.path)
    try reopened.key("secret")
    XCTAssertEqual(SQLiteMigrationManager(db: reopened).currentVersion(), 2, "reads the migrations with the key")

    let withoutKey = try Connection(databaseURL.path)
    XCTAssertThrowsError(try withoutKey.scalar("SELECT count(*) FROM sqlite_master"), "cannot read the file without the key")
  }
}
#endif
