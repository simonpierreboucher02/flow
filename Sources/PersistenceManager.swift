import Foundation

final class PersistenceManager {
    static let shared = PersistenceManager()

    private let fileManager = FileManager.default
    private let fileName = "flowboard_data.json"

    private var dataURL: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("FlowBoard", isDirectory: true)

        if !fileManager.fileExists(atPath: appDir.path) {
            try? fileManager.createDirectory(at: appDir, withIntermediateDirectories: true)
        }

        return appDir.appendingPathComponent(fileName)
    }

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    func save(_ data: AppData) {
        do {
            let jsonData = try encoder.encode(data)
            try jsonData.write(to: dataURL, options: .atomic)
        } catch {
            print("FlowBoard: Failed to save data — \(error.localizedDescription)")
        }
    }

    func load() -> AppData {
        guard fileManager.fileExists(atPath: dataURL.path) else {
            return AppData()
        }

        do {
            let data = try Data(contentsOf: dataURL)
            return try decoder.decode(AppData.self, from: data)
        } catch {
            print("FlowBoard: Failed to load data — \(error.localizedDescription)")
            return AppData()
        }
    }
}
