// Just Say It – Stefano Roman Gunness · MIT License
import Foundation

/// The Mac updater rebuilds the published source in place; say clearly when that cannot work.
enum UpdatePreflight {
    static func blocker(hasBuildTools: Bool, installFolderWritable: Bool) -> String? {
        if !hasBuildTools {
            return "Automatic update needs Apple's Command Line Tools. Download the new Mac package from Releases instead."
        }
        if !installFolderWritable {
            return "This copy is in a folder Just Say It cannot update. After notes save, quit and install the new Mac package from Releases."
        }
        return nil
    }

    static func hasBuildTools() -> Bool {
        ["swift", "git"].allSatisfy { tool in
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
            p.arguments = ["--find", tool]
            p.standardOutput = FileHandle.nullDevice
            p.standardError = FileHandle.nullDevice
            guard (try? p.run()) != nil else { return false }
            p.waitUntilExit()
            return p.terminationStatus == 0
        }
    }
}
