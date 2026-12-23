// Kept implementation-only so RecaptchaEnterprise doesn't leak into the
// generated .swiftinterface — SwiftBindings can't resolve it at bind time.
@_implementationOnly import RecaptchaEnterprise

/// Google's predefined reCAPTCHA actions.
public enum RecaptchaStandardAction: Int {
    case login
    case signup
}

// Named RecaptchaService rather than RecaptchaWrapper to avoid a Swift
// library-evolution issue where a type and its module share the same name.
public class RecaptchaService {

    private let client: RecaptchaClient

    private init(client: RecaptchaClient) {
        self.client = client
    }

    /// Initialises the reCAPTCHA client for the given site key.
    public static func createClient(siteKey: String) async throws -> RecaptchaService {
        let client = try await mapErrors { try await Recaptcha.fetchClient(withSiteKey: siteKey) }
        return RecaptchaService(client: client)
    }

    /// Runs a reCAPTCHA check and returns a token to verify server-side.
    public func execute(action: String) async throws -> String {
        let recaptchaAction = RecaptchaAction(customAction: action)
        return try await mapErrors { try await client.execute(withAction: recaptchaAction) }
    }

    /// Same as ``execute(action:)`` but with an explicit timeout in milliseconds.
    public func execute(action: String, timeout: Double) async throws -> String {
        let recaptchaAction = RecaptchaAction(customAction: action)
        return try await mapErrors { try await client.execute(withAction: recaptchaAction, withTimeout: timeout) }
    }

    /// Runs a reCAPTCHA check for one of Google's predefined actions.
    public func execute(standardAction: RecaptchaStandardAction) async throws -> String {
        let recaptchaAction = Self.recaptchaAction(for: standardAction)
        return try await mapErrors { try await client.execute(withAction: recaptchaAction) }
    }

    /// Same as ``execute(standardAction:)`` but with an explicit timeout in milliseconds.
    public func execute(standardAction: RecaptchaStandardAction, timeout: Double) async throws -> String {
        let recaptchaAction = Self.recaptchaAction(for: standardAction)
        return try await mapErrors { try await client.execute(withAction: recaptchaAction, withTimeout: timeout) }
    }

    private static func recaptchaAction(for standardAction: RecaptchaStandardAction) -> RecaptchaAction {
        switch standardAction {
        case .login: return RecaptchaAction.login
        case .signup: return RecaptchaAction.signup
        }
    }
}

/// Re-thrown in place of RecaptchaError so the C# exception message carries
/// Google's error code in a fixed format: "reCAPTCHA error <code>: <message>".
struct RecaptchaServiceError: Error, CustomStringConvertible {
    let code: Int
    let message: String

    var description: String { "reCAPTCHA error \(code): \(message)" }
}

private func mapErrors<T>(_ body: () async throws -> T) async throws -> T {
    do {
        return try await body()
    } catch let error as RecaptchaError {
        throw RecaptchaServiceError(code: error.errorCode.rawValue, message: error.errorMessage ?? error.localizedDescription)
    }
}
