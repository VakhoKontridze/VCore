# VCore

## Resources

Projects that build against this library, such as its demo, are in the `projects` registry.

## Project Notes

Rules specific to this project, beyond the shared skills.

- **Checks.** Build and test with `swift test` from the repo root, which runs on macOS. A change to platform-gated code also builds for iOS with `xcodebuild -scheme VCore -destination 'platform=iOS Simulator,name=<iPhone>' build -quiet`. The suites of iOS-only code run on a simulator, with `xcodebuild -scheme VCore -destination 'platform=iOS Simulator,name=<iPhone>' -parallel-testing-enabled NO test`.
- **Changelog updates.** A change a library user would notice, such as a fix, a new or changed API, or a changed behavior, adds its `CHANGELOG.md` entry in the same change, without asking. It goes under the open version at the top, the one with no release date or link. When none is open, its version is agreed with the user first: a fix or a small improvement bumps the patch, a new feature or property the minor, and each version takes the next build number. A new major is prepared from July and released in September or October.
