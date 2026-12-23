import Foundation

public struct Release: Decodable, Sendable {
    public struct Asset: Decodable, Sendable {
        public let name: String
        public let digest: String?
    }

    private let tag_name: String
    private let assets: [Asset]
    private let draft: Bool
    private let prerelease: Bool

    public var version: String { String(tag_name.dropFirst()) }
    public var archive: String { "OpenCaps-\(version).zip" }

    public func isNewer(than current: String) -> Bool {
        guard !draft, !prerelease, tag_name.first == "v",
              version.wholeMatch(of: #/[0-9]+\.[0-9]+\.[0-9]+/#) != nil else { return false }
        return version.compare(current, options: .numeric) == .orderedDescending
    }

    public func matchesArchive(sha256: String) -> Bool {
        assets.contains { $0.name == archive && $0.digest == "sha256:" + sha256 }
    }
}
