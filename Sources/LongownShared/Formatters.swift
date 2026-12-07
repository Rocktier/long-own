import Foundation

/// Shared by App and Widget. Phase 2 will add widget snapshot helpers here.
public enum LongownFormatters {
    public static let isoDate: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        return formatter
    }()
}
