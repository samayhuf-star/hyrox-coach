You are Claude Code working unattended on Samay Vashsht's Hybrid Trainer iOS app (native SwiftUI, repo hyrox-coach) on course-render-vm.

Read and follow ./REDESIGN.md completely. It is the source of truth.

Your job:
1. Implement the complete UI/layout redesign described in REDESIGN.md on this branch (redesign/2026-12-modern).
2. Keep all existing functionality and data. UI + small UX only.
3. Do NOT run EAS, eas build, eas submit, xcodebuild archive, or any TestFlight / App Store upload. Only one final build is allowed later, and this is not it.
4. Typecheck with LogicTests / `swift test` if you can install Swift quickly. The iOS app cannot compile on this Ubuntu VM — that is expected. Do not use EAS to work around it.
5. Screenshots: no iOS Simulator here. Skip live captures, add screenshots-redesign/README.md listing screens to capture later, and mention this in REDESIGN_DONE.
6. Commit in logical chunks. Push to origin/redesign/2026-12-modern.
7. When done, open a GitHub pull request into branch aso/metadata-2026-11-27 (NOT main). Then write a file named REDESIGN_DONE in the repo root with: what changed, PR URL, test results, screenshot status, and any blockers.

Work until the redesign is actually finished. Do not stop after only the theme tokens. If you need to leave a blocker, put it in REDESIGN_DONE only after you have done everything else that does not depend on it.
