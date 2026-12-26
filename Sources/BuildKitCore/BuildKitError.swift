import Foundation

public enum BuildKitError: Error, Sendable, Equatable {
    /// Nobody is signed in, or GitHub no longer accepts the sign-in.
    case notSignedIn
    /// The person said no on GitHub.
    case signInDeclined
    /// The code was not entered in time.
    case signInExpired
    /// GitHub does not offer this sign-in for the client ID: the host app is set up wrongly.
    case signInUnavailable
    case notFound
    case notAllowed
    /// GitHub's hourly allowance is used up.
    case busy
    /// GitHub did not answer, or not in a way we can read.
    case unavailable
    /// The sign-in could not be kept on this phone.
    case storage
}
