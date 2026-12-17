//
//  RimeApi.swift
//  KeyboardKit
//
//  Created by Alex Man on 2/19/21.
//

import Foundation

import CocoaLumberjackSwift

private let patchHeader = "patch:\n"
private var correctorConfig = """
  translator/enable_correction: true
"""

// Make RimeApi a singleton with listener.
extension RimeApi {
    private static var _shared: RimeApi?
    private static var listener = RimeApiListener()
    static var stateChangeCallbacks: [RimeApiListener.StateChangeBlock] {
        get { listener.stateChangeCallbacks }
        set { listener.stateChangeCallbacks = newValue }
    }
    
    /// Add a state change callback and return a token for removal
    static func addStateChangeCallback(_ callback: @escaping RimeApiListener.StateChangeBlock) -> RimeApiListener.CallbackToken {
        return listener.addStateChangeCallback(callback)
    }
    
    /// Remove a state change callback by its token
    static func removeStateChangeCallback(token: RimeApiListener.CallbackToken) {
        listener.removeStateChangeCallback(token: token)
    }
    
    static var shared: RimeApi {
        if let shared = _shared {
            return shared
        }
        atexit {
            RimeApi._shared = nil
        }
        let shared = RimeApi(bundle: Bundle(for: RimeApi.self))
        _shared = shared
        return shared
    }
    
    static func closeShared() {
        DDLogInfo("Deinitializing RimeApi.")
        RimeApi._shared = nil
    }
}

// Proivde an app level initializer.
extension RimeApi {
    static func generateSchemaPatchFromSettings() {
        let userDataPath = DataFileManager.rimeUserDirectory
        let settings = Settings.cached
        var commonCustomPatch = ""
        
        let jyutPingSchemaCustomPath = userDataPath + "/jyut6ping3.custom.yaml"
        let commonSchemaCustomPath = userDataPath + "/common.custom.yaml"
        try? FileManager.default.removeItem(atPath: jyutPingSchemaCustomPath)
        try? FileManager.default.removeItem(atPath: commonSchemaCustomPath)
        
        if settings.rimeSettings.enableCorrector {
            commonCustomPatch += correctorConfig
        }
        
        if commonCustomPatch.count > 0 {
            DDLogInfo("commonCustomPatch: \(commonCustomPatch)")
            commonCustomPatch = patchHeader + commonCustomPatch
            do {
                try commonCustomPatch.write(toFile: commonSchemaCustomPath, atomically: true, encoding: .utf8)
            } catch {
                DDLogInfo("Failed to generate custom schema patch at \(commonSchemaCustomPath).")
            }
        }
        DDLogInfo("Rime patches generated.")
    }
    
    static func removeQuickStartFlagFile() {
        let userDataPath = DataFileManager.rimeUserDirectory
        guard let quickStartFlagFileName = RimeApi.quickStartFlagFileName() else {
            DDLogError("Cannot remove quick start flag because its file name is unavailable")
            return
        }
        try? FileManager.default.removeItem(atPath: "\(userDataPath)/\(quickStartFlagFileName)")
        DDLogInfo("Removed quick start flag file due to config change.")
    }
    
    convenience init(bundle: Bundle) {
        let schemaPath = DataFileManager.rimeSharedDirectory
        let userDataPath = DataFileManager.rimeUserDirectory
        
        if !DataFileManager.hasInstalled {
            DDLogError("Data files not installed - keyboard functionality will be limited")
        }
        
        // Generate schema patch.
        RimeApi.generateSchemaPatchFromSettings()
        
        DDLogInfo("Shared data path: \(schemaPath) User data path: \(userDataPath)")
        
        self.init(RimeApi.listener, sharedDataPath: schemaPath, userDataPath: userDataPath)
    }
    
    private static var appVersion: String {
        if let dict = Bundle.main.infoDictionary,
           let version = dict["CFBundleShortVersionString"] as? String,
           let bundleVersion = dict["CFBundleVersion"] as? String {
                return "\(version).\(bundleVersion)"
        }
        return "unknown"
    }
}

extension RimeApiState {
    public var debugDescription: String {
        description
    }
    
    public var description: String {
        switch self {
        case .uninitialized: return "uninitialized"
        case .deploying: return "deploying"
        case .failure: return "failure"
        case .succeeded: return "succeeded"
        @unknown default: return "unknown"
        }
    }
}

extension String.StringInterpolation {
    mutating func appendInterpolation(_ state: RimeApiState) {
        appendLiteral("\(state.description)")
    }
}
