# BuildKit

Lets people who build their own iPhone app (Trio, Loop, LoopFollow, LoopCaregiver) see from inside it when it
expires, how their last build went and what to do about a failure, and start a new one. The phone talks to GitHub
directly.

**Not ready to embed yet.** The core is tested on Linux. The screens have not been tried on a phone, and nobody has signed
in with it for real.

## Add it to an app

Add the package, link `BuildKitUI`, and push one screen:

```swift
import BuildKitCore
import BuildKitUI

NavigationLink("App Build") {
    BuildKitView(configuration: .init(app: .trio, installedBranch: branch, expiresAt: expirationDate))
}
```

- `expiresAt` is the date the app already works out for itself.
- `installedBranch` is the branch the installed copy was built from. New builds start on it. Pass nil when the app cannot
  tell, and the person is asked before a build that may replace their version with another.
- Pass `clientID` and `appSlug` to use another GitHub App. It needs Device Flow switched on, and these permissions:
  Actions read and write, Checks read, Metadata read, Variables read.
- The default is Nocturne's GitHub App, which AID Doctor uses too and which asks for more: it can also write secrets and
  variables, though it can never read a secret, and read the person's email address. Connecting it gives Nocturne's
  service that access as well as the phone. The screen says so.
- Another app is one more `SelfBuiltApp`.

`BuildKitCore` has no interface of its own, for apps that want to draw theirs.

## What it does not do

- It cannot help with the first build, nor once the app has expired.
- It does not keep trying in the background: iOS does not allow that dependably.
- It finds forks only, not private copies, when it looks for the person's repository.
- Before a build it checks that nothing is writing the shared Apple certificate, but only in repositories connected to the
  GitHub App.
- It never reads build logs, which can hold the person's GitHub token.

## Working on it

`swift test` runs the core's tests on Linux or a Mac. The screens need a Mac: the Check workflow
compiles for iPhone and saves a picture of each screen. The failure rules and wording are AID Doctor's; export them
again with `Scripts/export-failures.py`.
