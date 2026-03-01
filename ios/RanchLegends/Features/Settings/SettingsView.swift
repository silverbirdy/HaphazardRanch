import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var localizationManager: LocalizationManager
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            List {
                // Section 1: Language
                Section {
                    Picker(localizationManager.localized("settings_language"), selection: Binding(
                        get: { localizationManager.currentLanguage },
                        set: { localizationManager.setLanguage($0) }
                    )) {
                        ForEach(AppLanguage.allCases, id: \.self) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                } header: {
                    Text(localizationManager.localized("settings_language"))
                }

                // Section 2: Game Settings
                Section {
                    Toggle(localizationManager.localized("settings_sound"), isOn: $viewModel.soundEnabled)

                    Toggle(localizationManager.localized("settings_notifications"), isOn: Binding(
                        get: { viewModel.notificationsEnabled },
                        set: { viewModel.toggleNotifications($0) }
                    ))
                } header: {
                    Text(localizationManager.localized("settings_game"))
                }

                // Section 3: Info
                Section {
                    HStack {
                        Text(localizationManager.localized("settings_version"))
                        Spacer()
                        Text(viewModel.appVersion)
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(localizationManager.localized("settings_credits"))
                            .font(.subheadline.weight(.semibold))
                        Text(localizationManager.localized("settings_credits_text"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text(localizationManager.localized("settings_info"))
                }

                // Section 4: Reset
                Section {
                    Button(role: .destructive) {
                        viewModel.showResetConfirm = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                            Text(localizationManager.localized("settings_reset"))
                        }
                    }
                } header: {
                    Text(localizationManager.localized("settings_reset_section"))
                } footer: {
                    Text(localizationManager.localized("settings_reset_footer"))
                        .font(.caption)
                }
            }
            .navigationTitle(localizationManager.localized("settings_title"))
            .navigationBarTitleDisplayMode(.large)
            .alert(
                localizationManager.localized("settings_reset_confirm_title"),
                isPresented: $viewModel.showResetConfirm
            ) {
                Button(localizationManager.localized("settings_reset_confirm_btn"), role: .destructive) {
                    viewModel.resetAllData()
                }
                Button(localizationManager.localized("btn_cancel"), role: .cancel) {}
            } message: {
                Text(localizationManager.localized("settings_reset_confirm_message"))
            }
        }
    }
}
