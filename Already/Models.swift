import Foundation
import Combine


struct Desire: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var feeling: String
    var scene: String
    var createdAt = Date()
    static let example = Desire(title: "₹1 crore in my bank account", feeling: "Secure & free", scene: "I am sitting in my favourite chair, holding my phone. I open my banking app and see ₹1,00,00,000 in my account. I feel the weight of the phone in my hand and let out a soft, relieved breath. It is the end of the year, and this is simply my life now. I smile and whisper, ‘It’s done. I am secure. I am free.’")
    static func draft(title: String, feeling: String) -> Desire {
        Desire(title: title, feeling: feeling, scene: "I am at home, relaxed and comfortable. Someone I love smiles at me and says, ‘I’m so happy for you. \(title) — it’s real now.’ I hear the warmth in their voice and feel my feet resting on the floor. I smile back, letting the feeling of being \(feeling.lowercased()) settle into my body. This is my ordinary life now. It’s already done.")
    }
}

struct SessionPlan {
    let relaxation: TimeInterval = 120
    let introduction: TimeInterval = 90
    let imagination: TimeInterval = 450
    let fade: TimeInterval = 60
    var total: TimeInterval { relaxation + introduction + imagination + fade }
    func phase(at elapsed: TimeInterval) -> Int {
        if elapsed < relaxation { return 0 }
        if elapsed < relaxation + introduction { return 1 }
        if elapsed < total - fade { return 2 }
        if elapsed < total { return 3 }
        return 4
    }
    func rainLevel(at elapsed: TimeInterval) -> Float {
        Float(max(0, min(1, (total - elapsed) / fade)))
    }
}

@MainActor final class DesireStore: ObservableObject {
    @Published var desires: [Desire] = []
    @Published var completed = 0
    @Published var storageError: String?
    private let url: URL
    private struct Library: Codable { var desires: [Desire]; var completed: Int }
    init(directory: URL? = nil) {
        let folder = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        url = folder.appendingPathComponent("already-library.json")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: url.path) {
                let library = try JSONDecoder().decode(Library.self, from: Data(contentsOf: url))
                desires = library.desires; completed = library.completed
            } else { desires = [.example]; save() }
        } catch { storageError = "Your saved library could not be opened. Your existing file has been preserved." }
    }
    func upsert(_ desire: Desire) {
        if let index = desires.firstIndex(where: { $0.id == desire.id }) { desires[index] = desire }
        else { desires.insert(desire, at: 0) }
        save()
    }
    func finish() { completed += 1; save() }
    private func save() {
        do { try JSONEncoder().encode(Library(desires: desires, completed: completed)).write(to: url, options: .atomic) }
        catch { storageError = "Your changes could not be saved. Please try again." }
    }
}
