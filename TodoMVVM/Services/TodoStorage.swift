// TodoStorage.swift
// Saves tasks to a JSON file on the device and loads them again, so they are still
// there after the app closes. Added for extra credit (save tasks locally).
// The ViewModel decides when to save; this file only knows how.

import Foundation

struct TodoStorage {
    /// The file the tasks are saved in.
    let fileURL: URL

    /// The app's normal save file, in the app's Documents folder.
    /// The UI tests launch the app with "-resetData" so every test starts with an empty list.
    static func standard() -> TodoStorage {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let storage = TodoStorage(fileURL: folder.appendingPathComponent("tasks.json"))
        if ProcessInfo.processInfo.arguments.contains("-resetData") {
            storage.deleteFile()
        }
        return storage
    }

    /// Returns the saved tasks, or an empty list if nothing was saved or the file can't be read.
    func load() -> [TodoItem] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([TodoItem].self, from: data)) ?? []
    }

    /// Writes all the tasks to the save file, replacing what was there.
    func save(_ items: [TodoItem]) throws {
        let data = try JSONEncoder().encode(items)
        try data.write(to: fileURL, options: .atomic)
    }

    /// Removes the save file, if there is one.
    func deleteFile() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
