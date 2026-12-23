import AppKit
import CryptoKit
import OpenCapsCore

@MainActor
final class Updates: ObservableObject {
    @Published var automatic = UserDefaults.standard.object(forKey: "AutomaticUpdates") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(automatic, forKey: "AutomaticUpdates")
            schedule()
        }
    }
    @Published private(set) var busy = false
    @Published private(set) var available: Release?
    @Published private(set) var message = "GitHub Releases で最新版を確認します。"
    private var timer: Timer?

    func schedule() {
        timer?.invalidate()
        guard automatic else { return }
        let last = UserDefaults.standard.object(forKey: "LastUpdateCheck") as? Date ?? .distantPast
        let delay = min(86400, max(1, 86400 + last.timeIntervalSinceNow))
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.automatic else { return }
                await self.check()
            }
        }
    }

    func check() async {
        guard !busy else { return }
        busy = true
        message = "確認中…"
        defer {
            busy = false
            UserDefaults.standard.set(Date(), forKey: "LastUpdateCheck")
            schedule()
        }
        do {
            let url = URL(string: "https://api.github.com/repos/hiromame-s46/OpenCaps/releases/latest")!
            let data = try await Self.fetch(url)
            let release = try JSONDecoder().decode(Release.self, from: data)
            available = release.isNewer(than: AppInfo.version) ? release : nil
            message = available == nil ? "最新版を使用中です。" : "v\(release.version) に更新できます。"
        } catch {
            message = "更新を確認できませんでした。後でもう一度お試しください。"
        }
    }

    nonisolated private static func fetch(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
        request.setValue("OpenCaps", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return data
    }

    func install() async {
        guard !busy, let release = available else { return }
        busy = true
        defer { busy = false }
        message = "ダウンロードして検証中…"
        let app = Bundle.main.bundleURL
        do {
            let staging = try FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                                      appropriateFor: app, create: true)
            var cleanup = true
            defer { if cleanup { try? FileManager.default.removeItem(at: staging) } }
            let candidate = try await Self.prepare(release, in: staging)
            // Keep the original bundle in staging until the new process launches.
            try Self.swap(app, candidate)
            cleanup = false
            let config = NSWorkspace.OpenConfiguration()
            config.createsNewApplicationInstance = true
            do {
                _ = try await NSWorkspace.shared.openApplication(at: app, configuration: config)
                try? FileManager.default.removeItem(at: staging)
                NSApp.terminate(nil)
            } catch {
                try Self.swap(app, candidate)
                cleanup = true
                throw error
            }
        } catch {
            message = "更新できませんでした。GitHub Releases から手動でインストールしてください。"
        }
    }

    private static func swap(_ app: URL, _ candidate: URL) throws {
        guard renamex_np(app.path, candidate.path, UInt32(RENAME_SWAP)) == 0 else {
            throw POSIXError(.EIO)
        }
    }

    nonisolated private static func prepare(_ release: Release, in directory: URL) async throws -> URL {
        let url = URL(string: "https://github.com/hiromame-s46/OpenCaps/releases/download/v\(release.version)/\(release.archive)")!
        let data = try await fetch(url)
        let hash = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard release.matchesArchive(sha256: hash) else { throw URLError(.cannotDecodeContentData) }
        let zip = directory.appendingPathComponent(release.archive)
        try data.write(to: zip)
        try run("/usr/bin/ditto", ["-x", "-k", zip.path, directory.path])
        let candidate = directory.appendingPathComponent("OpenCaps.app")
        try run("/usr/bin/codesign", ["--verify", "--deep", "--strict", candidate.path])
        guard let bundle = Bundle(url: candidate), bundle.bundleIdentifier == AppInfo.bundleIdentifier,
              bundle.infoDictionary?["CFBundleShortVersionString"] as? String == release.version
        else { throw URLError(.cannotParseResponse) }
        return candidate
    }

    nonisolated private static func run(_ path: String, _ arguments: [String]) throws {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        try task.run()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else { throw URLError(.cannotOpenFile) }
    }
}
