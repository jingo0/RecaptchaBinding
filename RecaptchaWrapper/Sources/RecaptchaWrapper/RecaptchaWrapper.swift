// Kept implementation-only so RecaptchaEnterprise doesn't leak into the
// generated .swiftinterface — SwiftBindings can't resolve it at bind time.
@_implementationOnly import RecaptchaEnterprise

// Named RecaptchaService rather than RecaptchaWrapper to avoid a Swift
// library-evolution issue where a type and its module share the same name.
public class RecaptchaService {

    private let client: RecaptchaClient

    private init(client: RecaptchaClient) {
        self.client = client
    }

    /// Initialises the reCAPTCHA client for the given site key.
    public static func createClient(siteKey: String) async throws -> RecaptchaService {
        let client = try await Recaptcha.fetchClient(withSiteKey: siteKey)
        return RecaptchaService(client: client)
    }

    /// Runs a reCAPTCHA check and returns a token to verify server-side.
    public func execute(action: String) async throws -> String {
        let recaptchaAction = RecaptchaAction(customAction: action)
        return try await client.execute(withAction: recaptchaAction)
    }

    /// Same as ``execute(action:)`` but with an explicit timeout in milliseconds.
    public func execute(action: String, timeout: Double) async throws -> String {
        let recaptchaAction = RecaptchaAction(customAction: action)
        return try await client.execute(withAction: recaptchaAction, withTimeout: timeout)
    }
}
