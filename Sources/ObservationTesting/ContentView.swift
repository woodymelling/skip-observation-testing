import SwiftUI
import Models

enum ContentTab: String, Hashable {
    case welcome, home, settings
}

struct ContentView: View {
    @AppStorage("tab") var tab = ContentTab.welcome
    @AppStorage("name") var welcomeName = "Skipper"
    @AppStorage("appearance") var appearance = ""
    @State var viewModel = ViewModel()

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                CounterView()
            }
            .tabItem { Label("Welcome", systemImage: "heart.fill") }
            .tag(ContentTab.welcome)

            NavigationStack {
                ItemListView()
                    .navigationTitle(Text("\(viewModel.items.count) Items"))
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(ContentTab.home)

            NavigationStack {
                SettingsView(appearance: $appearance, welcomeName: $welcomeName)
                    .navigationTitle("Settings")
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            .tag(ContentTab.settings)
        }
        .environment(viewModel)
        .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
    }
}

import Sharing

struct CounterView: View {
    @Bindable var model = CounterModel()

    @Shared(.inMemory("count")) var sharedCount = 0

    var body: some View {
        List {

            Section("@Observable Model in different module") {
                Text("Count: \(model.count)")
                    .font(.largeTitle)

                Button("+") {
                    model.increment()
                }
                Button("-") {
                    model.decrement()
                }
                Toggle("Flag \(model.flag ? "On" : "Off")", isOn: $model.flag)
                Text("Shared Count from @Observable: \(model.sharedCount)")
                    .font(.headline)
            }

            Section("swift-sharing value") {
                Text("Count: \(sharedCount)")
                    .font(.largeTitle)

                Button("+") {
                    $sharedCount.withLock { $0 += 1 }
                }
                Button("-") {
                    $sharedCount.withLock { $0 -= 1 }
                }
            }
        }

    }
}

enum ObservationExercise: Hashable {
    case navigationTitle
    case sqliteData
}

struct ItemListView : View {
    @Environment(ViewModel.self) var viewModel: ViewModel
    @State var titleCounter = CounterModel()

    var body: some View {
        List {
            Section("Observation") {
                NavigationLink("Live navigation title", value: ObservationExercise.navigationTitle)
                Button("Increment title count") {
                    titleCounter.increment()
                }
                NavigationLink("SQLiteData", value: ObservationExercise.sqliteData)
                    .accessibilityIdentifier("sqlite-data-exercise")
            }

            ForEach(viewModel.items) { item in
                ItemRow(item: item)
            }
            .onDelete { offsets in
                viewModel.items.remove(atOffsets: offsets)
            }
            .onMove { fromOffsets, toOffset in
                viewModel.items.move(fromOffsets: fromOffsets, toOffset: toOffset)
            }
        }
        .navigationDestination(for: Item.self) { item in
            ItemView(item: item)
                .navigationTitle(item.itemTitle)
        }
        .navigationDestination(for: ObservationExercise.self) { exercise in
            switch exercise {
            case .navigationTitle:
                Text("Tap Increment to update the navigation title.")
                    .navigationTitle(Text("Count: \(titleCounter.count)"))
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button("Increment") {
                                titleCounter.increment()
                            }
                        }
                    }
            case .sqliteData:
                SQLiteDataExercise()
            }
        }
        .toolbar {
            ToolbarItemGroup {
                Button {
                    withAnimation {
                        viewModel.items.insert(Item(), at: 0)
                    }
                } label: {
                    Label("Add", systemImage: "plus")
                }
            }
        }
    }
}

struct ItemRow: View {
    let item: Item
    @State var counter = CounterModel()

    // Does a test to ensure ForEach Observation doesn't cause over-render on other rows
    var body: some View {
        let renderStamp = String(UUID().uuidString.prefix(8))

        HStack {
            NavigationLink(value: item) {
                VStack(alignment: .leading) {
                    Label {
                        Text(item.itemTitle)
                    } icon: {
                        if item.favorite {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                        }
                    }

                    Text("Count \(counter.count) · Render \(renderStamp)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button("Increment") {
                counter.increment()
            }
            .buttonStyle(.borderless)
        }
    }
}

struct ItemView : View {
    @State var item: Item
    @Environment(ViewModel.self) var viewModel: ViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        Form {
            TextField("Title", text: $item.title)
                .textFieldStyle(.roundedBorder)
            Toggle("Favorite", isOn: $item.favorite)
            DatePicker("Date", selection: $item.date)
            Text("Notes").font(.title3)
            TextEditor(text: $item.notes)
                .border(Color.secondary, width: 1.0)
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    viewModel.save(item: item)
                    dismiss()
                }
                .disabled(!viewModel.isUpdated(item))
            }
        }
    }
}

struct SettingsView : View {
    @Binding var appearance: String
    @Binding var welcomeName: String

    var body: some View {
        Form {
            TextField("Name", text: $welcomeName)
            Picker("Appearance", selection: $appearance) {
                Text("System").tag("")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
               let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                Text("Version \(version) (\(buildNumber))")
            }
            HStack {
                PlatformHeartView()
                Text("Powered by [Skip](https://skip.dev)")
            }
        }
    }
}

/// A view that shows a blue heart on iOS and a green heart on Android.
struct PlatformHeartView : View {
    var body: some View {
        #if os(Android)
        ComposeView {
            HeartComposer()
        }
        #else
        Text(verbatim: "💙")
        #endif
    }
}

#if SKIP
/// Use a ContentComposer to integrate Compose content. This code will be transpiled to Kotlin.
struct HeartComposer : ContentComposer {
    @Composable func Compose(context: ComposeContext) {
        androidx.compose.material3.Text("💚", modifier: context.modifier)
    }
}
#endif
