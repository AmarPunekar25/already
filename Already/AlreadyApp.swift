import SwiftUI

@main struct AlreadyApp: App {
    @StateObject private var store = DesireStore()
    var body: some Scene {
        WindowGroup {
            HomeView().environmentObject(store).preferredColorScheme(.dark).tint(Palette.lavender)
        }
    }
}

enum Palette {
    static let background = Color(red: 0.055, green: 0.055, blue: 0.13)
    static let panel = Color(red: 0.10, green: 0.10, blue: 0.21)
    static let lavender = Color(red: 0.76, green: 0.70, blue: 1)
    static let muted = Color(red: 0.65, green: 0.65, blue: 0.77)
}
struct NightBackground: View {
    var body: some View {
        ZStack {
            Palette.background
            RadialGradient(colors: [Color.indigo.opacity(0.32), .clear], center: .topTrailing, startRadius: 0, endRadius: 500)
        }.ignoresSafeArea()
    }
}
struct PrimaryButton: View {
    var title: String
    var icon = "arrow.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack { Spacer(); Text(title).fontWeight(.semibold); Image(systemName: icon); Spacer() }
                .padding(19).background(Palette.lavender, in: RoundedRectangle(cornerRadius: 20)).foregroundStyle(Palette.background)
        }.buttonStyle(.plain)
    }
}
extension View {
    func panel() -> some View {
        self.padding(22).background(Palette.panel.opacity(0.85), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.07)))
    }
}
struct HomeView: View {
    @EnvironmentObject var store: DesireStore
    @State private var creating = false
    var body: some View {
        NavigationStack {
            ZStack {
                NightBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        HStack {
                            HStack(spacing: 8) { Image(systemName: "moon.stars"); Text("already").font(.system(size: 26, weight: .medium, design: .serif)) }.foregroundStyle(Palette.lavender)
                            Spacer()
                            Text("YOUR NIGHTLY RITUAL").font(.system(size: 9, weight: .semibold)).tracking(1.6).foregroundStyle(Palette.muted)
                        }.padding(.top, 16)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rest in the feeling\nof already having.").font(.system(size: 37, weight: .regular, design: .serif))
                            Text("A quiet space between waking and sleep.\nStep into the life you’re imagining.").font(.subheadline).foregroundStyle(Palette.muted).lineSpacing(5)
                        }
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 28).fill(LinearGradient(colors: [.indigo.opacity(0.55), Palette.panel], startPoint: .topTrailing, endPoint: .bottomLeading))
                            HStack { Spacer(); Image(systemName: "moon.fill").font(.system(size: 92)).foregroundStyle(Palette.lavender.opacity(0.8)).rotationEffect(.degrees(-20)).shadow(color: .purple.opacity(0.45), radius: 35).padding(28) }.frame(maxHeight: .infinity, alignment: .top)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("SLOW DOWN. SINK IN.").font(.system(size: 10, weight: .semibold)).tracking(2).foregroundStyle(Palette.lavender)
                                Text("Your night begins within.").font(.system(size: 25, design: .serif))
                                Label("12 minutes · gentle rain · guided entry", systemImage: "waveform").font(.caption).foregroundStyle(Palette.muted)
                            }.padding(24)
                        }.frame(height: 240)
                        HStack { Text("Your desires").font(.title3.weight(.medium)); Spacer(); Button { creating = true } label: { Label("New", systemImage: "plus").font(.subheadline) } }
                        ForEach(store.desires) { desire in
                            NavigationLink { PrepareView(desireID: desire.id) } label: {
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack { Image(systemName: "sparkle").foregroundStyle(Palette.lavender); Text(desire.feeling.uppercased()).font(.system(size: 10, weight: .semibold)).tracking(1.4).foregroundStyle(Palette.muted); Spacer(); Image(systemName: "arrow.up.right").foregroundStyle(Palette.lavender) }
                                    Text(desire.title).font(.system(size: 24, design: .serif)).foregroundStyle(.white).multilineTextAlignment(.leading)
                                    Text("Enter your scene").font(.subheadline).foregroundStyle(Palette.lavender)
                                }.frame(maxWidth: .infinity, alignment: .leading).panel()
                            }.buttonStyle(.plain)
                        }
                        if store.desires.isEmpty { Text("Begin with one wish, and a moment that makes it feel real.").foregroundStyle(Palette.muted) }
                        PrimaryButton(title: "Create a desire", icon: "plus") { creating = true }
                        HStack { Image(systemName: "moon.zzz"); Text("\(store.completed) completed \(store.completed == 1 ? "session" : "sessions")"); Spacer(); Text("Only on this device") }.font(.caption).foregroundStyle(Palette.muted)
                        Text("Inspired by Neville Goddard’s state akin to sleep. A practice of imagination, with no promised outcomes.").font(.caption).foregroundStyle(Palette.muted).lineSpacing(4)
                    }.padding(24)
                }
            }.toolbar(.hidden, for: .navigationBar)
                .sheet(isPresented: $creating) { CreateDesireView() }
                .alert("Library notice", isPresented: Binding(get: { store.storageError != nil }, set: { if !$0 { store.storageError = nil } })) { Button("OK") { store.storageError = nil } } message: { Text(store.storageError ?? "") }
        }
    }
}
struct CreateDesireView: View {
    @EnvironmentObject var store: DesireStore
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var feeling = "Secure & free"
    @State private var draft: Desire?
    private let feelings = ["Secure & free", "Loved & chosen", "Healthy & vibrant", "Joyful & fulfilled"]
    var body: some View {
        NavigationStack {
            ZStack {
                NightBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("What would you love\nto be true?").font(.system(size: 34, design: .serif))
                        Text("Choose one desire. We’ll turn it into a small moment you can experience from within.").foregroundStyle(Palette.muted).lineSpacing(5)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("MY DESIRE").font(.caption).tracking(2).foregroundStyle(Palette.lavender)
                            TextField("e.g. ₹1 crore saved by year-end", text: $title, axis: .vertical).lineLimit(3...5).accessibilityIdentifier("desireTitle")
                        }.panel()
                        Text("How does it feel?").font(.title3)
                        ForEach(feelings, id: \.self) { item in
                            Button { feeling = item } label: {
                                HStack { Text(item); Spacer(); Image(systemName: feeling == item ? "checkmark.circle.fill" : "circle") }.padding(17).background(feeling == item ? Palette.lavender.opacity(0.15) : Palette.panel, in: RoundedRectangle(cornerRadius: 16)).foregroundStyle(feeling == item ? Palette.lavender : Palette.muted)
                            }
                        }
                        Text("LOCAL SCENE DRAFT · NO AI CONNECTION").font(.system(size: 10)).tracking(1.3).foregroundStyle(Palette.muted)
                        PrimaryButton(title: "Create my scene", icon: "sparkles") { draft = Desire.draft(title: String(title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(160)), feeling: feeling) }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }.padding(24)
                }
            }.navigationTitle("Create desire").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
                .navigationDestination(item: $draft) { value in EditSceneView(desire: value) { store.upsert($0); dismiss() } }
        }
    }
}
extension Desire: Hashable { func hash(into hasher: inout Hasher) { hasher.combine(id) } }
struct EditSceneView: View {
    @Environment(\.dismiss) var dismiss
    @State var desire: Desire
    var onSave: (Desire) -> Void
    var body: some View {
        ZStack {
            NightBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("One moment.\nAlready fulfilled.").font(.system(size: 34, design: .serif))
                    Text("See through your own eyes. Add a touch, a sound, and the feeling that it’s done. Keep your scene short enough to repeat.").foregroundStyle(Palette.muted).lineSpacing(5)
                    Text(desire.title).font(.title3).foregroundStyle(Palette.lavender)
                    TextEditor(text: $desire.scene).scrollContentBackground(.hidden).frame(minHeight: 245).padding(14).background(Palette.panel, in: RoundedRectangle(cornerRadius: 20)).accessibilityIdentifier("sceneEditor")
                    HStack { Label("First person · present tense", systemImage: "eye"); Spacer(); Text("\(desire.scene.split { $0.isWhitespace }.count) words") }.font(.caption).foregroundStyle(Palette.muted)
                    Text("Aim for 40–100 words. Guidance ends when the imagination stage begins.").font(.caption).foregroundStyle(Palette.muted)
                    PrimaryButton(title: "Save scene", icon: "checkmark") { onSave(desire); dismiss() }.disabled(desire.scene.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }.padding(24)
            }
        }.navigationTitle("Edit scene").navigationBarTitleDisplayMode(.inline)
    }
}
struct PrepareView: View {
    @EnvironmentObject var store: DesireStore
    var desireID: UUID
    @State private var playing = false
    var desire: Desire? { store.desires.first { $0.id == desireID } }
    var body: some View {
        ZStack {
            NightBackground()
            if let desire {
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        Text("Let the day go.").font(.system(size: 36, design: .serif))
                        Text("Get comfortable. Let your eyes grow heavy.\nThere is nothing to force tonight.").foregroundStyle(Palette.muted).lineSpacing(5)
                        VStack(alignment: .leading, spacing: 16) {
                            HStack { Text("TONIGHT’S SCENE").font(.caption).tracking(1.5); Spacer(); NavigationLink("Edit") { EditSceneView(desire: desire) { store.upsert($0) } } }.foregroundStyle(Palette.lavender)
                            Text(desire.title).font(.system(size: 25, design: .serif))
                            Text(desire.scene).font(.subheadline).foregroundStyle(Palette.muted).lineSpacing(6)
                        }.panel()
                        HStack { Text("Your 12-minute ritual").font(.title3); Spacer(); Image(systemName: "moon.stars").foregroundStyle(Palette.lavender) }
                        VStack(spacing: 22) {
                            stage("01", "Relax into stillness", "Gentle spoken guidance", "2 min")
                            stage("02", "Enter your scene", "Your scene, softly spoken", "1½ min")
                            stage("03", "Live in the feeling", "Rain only · repeat in your mind", "7½ min")
                            stage("04", "Drift away", "Rain fades into silence", "1 min")
                        }
                        Label("Gentle rain is included. Use a comfortable volume.", systemImage: "cloud.rain").font(.caption).foregroundStyle(Palette.muted)
                        PrimaryButton(title: "Begin tonight’s session", icon: "play.fill") { playing = true }
                    }.padding(24)
                }.fullScreenCover(isPresented: $playing) { NightPlayerView(desire: desire) }
            }
        }.navigationTitle("Prepare session").navigationBarTitleDisplayMode(.inline)
    }
    func stage(_ number: String, _ title: String, _ subtitle: String, _ duration: String) -> some View {
        HStack(spacing: 16) {
            Text(number).font(.caption.monospaced()).foregroundStyle(Palette.lavender).frame(width: 30, height: 36).background(Palette.panel, in: Capsule())
            VStack(alignment: .leading, spacing: 4) { Text(title).font(.subheadline); Text(subtitle).font(.caption).foregroundStyle(Palette.muted) }
            Spacer(); Text(duration).font(.caption).foregroundStyle(Palette.muted)
        }
    }
}
struct NightPlayerView: View {
    @EnvironmentObject var store: DesireStore
    @Environment(\.dismiss) var dismiss
    @StateObject private var player = SessionPlayer()
    @State private var confirmEnd = false
    @State private var recorded = false
    let desire: Desire
    let titles = ["Relax into stillness", "Enter your scene", "Live in the feeling", "Drift away", "Rest in what is done."]
    let captions = ["Let your body soften. You are supported.", "See through your own eyes. Feel it now.", "Repeat your moment gently. Only the rain remains.", "Nothing more to do. Let yourself rest.", "Your practice is complete. Carry the feeling gently."]
    var body: some View {
        ZStack {
            NightBackground()
            ScrollView {
                VStack(spacing: 30) {
                    HStack { Text("ALREADY / NIGHT SESSION").font(.system(size: 10)).tracking(2).foregroundStyle(Palette.muted); Spacer(); Button { confirmEnd = true } label: { Image(systemName: "xmark").padding(12) }.accessibilityLabel("End session") }.padding(.top, 16)
                    Text(desire.title).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
                    ZStack {
                        Circle().fill(RadialGradient(colors: [Palette.lavender.opacity(0.18), .indigo.opacity(0.07), .clear], center: .center, startRadius: 10, endRadius: 145))
                        Circle().stroke(Palette.lavender.opacity(0.12), lineWidth: 1).padding(16)
                        Circle().trim(from: 0, to: player.elapsed / player.plan.total).stroke(Palette.lavender.opacity(0.6), style: StrokeStyle(lineWidth: 2, lineCap: .round)).rotationEffect(.degrees(-90)).padding(16)
                        Image(systemName: player.phase == 4 ? "checkmark" : "moon.fill").font(.system(size: 65, weight: .ultraLight)).foregroundStyle(Palette.lavender).shadow(color: .purple.opacity(0.3), radius: 30)
                    }.frame(width: 265, height: 265).padding(.top, 20).accessibilityHidden(true)
                    VStack(spacing: 14) {
                        Text(titles[player.phase]).font(.system(size: 30, design: .serif))
                        Text(captions[player.phase]).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(5)
                    }
                    Text(player.remaining).font(.system(size: 40, weight: .ultraLight, design: .rounded)).monospacedDigit().foregroundStyle(Palette.lavender).accessibilityLabel("\(player.remaining) remaining")
                    if player.phase < 4 {
                        Button { player.toggle() } label: { Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.title2).frame(width: 76, height: 76).background(Palette.lavender.opacity(0.15), in: Circle()) }.accessibilityLabel(player.isPlaying ? "Pause session" : "Resume session")
                        Text(player.isPlaying ? "You can close your eyes now." : "Paused. Take your time.").font(.caption).foregroundStyle(Palette.muted)
                    } else { PrimaryButton(title: "Return home", icon: "moon") { dismiss() } }
                    HStack(spacing: 8) { ForEach(0..<4) { index in Capsule().fill(index <= player.phase ? Palette.lavender.opacity(0.7) : Palette.panel).frame(height: 3) } }.padding(.vertical, 20)
                }.padding(24)
            }
        }.interactiveDismissDisabled()
            .onAppear { player.start(scene: desire.scene) }
            .onDisappear { player.stop() }
            .onChange(of: player.phase) { _, phase in if phase == 4 && !recorded { recorded = true; store.finish() } }
            .confirmationDialog("End this session?", isPresented: $confirmEnd, titleVisibility: .visible) { Button("End session", role: .destructive) { player.stop(); dismiss() }; Button("Keep resting", role: .cancel) {} }
            .alert("Audio unavailable", isPresented: Binding(get: { player.error != nil }, set: { if !$0 { player.error = nil } })) { Button("Return") { dismiss() } } message: { Text(player.error ?? "") }
    }
}
