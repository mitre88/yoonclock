//
//  SettingsView.swift
//  Yoonclock
//

import SwiftUI

struct SettingsView: View {
    @Environment(ClockStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Section {
                    LiveFaceView(face: store.selectedFace, theme: store.currentTheme,
                                 config: store.config)
                        .aspectRatio(1.7, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text("Preview — \(store.selectedFace.name)")
                }

                Section("Time") {
                    Toggle("24-Hour Time", isOn: $store.config.twentyFourHour)
                    Toggle("Show Seconds", isOn: $store.config.showSeconds)
                    Toggle("Leading Zero on Hour", isOn: $store.config.padHour)
                }

                Section("On the Face") {
                    Toggle("Show Date", isOn: $store.config.showDate)
                    Toggle("Show Label", isOn: $store.config.showLabel)
                }

                Section {
                    Toggle("Auto-Dim at Night", isOn: $store.nightAutoDim)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Brightness in Stand Mode")
                            .font(.subheadline)
                        HStack {
                            Image(systemName: "sun.min").foregroundStyle(.secondary)
                            Slider(value: Binding(get: { 1 - store.standDim },
                                                  set: { store.standDim = 1 - $0 }), in: 0.15...1)
                            Image(systemName: "sun.max.fill").foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Stand Mode")
                } footer: {
                    Text("In Stand Mode the display stays awake so Butterclock works as a desk or nightstand clock. Rotate back to portrait to exit. On an open iPhone Duo, tap the clock and choose Exit.")
                }

                Section("General") {
                    Toggle("Haptics", isOn: $store.hapticsEnabled)
                        .onChange(of: store.hapticsEnabled) { _, on in Haptics.enabled = on }
                }

                Section {
                    LabeledContent("Version", value: appVersion)
                    Link(destination: URL(string: "https://mitre88.github.io/yoonclock/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    Link(destination: URL(string: "https://mitre88.github.io/yoonclock/")!) {
                        Label("Support", systemImage: "questionmark.circle")
                    }
                } header: {
                    Text("About")
                } footer: {
                    Text("Butterclock keeps everything on your device. No accounts, no tracking, no data leaves your iPhone.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { Haptics.tap(); dismiss() }
                }
            }
        }
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
}
