# Google Play submission draft

## Store listing

Use the [Google Play asset pack](google-play-assets/README.md) for the listing
copy, app icon, feature graphic and previews.

## Privacy policy

Use the [Health Journal Privacy Policy](health-journal-privacy-policy.md) for
the dedicated RePass Cloud page. Proposed URL for the Play Console privacy
policy field is `https://repasscloud.com/legal/health-journal-privacy/`.
Confirm the live URL after publishing the policy.

## App content and release checks

- Complete the Health apps declaration for the app's medication and health
  journaling features. Confirm the applicable categories in Play Console.
- Use the shipped artifact and technical privacy evidence to complete Data
  safety. The expected answers are no developer collection and no developer
  sharing, subject to verification of the shipped build and Google's current
  definitions. Users can export files to their own destinations.
- Declare no ads and no account requirement. Reviewers can choose **Start
  fresh** and use fictional records without signing in. Complete target
  audience and content rating using publisher-approved answers.
- Use RePass Cloud Pty Ltd and hello@repasscloud.com in the listing. Add
  the Health Journal policy to its dedicated RePass Cloud page and confirm
  the page is publicly accessible before adding its URL in Play Console.
  The Android app includes the product-specific privacy text in Settings.
- Confirm package ID and version code against the intended Play Console listing.
- Build and verify the production AAB with `frk release vX.Y.Z android`,
  which signs it with the pinned upload key. See [Android release](android-release.md).
  Upload `dist/vX.Y.Z/health-journal-X.Y.Z+N.aab` to the internal test track
  first and check the Play-generated build before submitting for production
  review. Confirm the account's production access requirements in Play Console.
  The click-by-click Play Console steps are in
  `~/Developer/flutter-release-kit/docs/RELEASING.md`, part 6.

[Health apps policy](https://support.google.com/googleplay/android-developer/answer/16679511)
· [App content](https://support.google.com/googleplay/android-developer/answer/9859455)
· [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469)
· [Technical privacy evidence](technical-privacy.md)
· [Android release signing](android-release.md)
