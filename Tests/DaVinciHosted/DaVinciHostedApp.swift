import DaVinciComponents
import SwiftUI

@main
struct DaVinciHostedApp: App {
    var body: some Scene {
        WindowGroup {
            Group {
                if ProcessInfo.processInfo.arguments.contains("--locale") {
                    LocaleChecks()
                } else if ProcessInfo.processInfo.arguments.contains("--icon") {
                    IconChecks()
                } else {
                    ResizeChecks()
                }
            }
            .environment(\.locale, Locale(identifier: "en_US"))
        }
    }
}

private struct LocaleChecks: View {
    @State private var spanish = false
    @State private var selection = 0
    @State private var text = "DaVinci"

    var body: some View {
        VStack(spacing: 12) {
            Button("Change language") { spanish.toggle() }
            VStack(spacing: 8) {
                DSSegmentedControl(options: ["Day", "Week"], selectedIndex: $selection)
                DSButton("Save", isLoading: true) {}
                if let symbol = DSSymbol(systemName: "plus") {
                    DSIconButton(symbol: symbol, titleForAccessibility: "Add", isLoading: true) {}
                }
                DSActionRow(isLoading: true, accessibilityLabel: "Sync", action: {}, content: { Text("Sync") })
                DSSelectableRow(isSelected: true, accessibilityLabel: "Plan", action: {}, content: { Text("Plan") })
                DSActivityIndicator()
                DSProgressBar(value: 0.5)
                DSSwitch(isOn: .constant(false))
                DSTextField("Name", text: $text, configuration: .filled.trailing(.clear))
                DSRemoteImage(url: nil, geometry: .rectangle(size: CGSize(width: 80, height: 50)))
            }
            .environment(\.locale, Locale(identifier: spanish ? "es_MX" : "en_US"))
        }
        .padding(.horizontal)
    }
}

private struct IconChecks: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 24) {
            if let symbol = DSSymbol(systemName: "plus") {
                DSIconButton(symbol: symbol, titleForAccessibility: "Add", size: .small, shape: .circle) {
                    taps += 1
                }
                DSIconButton(symbol: symbol, titleForAccessibility: "Disabled", size: .small, isDisabled: true) {
                    taps += 1
                }
                DSIconButton(symbol: symbol, titleForAccessibility: "Busy", size: .small, isLoading: true) {
                    taps += 1
                }
            }
            Text("Taps: \(taps)").accessibilityIdentifier("tap-count")
        }
    }
}

private struct ResizeChecks: View {
    @State private var width: CGFloat = 320

    var body: some View {
        let rtlLarge = ProcessInfo.processInfo.arguments.contains("--rtl-large")
        VStack(spacing: 16) {
            HStack {
                Button("Narrow") { width = 180 }
                Button("Medium") { width = 250 }
                Button("Wide") { width = 320 }
            }
            ResizeViewport()
                .frame(width: width)
                .environment(\.layoutDirection, rtlLarge ? .rightToLeft : .leftToRight)
                .dynamicTypeSize(rtlLarge ? .accessibility1 : .large)
        }
    }
}

private struct ResizeViewport: View {
    @State private var selection = 0
    @State private var actions = 0
    @State private var sizes: [String: CGSize] = [:]

    var body: some View {
        VStack(spacing: 8) {
            DSButton("Continue") { actions += 1 }
                .onGeometryChange(for: CGSize.self, of: { $0.size }, action: { sizes["button"] = $0 })
            DSActionRow(accessibilityLabel: "Settings", action: { actions += 1 }, content: settingsRow)
                .onGeometryChange(for: CGSize.self, of: { $0.size }, action: { sizes["row"] = $0 })
            DSSegmentedControl(options: ["Day", "Week", "Month"], selectedIndex: $selection)
                .onGeometryChange(for: CGSize.self, of: { $0.size }, action: { sizes["segments"] = $0 })
            GeometryReader { proxy in
                DSRemoteImage(url: nil, geometry: .rectangle(size: proxy.size))
                    .onGeometryChange(for: CGSize.self, of: { $0.size }, action: { sizes["image"] = $0 })
            }
            .frame(height: 72)
            Text("Selection: \(selection), actions: \(actions)")
                .accessibilityIdentifier("viewport-state")
            HStack {
                ForEach(["button", "row", "segments", "image"], id: \.self) { id in
                    let size = sizes[id, default: .zero]
                    Text("\(Int(size.width.rounded()))×\(Int(size.height.rounded()))")
                        .font(.system(size: 9))
                        .accessibilityIdentifier("size-\(id)")
                }
            }
        }
    }

    private func settingsRow() -> some View {
        DSListRow(alignment: .top) {
            Image(systemName: "gearshape")
        } trailing: {
            DSRowAccessory(.chevron)
        } content: {
            Text("Advanced settings and preferences")
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
