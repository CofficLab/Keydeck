import KernelCore
import LumiLoggingKit
import os
import ProviderChatSection
import ProviderContentView
import ProviderDocsView
import ProviderRailView
import ProviderRootView
import ProviderStorage
import ProviderToolbar
import SwiftUI

/// 打字练习插件（Keydeck 宿主专用）。
///
/// 独立 App 只有一个主视图，因此不走 ActivityBar 入口：启动即把 `KeyTypingView`
/// 装进主内容区，并收起入口栏 / 内容头 / 侧栏等区域，让窗口只留下「工具栏 + 课程」。
@MainActor
public final class KeyTypingPlugin: SuperPlugin, SuperLog {
    nonisolated static let logger = Logger(subsystem: "com.coffic.keydeck.plugin.key-typing", category: "KeyTyping")
    public let id = "com.coffic.keydeck.plugin.key-typing"
    public let order = 20
    public let metadata = PluginMetadata(
        id: "com.coffic.keydeck.plugin.key-typing",
        name: pluginLocalization.string("Typing Practice"),
        description: pluginLocalization.string("Learn touch typing offline, one key at a time."),
        category: .general,
        stage: .stable,
        policy: .alwaysOn
    )

    private var viewModel: TypingViewModel?

    public init() {}

    public func onRegister(kernel: KernelCoreContainer) throws {
        guard let docs = kernel.resolveProvider((any DocsViewProviding).self) else { return }
        let name = pluginLocalization.string("Typing Practice")
        docs.addAbout(DocsEntry(id: id, name: name) { KeyTypingAboutView() })
        docs.addManual(DocsEntry(id: id, name: name) { KeyTypingManualView() })
    }

    public func onBoot(kernel: KernelCoreContainer) throws {
        let directory = kernel.resolveProvider((any StorageProviding).self)?
            .pluginDataDirectory(for: id) ?? Self.fallbackDirectory()
        let viewModel = TypingViewModel(store: FileTypingStore(directory: directory))
        viewModel.load()
        self.viewModel = viewModel

        let rootView = kernel.resolveProvider((any RootViewProviding).self)
        kernel.resolveProvider((any ToolbarProviding).self)?.setVisibleCategories([.global, .general])
        kernel.resolveProvider((any ChatSectionProviding).self)?.setVisible(false)
        rootView?.setRegionHidden(true, for: .activityBar)
        rootView?.setRailView(nil)
        rootView?.setContentHeaderViewHidden(true)
        kernel.resolveProvider((any ContentViewProviding).self)?
            .setContentView(AnyView(KeyTypingView(viewModel: viewModel)))
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        let rootView = kernel.resolveProvider((any RootViewProviding).self)
        let railView = kernel.resolveProvider((any RailViewProviding).self)
        rootView?.setRegionHidden(false, for: .activityBar)
        rootView?.setRailView(railView?.makeRailView())
        rootView?.setRailViewVisible(railView?.hasVisibleTabs ?? false)
        rootView?.setContentHeaderViewHidden(false)
        kernel.resolveProvider((any ToolbarProviding).self)?
            .setVisibleCategories(Set(ToolbarItemCategory.allCases))
        kernel.resolveProvider((any ChatSectionProviding).self)?.setVisible(true)
        kernel.resolveProvider((any ContentViewProviding).self)?.setContentView(nil)
        viewModel = nil
    }

    public func onUnregister(kernel: KernelCoreContainer) throws {
        kernel.resolveProvider((any DocsViewProviding).self)?.removeEntries(id: id)
    }

    /// 宿主没有装配存储 Provider 时的兜底目录，保证进度仍能落盘。
    private static func fallbackDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.coffic.keydeck", isDirectory: true)
            .appendingPathComponent("KeyTyping", isDirectory: true)
    }
}
