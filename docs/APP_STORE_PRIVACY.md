# MGA Apple App Store Privacy Checklist

This draft describes the current MGA implementation. Verify it again against the final iOS archive before submitting it in App Store Connect.

## Current implementation

- Accounts: none.
- Advertising: none.
- Third-party analytics or behavioral tracking: none.
- MGA developer backend: none.
- Location, camera, microphone, contacts, and advertising-ID access: none.
- Profile name, settings, and practice history: stored and processed locally in the iOS app container.
- Text-to-speech: uses the text-to-speech service available on the device.
- History exports: created only after an explicit user action and sent only to the destination selected in the iOS share sheet.

## App Privacy answers to verify in App Store Connect

Based on the current implementation, MGA itself does not collect data from the device and send it to the developer or an MGA server. Complete App Privacy accordingly only after checking the final archive and the privacy behavior of every included SDK.

## Required publisher actions

1. Host `docs/PRIVACY_POLICY.md` on a stable public HTTPS page.
2. Replace the generic contact wording with the real developer privacy/support email.
3. Add the hosted URL to App Store Connect and keep the in-app Privacy Policy accessible.
4. Complete the App Privacy questionnaire, age rating, and target-audience information accurately.
5. If MGA is submitted to Apple's Kids Category, review the Kids Category rules, parental-gate requirements, external links, and third-party SDK restrictions before submission.
6. Re-check the final iOS archive for unexpected entitlements, permissions, network SDKs, analytics, or tracking declarations.
