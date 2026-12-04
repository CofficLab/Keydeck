import Foundation
import PluginFileLog
import PluginSettingGeneral
import ProviderUninstall

/// Keydeck 在共享插件中的品牌配置。
///
/// 共享包只保留 Lumi / Wakey 等内置预设；Keydeck 的子系统、插件 id 与
/// 卸载文案集中在这里，避免散落在 manifest 的插件数组里。
enum KeydeckBranding {
    static let websiteURLString = "https://coffic.cn/"
    static let privacyPolicyURLString = "https://coffic.cn/privacy"
    static let termsOfServiceURLString = "https://coffic.cn/terms"

    nonisolated static let fileLog = FileLogBranding(
        applicationName: "Keydeck",
        subsystem: "com.coffic.keydeck",
        pluginID: "com.coffic.keydeck.plugin.file-log",
        diagnosticsArchiveNamePrefix: "Keydeck-Diagnostics"
    )

    nonisolated static let uninstall = UninstallBranding(
        applicationName: "Keydeck",
        willUninstallNotificationName: "com.coffic.keydeck.uninstall.will-uninstall",
        confirmationPhrase: String(
            localized: "Delete Keydeck data",
            table: "Core",
            bundle: .main,
            comment: "Phrase the user must type before deleting Keydeck data"
        ),
        applicationDataDisplayName: String(
            localized: "Keydeck data",
            table: "Core",
            bundle: .main,
            comment: "Uninstall target label for Keydeck application data"
        ),
        applicationDisplayName: String(
            localized: "Keydeck app",
            table: "Core",
            bundle: .main,
            comment: "Uninstall target label for the Keydeck app bundle"
        ),
        whitelistDescriptionName: "Keydeck",
        bundleIdentifierPrefix: "com.coffic.keydeck",
        legacyBundleIdentifier: "com.coffic.Keydeck",
        appGroupIdentifiers: [],
        debugAppGroupIdentifiers: [],
        legacyApplicationSupportDirectories: ["Keydeck"],
        keychainServices: [],
        debugKeychainServices: []
    )
}

extension SettingGeneralConfiguration {
    static var keydeck: Self {
        Self(
            pluginID: "com.coffic.keydeck.plugin.setting-general",
            loggerSubsystem: "com.coffic.keydeck.plugin.setting-general",
            applicationName: "Keydeck",
            description: "Registers the General settings entry with app info, diagnostics and uninstall.",
            openSettingsNotificationName: "lumi.openSettings",
            uninstallBranding: KeydeckBranding.uninstall,
            showsUpdateChannelSection: false,
            showsCLIInstallSection: false,
            alwaysShowManualsSection: false,
            showsDiagnosticsSection: true,
            showsUninstallSection: true,
            privacyDescription: String(
                localized: "Keydeck keeps your typing progress in a local file on this Mac. Nothing is uploaded or shared.",
                table: "Core",
                bundle: .main,
                comment: "Privacy statement shown in General settings"
            ),
            websiteURLString: KeydeckBranding.websiteURLString,
            privacyPolicyURLString: KeydeckBranding.privacyPolicyURLString,
            termsOfServiceURLString: KeydeckBranding.termsOfServiceURLString,
            registersOpenSettingsCommand: false
        )
    }
}
