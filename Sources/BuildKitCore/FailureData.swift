// Written by Scripts/export-failures.py: do not edit.
enum FailureData {
static let rules = ##"""
[
 {
  "cause": "GitHubAccountProblem",
  "pattern": "recent account payments have failed|spending limit needs to be increased|repository invocation blocked"
 },
 {
  "cause": "ForkOutOfDate",
  "pattern": "The configuration '[^']*' is not supported"
 },
 {
  "cause": "GitHubHadNoMac",
  "pattern": "not acquired by Runner|repeatedly failed to be acquired|GitHub did not have a computer free to run"
 },
 {
  "cause": "GitHubLostTheMac",
  "pattern": "lost communication with the server|runner has received a shutdown signal|The hosted runner encountered an error"
 },
 {
  "cause": "AppleAgreementNotAccepted",
  "pattern": "license agreement has been accepted|Apple requires an agreement to be accepted|PLA Update available|[Rr]equired agreement|agreement (is )?missing or (has )?expired|Program License Agreement"
 },
 {
  "cause": "AppleMembershipProblem",
  "pattern": "membership (has )?expired|not a member of any team|[Yy]our account has expired|no longer has a valid membership|don't have access to this membership resource|does not have a program membership|not associated with an active membership"
 },
 {
  "cause": "GitHubTokenProblem",
  "pattern": "GH_PAT secret is unset or empty|Unable to connect to GitHub using the GH_PAT|GH_PAT secret is lacking|Bad credentials|Authentication failed for 'https://github\\.com|without `workflow` scope|refusing to allow a Personal Access Token to create or update workflow|Permission to \\S+ denied"
 },
 {
  "cause": "GitHubTokenProblem",
  "pattern": "could not read Username for 'https://github\\.com'|Error cloning certificates (git )?repo"
 },
 {
  "cause": "GitHubTokenProblem",
  "pattern": "unable to access 'https://github\\.com/[^']*/Match-Secrets[^']*': The requested URL returned error: 403"
 },
 {
  "cause": "MatchSecretsRepositoryProblem",
  "pattern": "Match-Secrets' repository|Match-Secrets repository was found, but it is public"
 },
 {
  "cause": "MatchPasswordMissing",
  "pattern": "The MATCH_PASSWORD secret is unset"
 },
 {
  "cause": "MatchPasswordWrong",
  "pattern": "Unable to decrypt the Match-Secrets|Invalid password passed via 'MATCH_PASSWORD'|Couldn't decrypt the repo|bad decrypt"
 },
 {
  "cause": "AppleSecretProblem",
  "pattern": "The TEAMID secret is (unset|set but)"
 },
 {
  "cause": "AppleSecretProblem",
  "pattern": "The FASTLANE_KEY_ID secret is (unset|set but)"
 },
 {
  "cause": "AppleSecretProblem",
  "pattern": "The FASTLANE_ISSUER_ID secret is (unset|set but)"
 },
 {
  "cause": "AppleSecretProblem",
  "pattern": "The FASTLANE_KEY secret is (unset|set but)|invalid curve name|PEM routines:get_name:no start line"
 },
 {
  "cause": "AppleSecretProblem",
  "pattern": "Authentication credentials are missing or invalid"
 },
 {
  "cause": "TooManyCertificates",
  "pattern": "reached the maximum number of available [Dd]istribution certificates"
 },
 {
  "cause": "DuplicateProfiles",
  "pattern": "[Mm]ultiple profiles found with the name"
 },
 {
  "cause": "CertificateExpired",
  "pattern": "No valid distribution certificate found\\. Automated renewal|Your certificate '[^']*\\.cer' is not valid|Signing certificate is invalid\\. Signing certificate|No code signing identity found and cannot create a new one"
 },
 {
  "cause": "SavedCertificateUnusable",
  "pattern": "Certificate '[^']*' \\(stored in your storage\\) is not available on the Developer Portal"
 },
 {
  "cause": "AppNotInAppStoreConnect",
  "pattern": "Could not find an app on App Store Connect"
 },
 {
  "cause": "IdentifiersNotSetUp",
  "pattern": "LoopFollow\\S* Notification Service identifier is not set up yet|Apple Watch app identifiers are not set up yet"
 },
 {
  "cause": "AppGroupNotAssigned",
  "pattern": "Assign the \\S+ App Group .* to these identifiers|Provisioning profile .{1,200} (doesn't support the App Groups capability|doesn't include the App Groups capability|doesn't support the group\\.\\S+ App Group|doesn't match the entitlements file's value for the com\\.apple\\.security\\.application-groups|doesn't include the com\\.apple\\.security\\.application-groups)"
 },
 {
  "cause": "TimeSensitiveNotificationsMissing",
  "pattern": "Provisioning profile .{1,200} doesn't (include the com\\.apple\\.developer\\.usernotifications\\.time-sensitive|(include|support) the Time Sensitive Notifications capability)"
 },
 {
  "cause": "ProfilesOutOfDate",
  "pattern": "No matching provisioning profiles found and cannot create a new one because you enabled `readonly`|was not installed by match|No profile for team '[^']*' matching|Couldn't find bundle identifier|Provisioning profile .{1,200} doesn't (support|include|match)|requires a provisioning profile"
 },
 {
  "cause": "UploadRefused",
  "pattern": "bundle version must be higher|has already been used|Redundant Binary Upload|ENTITY_ERROR\\.RELATIONSHIP\\.INVALID\\.INVALID_STATE"
 },
 {
  "cause": "TemporaryServiceProblem",
  "pattern": "An unexpected error occurred on the server side|received status code 50\\d|did not receive a response|The request timed out|Internet connection appears to be offline|Failed to open TCP connection to api\\.appstoreconnect|Could not install WWDR certificate|Could not resolve package dependencies|Could not reach host index\\.rubygems\\.org|has used up its hourly GitHub API allowance|GitHub is temporarily limiting requests made with the GH_PAT secret|Unable to reach GitHub to check the GH_PAT secret"
 },
 {
  "cause": "WorkflowEditsClash",
  "pattern": "CONFLICT \\(content\\): Merge conflict in \\.github/workflows/"
 },
 {
  "cause": "ForkCannotUpdate",
  "pattern": "CONFLICT \\((content|submodule|modify/delete)\\)|Failed to merge in the changes|refusing to merge unrelated histories|non-fast-forward|Updates were rejected because|Could not push changes to target repo|New commits could not be pulled"
 },
 {
  "cause": "ForkOutOfDate",
  "pattern": "clone of '[^']*' into submodule path '[^']*' failed|repository '[^']*' not found|unable to access 'https://github\\.com/|Unable to find a destination matching the provided destination specifier|iOS [\\d.]+ is not installed|is not installed on this runner|xcode-select: error"
 },
 {
  "cause": "CodeCouldNotBeBuilt",
  "pattern": "Nanaimo::Reader::ParseError|Array missing ',' in between objects|Dictionary missing ';' after key-value pair|Found additional characters after parsing the root plist object|Invalid Info\\.plist value|[Cc]ustomization '[^']*' could not be applied|patch does not apply|error: patch failed|Failed to apply|could not build fake ancestor|information is lacking or useless|Build input files? cannot be found|unable to resolve module dependency|\\.swift:\\d+:\\d+: error:"
 }
]
"""##

static let copy = ##"""
{
 "Trio": {
  "Unrecognised": {
   "title": "We don't recognise this failure",
   "explanation": "We read the build's messages but did not find a cause we know. We would rather say so than guess.",
   "steps": [
    {
     "text": "Ask in the Trio Discord. Volunteers there help with builds. Include the link to the failed run, and leave out any passwords or keys.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    }
   ]
  },
  "GitHubHadNoMac": {
   "title": "GitHub had no Mac free for your build",
   "explanation": "Trio has to be built on a Mac, and GitHub lends one for each build. This time GitHub had none free and gave up waiting. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Try again later. Macs are easiest to get outside United States working hours: on weekdays between 01:00 and 09:00 UTC (the time in London in winter), or at any time at the weekend."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubLostTheMac": {
   "title": "GitHub lost the Mac partway through your build",
   "explanation": "The Mac GitHub lent for your build stopped answering before the build finished. This happens at GitHub from time to time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleAgreementNotAccepted": {
   "title": "Apple needs you to accept an agreement",
   "explanation": "Apple updates its developer agreement from time to time, and stops all builds until the account holder accepts the new one. This often happens to many people on the same day. It can also show up as an error about your Apple keys.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account. If a banner asks you to review an agreement, open it and accept it. You only need the \"Apple Developer Program License Agreement\"; you do not need the paid apps agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "If Apple says your membership has expired or your card was declined, renew it or update the card."
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "TimeSensitiveNotificationsMissing": {
   "title": "Trio needs \"Time Sensitive Notifications\" turned on at Apple",
   "explanation": "Newer versions of Trio send time-sensitive alerts. Apple only allows that if it is ticked on the Trio identifier in your developer account, and it is not ticked yet.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Click the one named \"Trio\" (its identifier is org.nightscout.TEAMID.trio)."
    },
    {
     "text": "Scroll down the list of capabilities, tick \"Time Sensitive Notifications\", then click \"Save\" at the top and confirm."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "IdentifiersNotSetUp": {
   "title": "New parts of Trio are not registered with Apple yet",
   "explanation": "This version of Trio has parts that need an identifier of their own at Apple. \"2. Add Identifiers\" makes them, and then each needs the Trio App Group.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"Trio App Group\" (group.org.nightscout.TEAMID.trio.trio-app-group), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"Trio\", \"Trio Watch App\" and \"Trio Watch Complication\"."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"Trio App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppGroupNotAssigned": {
   "title": "The Trio App Group is not switched on for every part of Trio",
   "explanation": "Each part of Trio has to be allowed to use the Trio App Group at Apple. At least one part is not.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"Trio App Group\" (group.org.nightscout.TEAMID.trio.trio-app-group), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"Trio\", \"Trio Watch App\" and \"Trio Watch Complication\". If one of them is not listed, run \"2. Add Identifiers\" in Actions first and wait for it to finish."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"Trio App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "ProfilesOutOfDate": {
   "title": "Apple's records for Trio need updating",
   "explanation": "The build could not get an up-to-date provisioning profile from Apple. This usually happens after Trio adds a new part or capability, or after identifiers are changed at Apple.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppNotInAppStoreConnect": {
   "title": "Trio has not been created in App Store Connect",
   "explanation": "Before the first upload, Apple needs an app record for Trio in App Store Connect (Apple's site for managing apps). It is missing, or it was removed.",
   "steps": [
    {
     "text": "Open Apps in App Store Connect. If Apple asks you to complete compliance requirements first, do that.",
     "link": {
      "href": "https://appstoreconnect.apple.com/apps",
      "label": "appstoreconnect.apple.com/apps"
     }
    },
    {
     "text": "If Trio is listed under \"Removed Apps\" at the bottom, open it, then \"App Information\", then \"Restore App\", and skip the next step."
    },
    {
     "text": "Otherwise click the blue +, then \"New App\". Tick iOS, type a name only you would use (such as \"Trio\" and your initials), choose your language, pick the Bundle ID org.nightscout.TEAMID.trio, type any SKU (such as 123), choose \"Full Access\" and click \"Create\". Never remove this app afterwards."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubTokenProblem": {
   "title": "Your GitHub access token (GH_PAT) does not work",
   "explanation": "The build uses an access token to save files in your GitHub account. It is missing, has expired, or lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "Open your GitHub tokens. If there is one named \"FastLane Access Token\", click it, then \"Regenerate token\". Otherwise make a new \"classic\" token named \"FastLane Access Token\".",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Set the expiry to \"No expiration\", tick \"workflow\" (this ticks \"repo\" too), and click the green button at the bottom.",
     "link": {
      "href": "https://github.com/settings/tokens/new",
      "label": "New classic token"
     }
    },
    {
     "text": "Copy the token now: GitHub shows it only once."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to GH_PAT, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleSecretProblem": {
   "title": "One of your Apple secrets is wrong",
   "explanation": "The build signs in to Apple with your Team ID and an App Store Connect key. Apple refused one of them. If Apple has an agreement waiting for you, that can cause this too, so check that first.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account and accept any agreement it shows. If there was one, wait 15 minutes and build again before changing anything else.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Check the TEAMID, FASTLANE_KEY_ID, FASTLANE_ISSUER_ID and FASTLANE_KEY secrets."
    },
    {
     "text": "TEAMID is your Team ID. The other three come from one App Store Connect key: under Users and Access, then Integrations, the Issuer ID is at the top and each key has a Key ID. FASTLANE_KEY is the whole text of the key file you downloaded for that key (its name ends in .p8), including the BEGIN and END lines. Apple lets you download a key only once; if you no longer have it, make a new key with the \"Admin\" role and use its three values.",
     "link": {
      "href": "https://appstoreconnect.apple.com/access/integrations/api",
      "label": "App Store Connect keys"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to each wrong secret, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordWrong": {
   "title": "Your MATCH_PASSWORD secret does not match",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that unlocks it, and the one saved now is not the one it was locked with.",
   "steps": [
    {
     "text": "If you have the original password, put it back. In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to MATCH_PASSWORD, paste the new value and click \"Update secret\"."
    },
    {
     "text": "If you do not have it, open your Match-Secrets repository on GitHub, then Settings, and at the bottom \"Delete this repository\". The next build makes a new one locked with the password you have now. Your installed Trio keeps working."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordMissing": {
   "title": "Your MATCH_PASSWORD secret is not set",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that locks and unlocks it. The build found no password: it was never added, or it is empty.",
   "steps": [
    {
     "text": "If you have built Trio with GitHub before, or another app such as Loop, LoopFollow or LoopCaregiver, find the password you chose then: your certificates are already locked with it, and a different one will not open them. If this is your first time, make up a password."
    },
    {
     "text": "Keep a copy of it somewhere safe. GitHub never shows a secret again once it is saved."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click \"New repository secret\", name it MATCH_PASSWORD, type the password as its value and save it. If MATCH_PASSWORD is already listed, click the pencil next to it instead."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchSecretsRepositoryProblem": {
   "title": "There is a problem with your Match-Secrets repository",
   "explanation": "Your certificates are kept in a private repository in your GitHub account called Match-Secrets. The build could not use it: most often because it has been made public, which it must never be.",
   "steps": [
    {
     "text": "Open your Match-Secrets repository on GitHub. If it is public, go to Settings and, at the bottom, change its visibility to private. If you cannot, delete it there instead; the next build makes a new one."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CertificateExpired": {
   "title": "Your Apple certificate has expired or was revoked",
   "explanation": "Apple certificates last a year. Yours has run out or was cancelled, and the build has not been allowed to make a new one.",
   "steps": [
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "Trio already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "SavedCertificateUnusable": {
   "title": "The certificate saved for your builds can no longer be used",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. The one in it does not work: it has run out, or it was cancelled at Apple. The build will not replace it while your Apple account has another certificate that works, so turning on certificate renewal does not fix this.",
   "steps": [
    {
     "text": "If you build other apps this way, such as Loop, LoopFollow or LoopCaregiver, know first that they use the same Match-Secrets repository. Deleting it does not cancel anything at Apple, and apps already on your phone keep working, but each of those apps needs its own certificate files made again before its next build."
    },
    {
     "text": "Open your Match-Secrets repository on GitHub, then Settings, and at the bottom choose \"Delete this repository\". Delete only Match-Secrets, never your copy of Trio."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button. It makes a new Match-Secrets repository, with a new certificate."
    },
    {
     "text": "Then, for each other app you build this way, run \"Create Certificates\" in its Actions on GitHub before you build it."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    }
   ]
  },
  "TooManyCertificates": {
   "title": "Your Apple account has no room for another certificate",
   "explanation": "Apple allows only a few distribution certificates at a time, and your account has them all. The build needs a new one and cannot make it.",
   "steps": [
    {
     "text": "Open Certificates at Apple and revoke the ones of type \"Distribution\". Leave \"Development\" ones alone.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If you build other apps this way, run \"Create Certificates\" in the Actions of each on GitHub before you build it again."
    },
    {
     "text": "Trio already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "DuplicateProfiles": {
   "title": "Apple has two provisioning profiles with the same name",
   "explanation": "The build makes its own provisioning profile, and cannot while your Apple account has more than one under that name, even one that has expired.",
   "steps": [
    {
     "text": "Open Profiles at Apple. Look for names that start with \"match AppStore\" and are listed more than once, and delete every one with that name. The build makes a new one, and Trio on the phone keeps working.",
     "link": {
      "href": "https://developer.apple.com/account/resources/profiles/list",
      "label": "Apple profiles"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleMembershipProblem": {
   "title": "Apple says your developer membership cannot be used",
   "explanation": "Apple refused access to your developer account. Usually the yearly membership has expired, a payment failed, or Apple needs the account holder to do something.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account as the account holder and follow anything it asks: renew the membership, update the card, or accept an agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If Apple shows nothing wrong, ask in the Trio Discord.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    }
   ]
  },
  "ForkCannotUpdate": {
   "title": "Your copy of Trio could not bring in the latest changes",
   "explanation": "Before building, your copy brings in the latest changes from the main Trio. That failed, usually because your copy has changes of its own that clash, or because your access token lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If it offers \"Update branch\", click it. If it offers only \"Discard commits\", click that: it removes changes made in your copy, not your settings or secrets."
    },
    {
     "text": "Check that your GH_PAT token has the \"workflow\" permission ticked.",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowEditsClash": {
   "title": "Changes to the build steps in your copy clash with the latest Trio",
   "explanation": "Before building, your copy brings in the latest changes from the main Trio. The files that describe the build steps were changed in your copy too, so GitHub could not put the two together.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If you do not need the changes made in your copy, click \"Discard commits\": that removes them and brings your copy up to date. It does not touch your settings or secrets."
    },
    {
     "text": "If you want to keep them, ask first: ask in the Trio Discord.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CodeCouldNotBeBuilt": {
   "title": "The Trio code itself did not build",
   "explanation": "Everything at GitHub and Apple worked, but the code could not be turned into an app. This is usually because of a change to the code: a customisation, or a test version of Trio.",
   "steps": [
    {
     "text": "If you added customisations, remove them and build again. If that works, the customisation needs updating for this Trio version."
    },
    {
     "text": "If you build a test branch (such as \"dev\"), switch back to the released version, or wait a day for a fix."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it still fails, ask in the Trio Discord.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    }
   ]
  },
  "ForkOutOfDate": {
   "title": "Your copy of Trio is too old to build",
   "explanation": "GitHub and Apple change their tools, and older versions of Trio's build steps stop working. Your copy needs the latest version.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\", then \"Update branch\" (or \"Discard commits\" if that is all it offers)."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadRefused": {
   "title": "Apple refused the finished app",
   "explanation": "The app was built, but TestFlight would not take it. Most often a build with the same number was already uploaded, for example when two builds ran close together.",
   "steps": [
    {
     "text": "Check TestFlight on your phone: a new build may already be there."
    },
    {
     "text": "If not, wait an hour, then build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadProbablySucceeded": {
   "title": "Your build probably reached TestFlight",
   "explanation": "The upload to Apple reported success, and only a check afterwards failed. The new build is probably in TestFlight already.",
   "steps": [
    {
     "text": "Open TestFlight on your phone and look for the new build. It can take up to an hour to appear after Apple has processed it."
    },
    {
     "text": "If it is not there after an hour, build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadedThenFailed": {
   "title": "Your build reached TestFlight",
   "explanation": "The app was built and uploaded to Apple. Only a later step failed, such as saving a copy of the build's files on GitHub, which the app on the phone does not need.",
   "steps": [
    {
     "text": "You do not need to build again. Open TestFlight on the phone and install the new Trio. It can take up to an hour to appear."
    },
    {
     "text": "If it is not there after an hour, ask in the Trio Discord, with the link to the failed run.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    }
   ]
  },
  "TemporaryServiceProblem": {
   "title": "A service the build needs was not working",
   "explanation": "Apple, GitHub or a download site the build uses had a problem at the time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Wait an hour or two."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "RanOutOfTime": {
   "title": "GitHub stopped the build because it took too long",
   "explanation": "GitHub allows a build only so much time. Most often the Mac it was given was slow, and nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it happens again, try at a quieter time, such as a weekend."
    }
   ]
  },
  "GitHubAccountProblem": {
   "title": "GitHub would not run the build",
   "explanation": "GitHub stopped the build before it began, because of something with your GitHub account: usually a failed payment or a spending limit or, in a private repository, free minutes that are used up. Those come back next month.",
   "steps": [
    {
     "text": "Open your GitHub billing settings and fix anything it shows.",
     "link": {
      "href": "https://github.com/settings/billing",
      "label": "github.com/settings/billing"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Trio\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowChanged": {
   "title": "The build failed at a step that is not part of standard Trio",
   "explanation": "Your repository's build steps have been changed, and one of the changed steps failed. We only know the standard steps, so we cannot say why.",
   "steps": [
    {
     "text": "If you or a helper changed the build steps, undo that change, or ask whoever made it."
    },
    {
     "text": "Otherwise ask in the Trio Discord, with the link to the failed run.",
     "link": {
      "href": "https://discord.triodocs.org",
      "label": "Trio Discord"
     }
    }
   ]
  }
 },
 "Loop": {
  "Unrecognised": {
   "title": "We don't recognise this failure",
   "explanation": "We read the build's messages but did not find a cause we know. We would rather say so than guess.",
   "steps": [
    {
     "text": "Ask for help where LoopDocs says. Volunteers there help with builds. Include the link to the failed run, and leave out any passwords or keys.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    }
   ]
  },
  "GitHubHadNoMac": {
   "title": "GitHub had no Mac free for your build",
   "explanation": "Loop has to be built on a Mac, and GitHub lends one for each build. This time GitHub had none free and gave up waiting. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Try again later. Macs are easiest to get outside United States working hours: on weekdays between 01:00 and 09:00 UTC (the time in London in winter), or at any time at the weekend."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubLostTheMac": {
   "title": "GitHub lost the Mac partway through your build",
   "explanation": "The Mac GitHub lent for your build stopped answering before the build finished. This happens at GitHub from time to time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleAgreementNotAccepted": {
   "title": "Apple needs you to accept an agreement",
   "explanation": "Apple updates its developer agreement from time to time, and stops all builds until the account holder accepts the new one. This often happens to many people on the same day. It can also show up as an error about your Apple keys.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account. If a banner asks you to review an agreement, open it and accept it. You only need the \"Apple Developer Program License Agreement\"; you do not need the paid apps agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "If Apple says your membership has expired or your card was declined, renew it or update the card."
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "TimeSensitiveNotificationsMissing": {
   "title": "Loop needs \"Time Sensitive Notifications\" turned on at Apple",
   "explanation": "Newer versions of Loop send time-sensitive alerts. Apple only allows that if it is ticked on the Loop identifier in your developer account, and it is not ticked yet.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Click the one named \"Loop\" (its identifier is com.TEAMID.loopkit.Loop)."
    },
    {
     "text": "Scroll down the list of capabilities, tick \"Time Sensitive Notifications\", then click \"Save\" at the top and confirm."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "IdentifiersNotSetUp": {
   "title": "New parts of Loop are not registered with Apple yet",
   "explanation": "This version of Loop has parts that need an identifier of their own at Apple. \"2. Add Identifiers\" makes them, and then each needs the Loop App Group.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"Loop App Group\" (group.com.TEAMID.loopkit.LoopGroup), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"Loop\", \"Loop Intent Extension\", \"Loop Status Extension\" and \"Loop Widget Extension\"."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"Loop App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppGroupNotAssigned": {
   "title": "The Loop App Group is not switched on for every part of Loop",
   "explanation": "Each part of Loop has to be allowed to use the Loop App Group at Apple. At least one part is not.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"Loop App Group\" (group.com.TEAMID.loopkit.LoopGroup), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"Loop\", \"Loop Intent Extension\", \"Loop Status Extension\" and \"Loop Widget Extension\". If one of them is not listed, run \"2. Add Identifiers\" in Actions first and wait for it to finish."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"Loop App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "ProfilesOutOfDate": {
   "title": "Apple's records for Loop need updating",
   "explanation": "The build could not get an up-to-date provisioning profile from Apple. This usually happens after Loop adds a new part or capability, or after identifiers are changed at Apple.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppNotInAppStoreConnect": {
   "title": "Loop has not been created in App Store Connect",
   "explanation": "Before the first upload, Apple needs an app record for Loop in App Store Connect (Apple's site for managing apps). It is missing, or it was removed.",
   "steps": [
    {
     "text": "Open Apps in App Store Connect. If Apple asks you to complete compliance requirements first, do that.",
     "link": {
      "href": "https://appstoreconnect.apple.com/apps",
      "label": "appstoreconnect.apple.com/apps"
     }
    },
    {
     "text": "If Loop is listed under \"Removed Apps\" at the bottom, open it, then \"App Information\", then \"Restore App\", and skip the next step."
    },
    {
     "text": "Otherwise click the blue +, then \"New App\". Tick iOS, type a name only you would use (such as \"Loop\" and your initials), choose your language, pick the Bundle ID com.TEAMID.loopkit.Loop, type any SKU (such as 123), choose \"Full Access\" and click \"Create\". Never remove this app afterwards."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubTokenProblem": {
   "title": "Your GitHub access token (GH_PAT) does not work",
   "explanation": "The build uses an access token to save files in your GitHub account. It is missing, has expired, or lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "Open your GitHub tokens. If there is one named \"FastLane Access Token\", click it, then \"Regenerate token\". Otherwise make a new \"classic\" token named \"FastLane Access Token\".",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Set the expiry to \"No expiration\", tick \"workflow\" (this ticks \"repo\" too), and click the green button at the bottom.",
     "link": {
      "href": "https://github.com/settings/tokens/new",
      "label": "New classic token"
     }
    },
    {
     "text": "Copy the token now: GitHub shows it only once."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to GH_PAT, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleSecretProblem": {
   "title": "One of your Apple secrets is wrong",
   "explanation": "The build signs in to Apple with your Team ID and an App Store Connect key. Apple refused one of them. If Apple has an agreement waiting for you, that can cause this too, so check that first.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account and accept any agreement it shows. If there was one, wait 15 minutes and build again before changing anything else.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Check the TEAMID, FASTLANE_KEY_ID, FASTLANE_ISSUER_ID and FASTLANE_KEY secrets."
    },
    {
     "text": "TEAMID is your Team ID. The other three come from one App Store Connect key: under Users and Access, then Integrations, the Issuer ID is at the top and each key has a Key ID. FASTLANE_KEY is the whole text of the key file you downloaded for that key (its name ends in .p8), including the BEGIN and END lines. Apple lets you download a key only once; if you no longer have it, make a new key with the \"Admin\" role and use its three values.",
     "link": {
      "href": "https://appstoreconnect.apple.com/access/integrations/api",
      "label": "App Store Connect keys"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to each wrong secret, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordWrong": {
   "title": "Your MATCH_PASSWORD secret does not match",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that unlocks it, and the one saved now is not the one it was locked with.",
   "steps": [
    {
     "text": "If you have the original password, put it back. In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to MATCH_PASSWORD, paste the new value and click \"Update secret\"."
    },
    {
     "text": "If you do not have it, open your Match-Secrets repository on GitHub, then Settings, and at the bottom \"Delete this repository\". The next build makes a new one locked with the password you have now. Your installed Loop keeps working."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordMissing": {
   "title": "Your MATCH_PASSWORD secret is not set",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that locks and unlocks it. The build found no password: it was never added, or it is empty.",
   "steps": [
    {
     "text": "If you have built Loop with GitHub before, or another app such as Trio, LoopFollow or LoopCaregiver, find the password you chose then: your certificates are already locked with it, and a different one will not open them. If this is your first time, make up a password."
    },
    {
     "text": "Keep a copy of it somewhere safe. GitHub never shows a secret again once it is saved."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click \"New repository secret\", name it MATCH_PASSWORD, type the password as its value and save it. If MATCH_PASSWORD is already listed, click the pencil next to it instead."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchSecretsRepositoryProblem": {
   "title": "There is a problem with your Match-Secrets repository",
   "explanation": "Your certificates are kept in a private repository in your GitHub account called Match-Secrets. The build could not use it: most often because it has been made public, which it must never be.",
   "steps": [
    {
     "text": "Open your Match-Secrets repository on GitHub. If it is public, go to Settings and, at the bottom, change its visibility to private. If you cannot, delete it there instead; the next build makes a new one."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CertificateExpired": {
   "title": "Your Apple certificate has expired or was revoked",
   "explanation": "Apple certificates last a year. Yours has run out or was cancelled, and the build has not been allowed to make a new one.",
   "steps": [
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "Loop already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "SavedCertificateUnusable": {
   "title": "The certificate saved for your builds can no longer be used",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. The one in it does not work: it has run out, or it was cancelled at Apple. The build will not replace it while your Apple account has another certificate that works, so turning on certificate renewal does not fix this.",
   "steps": [
    {
     "text": "If you build other apps this way, such as Trio, LoopFollow or LoopCaregiver, know first that they use the same Match-Secrets repository. Deleting it does not cancel anything at Apple, and apps already on your phone keep working, but each of those apps needs its own certificate files made again before its next build."
    },
    {
     "text": "Open your Match-Secrets repository on GitHub, then Settings, and at the bottom choose \"Delete this repository\". Delete only Match-Secrets, never your copy of Loop."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button. It makes a new Match-Secrets repository, with a new certificate."
    },
    {
     "text": "Then, for each other app you build this way, run \"Create Certificates\" in its Actions on GitHub before you build it."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    }
   ]
  },
  "TooManyCertificates": {
   "title": "Your Apple account has no room for another certificate",
   "explanation": "Apple allows only a few distribution certificates at a time, and your account has them all. The build needs a new one and cannot make it.",
   "steps": [
    {
     "text": "Open Certificates at Apple and revoke the ones of type \"Distribution\". Leave \"Development\" ones alone.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If you build other apps this way, run \"Create Certificates\" in the Actions of each on GitHub before you build it again."
    },
    {
     "text": "Loop already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "DuplicateProfiles": {
   "title": "Apple has two provisioning profiles with the same name",
   "explanation": "The build makes its own provisioning profile, and cannot while your Apple account has more than one under that name, even one that has expired.",
   "steps": [
    {
     "text": "Open Profiles at Apple. Look for names that start with \"match AppStore\" and are listed more than once, and delete every one with that name. The build makes a new one, and Loop on the phone keeps working.",
     "link": {
      "href": "https://developer.apple.com/account/resources/profiles/list",
      "label": "Apple profiles"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleMembershipProblem": {
   "title": "Apple says your developer membership cannot be used",
   "explanation": "Apple refused access to your developer account. Usually the yearly membership has expired, a payment failed, or Apple needs the account holder to do something.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account as the account holder and follow anything it asks: renew the membership, update the card, or accept an agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If Apple shows nothing wrong, ask for help where LoopDocs says.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    }
   ]
  },
  "ForkCannotUpdate": {
   "title": "Your copy of Loop could not bring in the latest changes",
   "explanation": "Before building, your copy brings in the latest changes from the main Loop. That failed, usually because your copy has changes of its own that clash, or because your access token lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If it offers \"Update branch\", click it. If it offers only \"Discard commits\", click that: it removes changes made in your copy, not your settings or secrets."
    },
    {
     "text": "Check that your GH_PAT token has the \"workflow\" permission ticked.",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowEditsClash": {
   "title": "Changes to the build steps in your copy clash with the latest Loop",
   "explanation": "Before building, your copy brings in the latest changes from the main Loop. The files that describe the build steps were changed in your copy too, so GitHub could not put the two together.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If you do not need the changes made in your copy, click \"Discard commits\": that removes them and brings your copy up to date. It does not touch your settings or secrets."
    },
    {
     "text": "If you want to keep them, ask first: ask for help where LoopDocs says.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CodeCouldNotBeBuilt": {
   "title": "The Loop code itself did not build",
   "explanation": "Everything at GitHub and Apple worked, but the code could not be turned into an app. This is usually because of a change to the code: a customisation, or a test version of Loop.",
   "steps": [
    {
     "text": "If you added customisations, remove them and build again. If that works, the customisation needs updating for this Loop version."
    },
    {
     "text": "If you build a test branch (such as \"dev\"), switch back to the released version, or wait a day for a fix."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it still fails, ask for help where LoopDocs says.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    }
   ]
  },
  "ForkOutOfDate": {
   "title": "Your copy of Loop is too old to build",
   "explanation": "GitHub and Apple change their tools, and older versions of Loop's build steps stop working. Your copy needs the latest version.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\", then \"Update branch\" (or \"Discard commits\" if that is all it offers)."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadRefused": {
   "title": "Apple refused the finished app",
   "explanation": "The app was built, but TestFlight would not take it. Most often a build with the same number was already uploaded, for example when two builds ran close together.",
   "steps": [
    {
     "text": "Check TestFlight on your phone: a new build may already be there."
    },
    {
     "text": "If not, wait an hour, then build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadProbablySucceeded": {
   "title": "Your build probably reached TestFlight",
   "explanation": "The upload to Apple reported success, and only a check afterwards failed. The new build is probably in TestFlight already.",
   "steps": [
    {
     "text": "Open TestFlight on your phone and look for the new build. It can take up to an hour to appear after Apple has processed it."
    },
    {
     "text": "If it is not there after an hour, build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadedThenFailed": {
   "title": "Your build reached TestFlight",
   "explanation": "The app was built and uploaded to Apple. Only a later step failed, such as saving a copy of the build's files on GitHub, which the app on the phone does not need.",
   "steps": [
    {
     "text": "You do not need to build again. Open TestFlight on the phone and install the new Loop. It can take up to an hour to appear."
    },
    {
     "text": "If it is not there after an hour, ask for help where LoopDocs says, with the link to the failed run.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    }
   ]
  },
  "TemporaryServiceProblem": {
   "title": "A service the build needs was not working",
   "explanation": "Apple, GitHub or a download site the build uses had a problem at the time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Wait an hour or two."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "RanOutOfTime": {
   "title": "GitHub stopped the build because it took too long",
   "explanation": "GitHub allows a build only so much time. Most often the Mac it was given was slow, and nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it happens again, try at a quieter time, such as a weekend."
    }
   ]
  },
  "GitHubAccountProblem": {
   "title": "GitHub would not run the build",
   "explanation": "GitHub stopped the build before it began, because of something with your GitHub account: usually a failed payment or a spending limit or, in a private repository, free minutes that are used up. Those come back next month.",
   "steps": [
    {
     "text": "Open your GitHub billing settings and fix anything it shows.",
     "link": {
      "href": "https://github.com/settings/billing",
      "label": "github.com/settings/billing"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build Loop\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowChanged": {
   "title": "The build failed at a step that is not part of standard Loop",
   "explanation": "Your repository's build steps have been changed, and one of the changed steps failed. We only know the standard steps, so we cannot say why.",
   "steps": [
    {
     "text": "If you or a helper changed the build steps, undo that change, or ask whoever made it."
    },
    {
     "text": "Otherwise ask for help where LoopDocs says, with the link to the failed run.",
     "link": {
      "href": "https://loopkit.github.io/loopdocs/browser/bb-errors/#where-to-get-help-with-browser-build",
      "label": "Where to get help, in LoopDocs"
     }
    }
   ]
  }
 },
 "LoopFollow": {
  "Unrecognised": {
   "title": "We don't recognise this failure",
   "explanation": "We read the build's messages but did not find a cause we know. We would rather say so than guess.",
   "steps": [
    {
     "text": "Ask in the Loop and Learn Discord. Volunteers there help with builds. Include the link to the failed run, and leave out any passwords or keys.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    }
   ]
  },
  "GitHubHadNoMac": {
   "title": "GitHub had no Mac free for your build",
   "explanation": "LoopFollow has to be built on a Mac, and GitHub lends one for each build. This time GitHub had none free and gave up waiting. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Try again later. Macs are easiest to get outside United States working hours: on weekdays between 01:00 and 09:00 UTC (the time in London in winter), or at any time at the weekend."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubLostTheMac": {
   "title": "GitHub lost the Mac partway through your build",
   "explanation": "The Mac GitHub lent for your build stopped answering before the build finished. This happens at GitHub from time to time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleAgreementNotAccepted": {
   "title": "Apple needs you to accept an agreement",
   "explanation": "Apple updates its developer agreement from time to time, and stops all builds until the account holder accepts the new one. This often happens to many people on the same day. It can also show up as an error about your Apple keys.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account. If a banner asks you to review an agreement, open it and accept it. You only need the \"Apple Developer Program License Agreement\"; you do not need the paid apps agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "If Apple says your membership has expired or your card was declined, renew it or update the card."
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "TimeSensitiveNotificationsMissing": {
   "title": "LoopFollow needs \"Time Sensitive Notifications\" turned on at Apple",
   "explanation": "Newer versions of LoopFollow send time-sensitive alerts. Apple only allows that if it is ticked on the LoopFollow identifier in your developer account, and it is not ticked yet.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Click the one named \"LoopFollow\" (its identifier is com.TEAMID.LoopFollow)."
    },
    {
     "text": "Scroll down the list of capabilities, tick \"Time Sensitive Notifications\", then click \"Save\" at the top and confirm."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "IdentifiersNotSetUp": {
   "title": "New parts of LoopFollow are not registered with Apple yet",
   "explanation": "This version of LoopFollow has parts that need an identifier of their own at Apple. \"2. Add Identifiers\" makes them, and then each needs the LoopFollow App Group.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"LoopFollow App Group\" (group.com.TEAMID.LoopFollow), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"LoopFollow\", \"LoopFollow Live Activity Extension\", \"LoopFollow Notification Service\", \"LoopFollow Watch App\" and \"LoopFollow Watch Complications\"."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"LoopFollow App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppGroupNotAssigned": {
   "title": "The LoopFollow App Group is not switched on for every part of LoopFollow",
   "explanation": "Each part of LoopFollow has to be allowed to use the LoopFollow App Group at Apple. At least one part is not.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"LoopFollow App Group\" (group.com.TEAMID.LoopFollow), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"LoopFollow\", \"LoopFollow Live Activity Extension\", \"LoopFollow Notification Service\", \"LoopFollow Watch App\" and \"LoopFollow Watch Complications\". If one of them is not listed, run \"2. Add Identifiers\" in Actions first and wait for it to finish."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"LoopFollow App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "ProfilesOutOfDate": {
   "title": "Apple's records for LoopFollow need updating",
   "explanation": "The build could not get an up-to-date provisioning profile from Apple. This usually happens after LoopFollow adds a new part or capability, or after identifiers are changed at Apple.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppNotInAppStoreConnect": {
   "title": "LoopFollow has not been created in App Store Connect",
   "explanation": "Before the first upload, Apple needs an app record for LoopFollow in App Store Connect (Apple's site for managing apps). It is missing, or it was removed.",
   "steps": [
    {
     "text": "Open Apps in App Store Connect. If Apple asks you to complete compliance requirements first, do that.",
     "link": {
      "href": "https://appstoreconnect.apple.com/apps",
      "label": "appstoreconnect.apple.com/apps"
     }
    },
    {
     "text": "If LoopFollow is listed under \"Removed Apps\" at the bottom, open it, then \"App Information\", then \"Restore App\", and skip the next step."
    },
    {
     "text": "Otherwise click the blue +, then \"New App\". Tick iOS, type a name only you would use (such as \"LoopFollow\" and your initials), choose your language, pick the Bundle ID com.TEAMID.LoopFollow, type any SKU (such as 123), choose \"Full Access\" and click \"Create\". Never remove this app afterwards."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubTokenProblem": {
   "title": "Your GitHub access token (GH_PAT) does not work",
   "explanation": "The build uses an access token to save files in your GitHub account. It is missing, has expired, or lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "Open your GitHub tokens. If there is one named \"FastLane Access Token\", click it, then \"Regenerate token\". Otherwise make a new \"classic\" token named \"FastLane Access Token\".",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Set the expiry to \"No expiration\", tick \"workflow\" (this ticks \"repo\" too), and click the green button at the bottom.",
     "link": {
      "href": "https://github.com/settings/tokens/new",
      "label": "New classic token"
     }
    },
    {
     "text": "Copy the token now: GitHub shows it only once."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to GH_PAT, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleSecretProblem": {
   "title": "One of your Apple secrets is wrong",
   "explanation": "The build signs in to Apple with your Team ID and an App Store Connect key. Apple refused one of them. If Apple has an agreement waiting for you, that can cause this too, so check that first.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account and accept any agreement it shows. If there was one, wait 15 minutes and build again before changing anything else.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Check the TEAMID, FASTLANE_KEY_ID, FASTLANE_ISSUER_ID and FASTLANE_KEY secrets."
    },
    {
     "text": "TEAMID is your Team ID. The other three come from one App Store Connect key: under Users and Access, then Integrations, the Issuer ID is at the top and each key has a Key ID. FASTLANE_KEY is the whole text of the key file you downloaded for that key (its name ends in .p8), including the BEGIN and END lines. Apple lets you download a key only once; if you no longer have it, make a new key with the \"Admin\" role and use its three values.",
     "link": {
      "href": "https://appstoreconnect.apple.com/access/integrations/api",
      "label": "App Store Connect keys"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to each wrong secret, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordWrong": {
   "title": "Your MATCH_PASSWORD secret does not match",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that unlocks it, and the one saved now is not the one it was locked with.",
   "steps": [
    {
     "text": "If you have the original password, put it back. In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to MATCH_PASSWORD, paste the new value and click \"Update secret\"."
    },
    {
     "text": "If you do not have it, open your Match-Secrets repository on GitHub, then Settings, and at the bottom \"Delete this repository\". The next build makes a new one locked with the password you have now. Your installed LoopFollow keeps working."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordMissing": {
   "title": "Your MATCH_PASSWORD secret is not set",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that locks and unlocks it. The build found no password: it was never added, or it is empty.",
   "steps": [
    {
     "text": "If you have built LoopFollow with GitHub before, or another app such as Trio, Loop or LoopCaregiver, find the password you chose then: your certificates are already locked with it, and a different one will not open them. If this is your first time, make up a password."
    },
    {
     "text": "Keep a copy of it somewhere safe. GitHub never shows a secret again once it is saved."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click \"New repository secret\", name it MATCH_PASSWORD, type the password as its value and save it. If MATCH_PASSWORD is already listed, click the pencil next to it instead."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchSecretsRepositoryProblem": {
   "title": "There is a problem with your Match-Secrets repository",
   "explanation": "Your certificates are kept in a private repository in your GitHub account called Match-Secrets. The build could not use it: most often because it has been made public, which it must never be.",
   "steps": [
    {
     "text": "Open your Match-Secrets repository on GitHub. If it is public, go to Settings and, at the bottom, change its visibility to private. If you cannot, delete it there instead; the next build makes a new one."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CertificateExpired": {
   "title": "Your Apple certificate has expired or was revoked",
   "explanation": "Apple certificates last a year. Yours has run out or was cancelled, and the build has not been allowed to make a new one.",
   "steps": [
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "LoopFollow already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "SavedCertificateUnusable": {
   "title": "The certificate saved for your builds can no longer be used",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. The one in it does not work: it has run out, or it was cancelled at Apple. The build will not replace it while your Apple account has another certificate that works, so turning on certificate renewal does not fix this.",
   "steps": [
    {
     "text": "If you build other apps this way, such as Trio, Loop or LoopCaregiver, know first that they use the same Match-Secrets repository. Deleting it does not cancel anything at Apple, and apps already on your phone keep working, but each of those apps needs its own certificate files made again before its next build."
    },
    {
     "text": "Open your Match-Secrets repository on GitHub, then Settings, and at the bottom choose \"Delete this repository\". Delete only Match-Secrets, never your copy of LoopFollow."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button. It makes a new Match-Secrets repository, with a new certificate."
    },
    {
     "text": "Then, for each other app you build this way, run \"Create Certificates\" in its Actions on GitHub before you build it."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    }
   ]
  },
  "TooManyCertificates": {
   "title": "Your Apple account has no room for another certificate",
   "explanation": "Apple allows only a few distribution certificates at a time, and your account has them all. The build needs a new one and cannot make it.",
   "steps": [
    {
     "text": "Open Certificates at Apple and revoke the ones of type \"Distribution\". Leave \"Development\" ones alone.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If you build other apps this way, run \"Create Certificates\" in the Actions of each on GitHub before you build it again."
    },
    {
     "text": "LoopFollow already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "DuplicateProfiles": {
   "title": "Apple has two provisioning profiles with the same name",
   "explanation": "The build makes its own provisioning profile, and cannot while your Apple account has more than one under that name, even one that has expired.",
   "steps": [
    {
     "text": "Open Profiles at Apple. Look for names that start with \"match AppStore\" and are listed more than once, and delete every one with that name. The build makes a new one, and LoopFollow on the phone keeps working.",
     "link": {
      "href": "https://developer.apple.com/account/resources/profiles/list",
      "label": "Apple profiles"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleMembershipProblem": {
   "title": "Apple says your developer membership cannot be used",
   "explanation": "Apple refused access to your developer account. Usually the yearly membership has expired, a payment failed, or Apple needs the account holder to do something.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account as the account holder and follow anything it asks: renew the membership, update the card, or accept an agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If Apple shows nothing wrong, ask in the Loop and Learn Discord.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    }
   ]
  },
  "ForkCannotUpdate": {
   "title": "Your copy of LoopFollow could not bring in the latest changes",
   "explanation": "Before building, your copy brings in the latest changes from the main LoopFollow. That failed, usually because your copy has changes of its own that clash, or because your access token lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If it offers \"Update branch\", click it. If it offers only \"Discard commits\", click that: it removes changes made in your copy, not your settings or secrets."
    },
    {
     "text": "Check that your GH_PAT token has the \"workflow\" permission ticked.",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowEditsClash": {
   "title": "Changes to the build steps in your copy clash with the latest LoopFollow",
   "explanation": "Before building, your copy brings in the latest changes from the main LoopFollow. The files that describe the build steps were changed in your copy too, so GitHub could not put the two together.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If you do not need the changes made in your copy, click \"Discard commits\": that removes them and brings your copy up to date. It does not touch your settings or secrets."
    },
    {
     "text": "If you want to keep them, ask first: ask in the Loop and Learn Discord.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CodeCouldNotBeBuilt": {
   "title": "The LoopFollow code itself did not build",
   "explanation": "Everything at GitHub and Apple worked, but the code could not be turned into an app. This is usually because of a change to the code: a customisation, or a test version of LoopFollow.",
   "steps": [
    {
     "text": "If you added customisations, remove them and build again. If that works, the customisation needs updating for this LoopFollow version."
    },
    {
     "text": "If you build a test branch (such as \"dev\"), switch back to the released version, or wait a day for a fix."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it still fails, ask in the Loop and Learn Discord.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    }
   ]
  },
  "ForkOutOfDate": {
   "title": "Your copy of LoopFollow is too old to build",
   "explanation": "GitHub and Apple change their tools, and older versions of LoopFollow's build steps stop working. Your copy needs the latest version.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\", then \"Update branch\" (or \"Discard commits\" if that is all it offers)."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadRefused": {
   "title": "Apple refused the finished app",
   "explanation": "The app was built, but TestFlight would not take it. Most often a build with the same number was already uploaded, for example when two builds ran close together.",
   "steps": [
    {
     "text": "Check TestFlight on your phone: a new build may already be there."
    },
    {
     "text": "If not, wait an hour, then build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadProbablySucceeded": {
   "title": "Your build probably reached TestFlight",
   "explanation": "The upload to Apple reported success, and only a check afterwards failed. The new build is probably in TestFlight already.",
   "steps": [
    {
     "text": "Open TestFlight on your phone and look for the new build. It can take up to an hour to appear after Apple has processed it."
    },
    {
     "text": "If it is not there after an hour, build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadedThenFailed": {
   "title": "Your build reached TestFlight",
   "explanation": "The app was built and uploaded to Apple. Only a later step failed, such as saving a copy of the build's files on GitHub, which the app on the phone does not need.",
   "steps": [
    {
     "text": "You do not need to build again. Open TestFlight on the phone and install the new LoopFollow. It can take up to an hour to appear."
    },
    {
     "text": "If it is not there after an hour, ask in the Loop and Learn Discord, with the link to the failed run.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    }
   ]
  },
  "TemporaryServiceProblem": {
   "title": "A service the build needs was not working",
   "explanation": "Apple, GitHub or a download site the build uses had a problem at the time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Wait an hour or two."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "RanOutOfTime": {
   "title": "GitHub stopped the build because it took too long",
   "explanation": "GitHub allows a build only so much time. Most often the Mac it was given was slow, and nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it happens again, try at a quieter time, such as a weekend."
    }
   ]
  },
  "GitHubAccountProblem": {
   "title": "GitHub would not run the build",
   "explanation": "GitHub stopped the build before it began, because of something with your GitHub account: usually a failed payment or a spending limit or, in a private repository, free minutes that are used up. Those come back next month.",
   "steps": [
    {
     "text": "Open your GitHub billing settings and fix anything it shows.",
     "link": {
      "href": "https://github.com/settings/billing",
      "label": "github.com/settings/billing"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopFollow\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowChanged": {
   "title": "The build failed at a step that is not part of standard LoopFollow",
   "explanation": "Your repository's build steps have been changed, and one of the changed steps failed. We only know the standard steps, so we cannot say why.",
   "steps": [
    {
     "text": "If you or a helper changed the build steps, undo that change, or ask whoever made it."
    },
    {
     "text": "Otherwise ask in the Loop and Learn Discord, with the link to the failed run.",
     "link": {
      "href": "https://discord.gg/KQgk3gzuYU",
      "label": "Loop and Learn Discord"
     }
    }
   ]
  }
 },
 "LoopCaregiver": {
  "Unrecognised": {
   "title": "We don't recognise this failure",
   "explanation": "We read the build's messages but did not find a cause we know. We would rather say so than guess.",
   "steps": [
    {
     "text": "Ask in the LoopCaregiver chat on Zulip. Volunteers there help with builds. Include the link to the failed run, and leave out any passwords or keys.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    }
   ]
  },
  "GitHubHadNoMac": {
   "title": "GitHub had no Mac free for your build",
   "explanation": "LoopCaregiver has to be built on a Mac, and GitHub lends one for each build. This time GitHub had none free and gave up waiting. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Try again later. Macs are easiest to get outside United States working hours: on weekdays between 01:00 and 09:00 UTC (the time in London in winter), or at any time at the weekend."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubLostTheMac": {
   "title": "GitHub lost the Mac partway through your build",
   "explanation": "The Mac GitHub lent for your build stopped answering before the build finished. This happens at GitHub from time to time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleAgreementNotAccepted": {
   "title": "Apple needs you to accept an agreement",
   "explanation": "Apple updates its developer agreement from time to time, and stops all builds until the account holder accepts the new one. This often happens to many people on the same day. It can also show up as an error about your Apple keys.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account. If a banner asks you to review an agreement, open it and accept it. You only need the \"Apple Developer Program License Agreement\"; you do not need the paid apps agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "If Apple says your membership has expired or your card was declined, renew it or update the card."
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "TimeSensitiveNotificationsMissing": {
   "title": "LoopCaregiver needs \"Time Sensitive Notifications\" turned on at Apple",
   "explanation": "Newer versions of LoopCaregiver send time-sensitive alerts. Apple only allows that if it is ticked on the LoopCaregiver identifier in your developer account, and it is not ticked yet.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Click the one named \"LoopCaregiver\" (its identifier is com.TEAMID.loopkit.LoopCaregiver)."
    },
    {
     "text": "Scroll down the list of capabilities, tick \"Time Sensitive Notifications\", then click \"Save\" at the top and confirm."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "IdentifiersNotSetUp": {
   "title": "New parts of LoopCaregiver are not registered with Apple yet",
   "explanation": "This version of LoopCaregiver has parts that need an identifier of their own at Apple. \"2. Add Identifiers\" makes them, and then each needs the LoopCaregiver App Group.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"LoopCaregiver App Group\" (group.com.TEAMID.loopkit.LoopCaregiverGroup), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"LoopCaregiver\", \"LoopCaregiverIntentExtension\", \"LoopCaregiverWatch\", \"LoopCaregiverWatchWidgetExtension\" and \"LoopCaregiverWidgetExtension\"."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"LoopCaregiver App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppGroupNotAssigned": {
   "title": "The LoopCaregiver App Group is not switched on for every part of LoopCaregiver",
   "explanation": "Each part of LoopCaregiver has to be allowed to use the LoopCaregiver App Group at Apple. At least one part is not.",
   "steps": [
    {
     "text": "Open Identifiers in your Apple Developer account.",
     "link": {
      "href": "https://developer.apple.com/account/resources/identifiers/list",
      "label": "Certificates, Identifiers & Profiles"
     }
    },
    {
     "text": "Change the menu at the top right from \"App IDs\" to \"App Groups\". If there is no \"LoopCaregiver App Group\" (group.com.TEAMID.loopkit.LoopCaregiverGroup), click the blue + button, choose \"App Groups\", and create it with that description and identifier."
    },
    {
     "text": "Switch the menu back to \"App IDs\". Do the next step for each of \"LoopCaregiver\", \"LoopCaregiverIntentExtension\", \"LoopCaregiverWatch\", \"LoopCaregiverWatchWidgetExtension\" and \"LoopCaregiverWidgetExtension\". If one of them is not listed, run \"2. Add Identifiers\" in Actions first and wait for it to finish."
    },
    {
     "text": "Click the identifier. Find \"App Groups\" in the list, make sure it is ticked, and click \"Configure\" (or \"Edit\") next to it. Select \"LoopCaregiver App Group\" only, click \"Continue\", then \"Save\", then \"Confirm\"."
    },
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "ProfilesOutOfDate": {
   "title": "Apple's records for LoopCaregiver need updating",
   "explanation": "The build could not get an up-to-date provisioning profile from Apple. This usually happens after LoopCaregiver adds a new part or capability, or after identifiers are changed at Apple.",
   "steps": [
    {
     "text": "In Actions, run \"2. Add Identifiers\" and wait for it to finish."
    },
    {
     "text": "Then run \"3. Create Certificates\" and wait for it to finish."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppNotInAppStoreConnect": {
   "title": "LoopCaregiver has not been created in App Store Connect",
   "explanation": "Before the first upload, Apple needs an app record for LoopCaregiver in App Store Connect (Apple's site for managing apps). It is missing, or it was removed.",
   "steps": [
    {
     "text": "Open Apps in App Store Connect. If Apple asks you to complete compliance requirements first, do that.",
     "link": {
      "href": "https://appstoreconnect.apple.com/apps",
      "label": "appstoreconnect.apple.com/apps"
     }
    },
    {
     "text": "If LoopCaregiver is listed under \"Removed Apps\" at the bottom, open it, then \"App Information\", then \"Restore App\", and skip the next step."
    },
    {
     "text": "Otherwise click the blue +, then \"New App\". Tick iOS, type a name only you would use (such as \"LoopCaregiver\" and your initials), choose your language, pick the Bundle ID com.TEAMID.loopkit.LoopCaregiver, type any SKU (such as 123), choose \"Full Access\" and click \"Create\". Never remove this app afterwards."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "GitHubTokenProblem": {
   "title": "Your GitHub access token (GH_PAT) does not work",
   "explanation": "The build uses an access token to save files in your GitHub account. It is missing, has expired, or lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "Open your GitHub tokens. If there is one named \"FastLane Access Token\", click it, then \"Regenerate token\". Otherwise make a new \"classic\" token named \"FastLane Access Token\".",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Set the expiry to \"No expiration\", tick \"workflow\" (this ticks \"repo\" too), and click the green button at the bottom.",
     "link": {
      "href": "https://github.com/settings/tokens/new",
      "label": "New classic token"
     }
    },
    {
     "text": "Copy the token now: GitHub shows it only once."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to GH_PAT, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleSecretProblem": {
   "title": "One of your Apple secrets is wrong",
   "explanation": "The build signs in to Apple with your Team ID and an App Store Connect key. Apple refused one of them. If Apple has an agreement waiting for you, that can cause this too, so check that first.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account and accept any agreement it shows. If there was one, wait 15 minutes and build again before changing anything else.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Check the TEAMID, FASTLANE_KEY_ID, FASTLANE_ISSUER_ID and FASTLANE_KEY secrets."
    },
    {
     "text": "TEAMID is your Team ID. The other three come from one App Store Connect key: under Users and Access, then Integrations, the Issuer ID is at the top and each key has a Key ID. FASTLANE_KEY is the whole text of the key file you downloaded for that key (its name ends in .p8), including the BEGIN and END lines. Apple lets you download a key only once; if you no longer have it, make a new key with the \"Admin\" role and use its three values.",
     "link": {
      "href": "https://appstoreconnect.apple.com/access/integrations/api",
      "label": "App Store Connect keys"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to each wrong secret, paste the new value and click \"Update secret\"."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordWrong": {
   "title": "Your MATCH_PASSWORD secret does not match",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that unlocks it, and the one saved now is not the one it was locked with.",
   "steps": [
    {
     "text": "If you have the original password, put it back. In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click the pencil next to MATCH_PASSWORD, paste the new value and click \"Update secret\"."
    },
    {
     "text": "If you do not have it, open your Match-Secrets repository on GitHub, then Settings, and at the bottom \"Delete this repository\". The next build makes a new one locked with the password you have now. Your installed LoopCaregiver keeps working."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchPasswordMissing": {
   "title": "Your MATCH_PASSWORD secret is not set",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. MATCH_PASSWORD is the password that locks and unlocks it. The build found no password: it was never added, or it is empty.",
   "steps": [
    {
     "text": "If you have built LoopCaregiver with GitHub before, or another app such as Trio, Loop or LoopFollow, find the password you chose then: your certificates are already locked with it, and a different one will not open them. If this is your first time, make up a password."
    },
    {
     "text": "Keep a copy of it somewhere safe. GitHub never shows a secret again once it is saved."
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\". Click \"New repository secret\", name it MATCH_PASSWORD, type the password as its value and save it. If MATCH_PASSWORD is already listed, click the pencil next to it instead."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "MatchSecretsRepositoryProblem": {
   "title": "There is a problem with your Match-Secrets repository",
   "explanation": "Your certificates are kept in a private repository in your GitHub account called Match-Secrets. The build could not use it: most often because it has been made public, which it must never be.",
   "steps": [
    {
     "text": "Open your Match-Secrets repository on GitHub. If it is public, go to Settings and, at the bottom, change its visibility to private. If you cannot, delete it there instead; the next build makes a new one."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CertificateExpired": {
   "title": "Your Apple certificate has expired or was revoked",
   "explanation": "Apple certificates last a year. Yours has run out or was cancelled, and the build has not been allowed to make a new one.",
   "steps": [
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "LoopCaregiver already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "SavedCertificateUnusable": {
   "title": "The certificate saved for your builds can no longer be used",
   "explanation": "Your certificates are kept, locked, in a private repository in your GitHub account called Match-Secrets. The one in it does not work: it has run out, or it was cancelled at Apple. The build will not replace it while your Apple account has another certificate that works, so turning on certificate renewal does not fix this.",
   "steps": [
    {
     "text": "If you build other apps this way, such as Trio, Loop or LoopFollow, know first that they use the same Match-Secrets repository. Deleting it does not cancel anything at Apple, and apps already on your phone keep working, but each of those apps needs its own certificate files made again before its next build."
    },
    {
     "text": "Open your Match-Secrets repository on GitHub, then Settings, and at the bottom choose \"Delete this repository\". Delete only Match-Secrets, never your copy of LoopCaregiver."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button. It makes a new Match-Secrets repository, with a new certificate."
    },
    {
     "text": "Then, for each other app you build this way, run \"Create Certificates\" in its Actions on GitHub before you build it."
    },
    {
     "text": "If the build then says you have too many certificates, open Certificates at Apple and revoke the ones of type \"Distribution\" (leave \"Development\" ones alone), then build again.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    }
   ]
  },
  "TooManyCertificates": {
   "title": "Your Apple account has no room for another certificate",
   "explanation": "Apple allows only a few distribution certificates at a time, and your account has them all. The build needs a new one and cannot make it.",
   "steps": [
    {
     "text": "Open Certificates at Apple and revoke the ones of type \"Distribution\". Leave \"Development\" ones alone.",
     "link": {
      "href": "https://developer.apple.com/account/resources/certificates/list",
      "label": "Apple certificates"
     }
    },
    {
     "text": "In your repository, open Settings, then \"Secrets and variables\", then \"Actions\", then the \"Variables\" tab. Click \"New repository variable\", name it ENABLE_NUKE_CERTS, set it to true, and save. If ENABLE_NUKE_CERTS is already listed, change it to true there instead of adding it."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If you build other apps this way, run \"Create Certificates\" in the Actions of each on GitHub before you build it again."
    },
    {
     "text": "LoopCaregiver already installed from TestFlight keeps working while you do this."
    }
   ]
  },
  "DuplicateProfiles": {
   "title": "Apple has two provisioning profiles with the same name",
   "explanation": "The build makes its own provisioning profile, and cannot while your Apple account has more than one under that name, even one that has expired.",
   "steps": [
    {
     "text": "Open Profiles at Apple. Look for names that start with \"match AppStore\" and are listed more than once, and delete every one with that name. The build makes a new one, and LoopCaregiver on the phone keeps working.",
     "link": {
      "href": "https://developer.apple.com/account/resources/profiles/list",
      "label": "Apple profiles"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "AppleMembershipProblem": {
   "title": "Apple says your developer membership cannot be used",
   "explanation": "Apple refused access to your developer account. Usually the yearly membership has expired, a payment failed, or Apple needs the account holder to do something.",
   "steps": [
    {
     "text": "Sign in to your Apple Developer account as the account holder and follow anything it asks: renew the membership, update the card, or accept an agreement.",
     "link": {
      "href": "https://developer.apple.com/account",
      "label": "developer.apple.com/account"
     }
    },
    {
     "text": "Wait about 15 minutes for Apple to catch up."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If Apple shows nothing wrong, ask in the LoopCaregiver chat on Zulip.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    }
   ]
  },
  "ForkCannotUpdate": {
   "title": "Your copy of LoopCaregiver could not bring in the latest changes",
   "explanation": "Before building, your copy brings in the latest changes from the main LoopCaregiver. That failed, usually because your copy has changes of its own that clash, or because your access token lacks the \"workflow\" permission.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If it offers \"Update branch\", click it. If it offers only \"Discard commits\", click that: it removes changes made in your copy, not your settings or secrets."
    },
    {
     "text": "Check that your GH_PAT token has the \"workflow\" permission ticked.",
     "link": {
      "href": "https://github.com/settings/tokens",
      "label": "github.com/settings/tokens"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowEditsClash": {
   "title": "Changes to the build steps in your copy clash with the latest LoopCaregiver",
   "explanation": "Before building, your copy brings in the latest changes from the main LoopCaregiver. The files that describe the build steps were changed in your copy too, so GitHub could not put the two together.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\". If you do not need the changes made in your copy, click \"Discard commits\": that removes them and brings your copy up to date. It does not touch your settings or secrets."
    },
    {
     "text": "If you want to keep them, ask first: ask in the LoopCaregiver chat on Zulip.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "CodeCouldNotBeBuilt": {
   "title": "The LoopCaregiver code itself did not build",
   "explanation": "Everything at GitHub and Apple worked, but the code could not be turned into an app. This is usually because of a change to the code: a customisation, or a test version of LoopCaregiver.",
   "steps": [
    {
     "text": "If you added customisations, remove them and build again. If that works, the customisation needs updating for this LoopCaregiver version."
    },
    {
     "text": "If you build a test branch (such as \"dev\"), switch back to the released version, or wait a day for a fix."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it still fails, ask in the LoopCaregiver chat on Zulip.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    }
   ]
  },
  "ForkOutOfDate": {
   "title": "Your copy of LoopCaregiver is too old to build",
   "explanation": "GitHub and Apple change their tools, and older versions of LoopCaregiver's build steps stop working. Your copy needs the latest version.",
   "steps": [
    {
     "text": "On your repository's main page, click \"Sync fork\", then \"Update branch\" (or \"Discard commits\" if that is all it offers)."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadRefused": {
   "title": "Apple refused the finished app",
   "explanation": "The app was built, but TestFlight would not take it. Most often a build with the same number was already uploaded, for example when two builds ran close together.",
   "steps": [
    {
     "text": "Check TestFlight on your phone: a new build may already be there."
    },
    {
     "text": "If not, wait an hour, then build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadProbablySucceeded": {
   "title": "Your build probably reached TestFlight",
   "explanation": "The upload to Apple reported success, and only a check afterwards failed. The new build is probably in TestFlight already.",
   "steps": [
    {
     "text": "Open TestFlight on your phone and look for the new build. It can take up to an hour to appear after Apple has processed it."
    },
    {
     "text": "If it is not there after an hour, build again."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "UploadedThenFailed": {
   "title": "Your build reached TestFlight",
   "explanation": "The app was built and uploaded to Apple. Only a later step failed, such as saving a copy of the build's files on GitHub, which the app on the phone does not need.",
   "steps": [
    {
     "text": "You do not need to build again. Open TestFlight on the phone and install the new LoopCaregiver. It can take up to an hour to appear."
    },
    {
     "text": "If it is not there after an hour, ask in the LoopCaregiver chat on Zulip, with the link to the failed run.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    }
   ]
  },
  "TemporaryServiceProblem": {
   "title": "A service the build needs was not working",
   "explanation": "Apple, GitHub or a download site the build uses had a problem at the time. Nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Wait an hour or two."
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "RanOutOfTime": {
   "title": "GitHub stopped the build because it took too long",
   "explanation": "GitHub allows a build only so much time. Most often the Mac it was given was slow, and nothing is wrong with your setup.",
   "steps": [
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    },
    {
     "text": "If it happens again, try at a quieter time, such as a weekend."
    }
   ]
  },
  "GitHubAccountProblem": {
   "title": "GitHub would not run the build",
   "explanation": "GitHub stopped the build before it began, because of something with your GitHub account: usually a failed payment or a spending limit or, in a private repository, free minutes that are used up. Those come back next month.",
   "steps": [
    {
     "text": "Open your GitHub billing settings and fix anything it shows.",
     "link": {
      "href": "https://github.com/settings/billing",
      "label": "github.com/settings/billing"
     }
    },
    {
     "text": "Start a new build: open Actions and click \"4. Build LoopCaregiver\" on the left, then click \"Run workflow\", then the green \"Run workflow\" button."
    }
   ]
  },
  "WorkflowChanged": {
   "title": "The build failed at a step that is not part of standard LoopCaregiver",
   "explanation": "Your repository's build steps have been changed, and one of the changed steps failed. We only know the standard steps, so we cannot say why.",
   "steps": [
    {
     "text": "If you or a helper changed the build steps, undo that change, or ask whoever made it."
    },
    {
     "text": "Otherwise ask in the LoopCaregiver chat on Zulip, with the link to the failed run.",
     "link": {
      "href": "https://loop.zulipchat.com/#narrow/stream/358458-Loop-Caregiver-App",
      "label": "LoopCaregiver chat on Zulip"
     }
    }
   ]
  }
 }
}
"""##
}
