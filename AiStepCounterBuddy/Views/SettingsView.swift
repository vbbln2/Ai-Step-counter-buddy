import SwiftUI

struct SettingsView: View {
    @AppStorage("claudeAPIKey") private var apiKey: String = ""
    @AppStorage("dailyGoal") private var dailyGoal: Int = 10000
    @EnvironmentObject var claudeService: ClaudeAPIService

    @State private var showAPIKeyField = false
    @State private var pendingAPIKey = ""
    @State private var testResult: String? = nil
    @State private var isTesting = false

    var body: some View {
        NavigationStack {
            Form {
                // Pixel's Goal
                Section {
                    Stepper(
                        value: $dailyGoal,
                        in: 1000...50000,
                        step: 500
                    ) {
                        HStack {
                            Label("Daily Goal", systemImage: "figure.walk")
                            Spacer()
                            Text("\(dailyGoal) steps")
                                .foregroundStyle(.secondary)
                                .font(.system(.body, design: .rounded))
                        }
                    }

                    HStack {
                        Text("Preset goals")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        ForEach([5000, 7500, 10000, 12000], id: \.self) { preset in
                            Button("\(preset/1000)k") {
                                dailyGoal = preset
                            }
                            .font(.caption)
                            .buttonStyle(.bordered)
                            .buttonBorderShape(.capsule)
                            .tint(dailyGoal == preset ? .green : .secondary)
                        }
                    }
                } header: {
                    Text("Pixel's Daily Goal")
                } footer: {
                    Text("Pixel's mood improves as you get closer to your goal!")
                }

                // Claude API Key
                Section {
                    if showAPIKeyField {
                        HStack {
                            SecureField("sk-ant-...", text: $pendingAPIKey)
                                .textContentType(.password)
                                .autocorrectionDisabled()
                            Button("Save") {
                                apiKey = pendingAPIKey
                                showAPIKeyField = false
                                pendingAPIKey = ""
                                testResult = nil
                            }
                            .font(.callout)
                            .tint(.green)
                            .disabled(pendingAPIKey.isEmpty)
                        }
                    } else {
                        HStack {
                            if apiKey.isEmpty {
                                Label("Not configured", systemImage: "xmark.circle")
                                    .foregroundColor(.secondary)
                            } else {
                                Label("API key saved", systemImage: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                            Spacer()
                            Button(apiKey.isEmpty ? "Add Key" : "Change") {
                                pendingAPIKey = ""
                                showAPIKeyField = true
                            }
                            .font(.callout)
                        }
                    }

                    if !apiKey.isEmpty {
                        Button {
                            Task { await runTest() }
                        } label: {
                            HStack {
                                if isTesting {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "antenna.radiowaves.left.and.right")
                                }
                                Text("Test Connection")
                            }
                        }
                        .disabled(isTesting)
                    }

                    if let result = testResult {
                        Text(result)
                            .font(.caption)
                            .foregroundColor(result.contains("Connected") ? .green : .red)
                    }
                } header: {
                    Text("Claude AI (Pixel's Voice)")
                } footer: {
                    Text("Pixel uses the Claude API to generate unique phrases. Your key is stored locally and never shared. Uses claude-haiku-4-5-20251001 with prompt caching for efficiency.")
                }

                // About
                Section("About") {
                    LabeledContent("App Version", value: "1.0")
                    LabeledContent("AI Model", value: "claude-haiku-4-5-20251001")
                    LabeledContent("Prompt Caching", value: "Enabled")

                    Link(destination: URL(string: "https://console.anthropic.com")!) {
                        HStack {
                            Text("Get a Claude API Key")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Reset
                Section {
                    Button(role: .destructive) {
                        UserDefaults.standard.removeObject(forKey: "companionState")
                        UserDefaults.standard.removeObject(forKey: "stepHistory")
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func runTest() async {
        isTesting = true
        testResult = nil
        testResult = await claudeService.testConnection()
        isTesting = false
    }
}
