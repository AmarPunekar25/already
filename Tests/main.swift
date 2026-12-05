import Foundation

let plan = SessionPlan()
assert(plan.total == 720)
for (time, expected) in [(0.0, 0), (119.99, 0), (120, 1), (209.99, 1), (210, 2), (659.99, 2), (660, 3), (719.99, 3), (720, 4)] {
    assert(plan.phase(at: time) == expected, "Incorrect phase at \(time)")
}
assert(plan.rainLevel(at: 660) == 1)
assert(plan.rainLevel(at: 690) == 0.5)
assert(plan.rainLevel(at: 720) == 0)
assert(plan.rainLevel(at: 800) == 0)
let draft = Desire.draft(title: "My dream home", feeling: "Secure & free")
assert(draft.scene.contains("My dream home"))
let data = try JSONEncoder().encode([Desire.example, draft])
let restored = try JSONDecoder().decode([Desire].self, from: data)
assert(restored == [Desire.example, draft])
print("Passed: phase boundaries, 12-minute duration, fade levels, scene draft, and persistence round-trip.")

MainActor.assumeIsolated {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("AlreadyTests-" + UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let store = DesireStore(directory: folder)
    assert(store.desires == [.example])
    store.upsert(draft)
    var edited = draft
    edited.scene = "I feel the key to my new home in my palm."
    store.upsert(edited)
    store.finish()
    let reloaded = DesireStore(directory: folder)
    assert(reloaded.desires.count == 2)
    assert(reloaded.desires.first == edited)
    assert(reloaded.completed == 1)
    assert(reloaded.storageError == nil)
    print("Passed: create, edit, completion count, and reload from disk.")
}
