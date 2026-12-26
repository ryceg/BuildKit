# BuildKit

Lets people who build their own iPhone app (Trio, Loop, LoopFollow, LoopCaregiver) see from inside it when it
expires, how their last build went and what to do about a failure, and start a new one. The phone talks to GitHub
directly.

## Add it to an app

Add the package, link `BuildKitUI`, and push one screen:

```swift
import BuildKitCore
import BuildKitUI

NavigationLink("App Build") {
    BuildKitView(configuration: .init(app: .trio, expiresAt: expirationDate))
}
```

- `expiresAt` is the date the app already works out for itself.
- Set `app.branch` when the installed copy was not built from the usual branch.
- Pass `clientID` and `appSlug` to use another GitHub App. It needs Device Flow switched on, and these permissions:
  Actions read and write, Checks read, Metadata read, Variables read.
- Another app is one more `SelfBuiltApp`.

`BuildKitCore` has no interface of its own, for apps that want to draw theirs.

## What it does not do

- It cannot help with the first build, nor once the app has expired.
- It does not keep trying in the background: iOS does not allow that dependably.
- It never reads build logs, which can hold the person's GitHub token.

## Working on it

`swift test` runs the core's tests on Linux or a Mac. The screens need a Mac: run the Check workflow by hand, which
compiles for iPhone and saves a picture of each screen. The failure rules and wording are AID Doctor's; export them
again with `Scripts/export-failures.py`.
