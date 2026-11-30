# MGA Play Store Data Safety and Families Checklist

This declaration draft describes the current release implementation. Re-check all dependencies and app behavior before every store submission.

## Data safety answers for the current build

- Does the app collect or share required user data off-device? **No.** Profile name, settings, and practice history are processed and stored locally.
- Does the app contain ads? **No.**
- Does the app use analytics or behavioral tracking? **No.**
- Does the app require an account? **No.**
- Does the app request location, camera, microphone, contacts, phone, SMS, or advertising-ID access? **No.**
- Can users export data? **Yes, only after an explicit user action.** The OS save/share UI controls the selected destination. Google Play's user-initiated transfer exception should be reviewed when completing the final declaration.
- Data deletion method: clear MGA's app storage or uninstall the app. Exported copies are controlled by the user and must be deleted separately.

## Target audience / Families

- Declare the actual child age groups in Play Console's **Target audience and content** section.
- Declare that the app has no ads.
- Complete an accurate IARC content-rating questionnaire.
- Provide the hosted privacy-policy HTTPS URL in the store listing.
- Keep a privacy-policy link inside the app (Settings > Privacy Policy).
- Confirm the final merged Android manifest has no `AD_ID`, location, camera, or microphone permissions.
- Re-check every new SDK against Google Play Families requirements before adding it.

## Required publisher actions before submission

1. Host `docs/PRIVACY_POLICY.md` on a stable public HTTPS page.
2. Add a real developer support/privacy email to the hosted policy and Play Store listing.
3. Complete and submit Data safety, Target audience and content, Ads, and IARC forms in Play Console.
4. Verify these answers against the final signed App Bundle rather than a debug build.

## Official references checked on November 2, 2026

- Google Play Families policies: https://support.google.com/googleplay/android-developer/answer/9893335
- Data safety guidance: https://support.google.com/googleplay/android-developer/answer/10787469
- Prepare an app for review / privacy-policy requirement: https://support.google.com/googleplay/android-developer/answer/9859455
- Target audience and content: https://support.google.com/googleplay/android-developer/answer/9867159
