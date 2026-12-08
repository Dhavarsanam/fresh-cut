# Publishing FreshCut on Google Play

Checklist for releasing **FreshCut** (`com.dsquare.freshcut`), developed by D².
Items marked ✅ are already done in the code. Items marked ⬜ are yours to do.

---

## 1. Already done in the app

| Requirement | Status |
|---|---|
| Unique package name: `com.dsquare.freshcut`. **This can never change after the first upload.** | ✅ |
| Targets Android 16 (API 36), which meets Play's target API requirement. Min Android 7.0 (API 24). | ✅ |
| Release signing reads `android/key.properties` (see step 2) | ✅ |
| Permissions: Internet plus foreground location only. No background location, SMS, contacts or camera. | ✅ |
| In-app account deletion: **Profile → Delete account**, with a confirmation dialog | ✅ |
| In-app privacy policy (**Profile → Privacy policy**, and linked from sign-up) | ✅ |
| Public privacy policy page: `docs/privacy-policy.html` | ✅ |
| Public account-deletion page: `docs/delete-account.html` | ✅ |
| Map credit "© OpenStreetMap contributors" shown on every map | ✅ |
| Builds as an Android App Bundle (`.aab`) | ✅ |

---

## 2. Create your upload key (one time, do it yourself)

Run this in a terminal and choose a strong password when asked. **Keep the `.jks` file and the passwords safe and backed up.** If you lose them you can't publish updates (Play App Signing lets you reset the key, but only through Google support).

```powershell
keytool -genkey -v -keystore "$env:USERPROFILE\freshcut-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create the file `android/key.properties`. It is git-ignored and must never be shared or committed:

```
storePassword=<the password you chose>
keyPassword=<the password you chose>
keyAlias=upload
storeFile=C:/Users/<you>/freshcut-upload.jks
```

## 3. Build the upload file

```powershell
cd "C:\(E) Folder\GSS Project\fresh_cut"
flutter build appbundle --release
```

Upload `build\app\outputs\bundle\release\app-release.aab`.
For every later update, raise the number after `+` in `pubspec.yaml` (`version: 1.0.0+1` → `1.0.1+2`).

---

## 4. Fix before publishing ⬜

1. **Support email.** Replace `support@your-domain.com` in
   `lib/core/constants/app_constants.dart`, `docs/privacy-policy.html` and `docs/delete-account.html`
   with a real address you check. Use the same email in Play Console.
2. **Host the two pages** in `docs/` on a public HTTPS URL, for example GitHub Pages or your own website.
   Play requires a privacy policy URL and an account-deletion URL.
3. **Real backend.** The app currently uses **mock data**: demo shops, fake orders, OTP code `1234`,
   and a mock "delete account" that has no server to delete from.
   Google rejects apps that pretend to take real orders or that don't work. Before a public
   release, connect the real API, or publish only to **Internal testing** until it is ready.
4. **Map tiles.** The free OpenStreetMap tile server is for light use only. Before real traffic,
   switch `OpenMapTiles.urlTemplate` to a paid or self-hosted OSM tile provider.
5. **Payments.** Physical goods (meat delivery) may use any payment provider. Google Play Billing is
   *not* required. Card and UPI are only placeholders today.

---

## 5. Play Console forms ⬜

**Developer account:** one-time $25 fee. New personal accounts must run a **closed test with at
least 12 testers for 14 days** before production access is granted.

**Store listing**
- App name: `FreshCut` (30 characters max)
- Short description (80 characters max), e.g. *Fresh meat & seafood from nearby butchers, delivered to your door.*
- Full description (4000 characters max)
- App icon: 512 × 512 PNG (from `assets/logo.png`)
- Feature graphic: 1024 × 500 PNG
- At least 2 phone screenshots (1080 × 1920 recommended)
- Category: **Food & Drink**. Contact email: your support email.

**App content**
- **Privacy policy:** URL of the hosted `privacy-policy.html`
- **App access:** "All or some functionality is restricted". Give reviewers a working test login
  (email + password, and the OTP if one is needed).
- **Ads:** No ads
- **Content rating (IARC questionnaire):** no violence, gambling or user-generated content. This
  should come out as *Everyone / 3+*.
- **Target audience:** 18+ (the app takes orders and payments). Not designed for children.
- **Account deletion:** URL of the hosted `delete-account.html`
- **Government / financial / health apps:** not applicable

**Data safety** (answer to match the privacy policy)

| Data type | Collected | Shared | Purpose | Optional? |
|---|---|---|---|---|
| Name, email, phone number | Yes | With the shop that fulfils the order | App functionality, account management | Required |
| Gender, date of birth | Yes | No | Account management | Optional |
| Precise location | Yes | No | App functionality (nearby shops, delivery pin) | Optional |
| Approximate location | Yes | No | App functionality | Optional |
| Address (delivery) | Yes | With the shop that fulfils the order | App functionality | Required for delivery |
| Purchase history (orders) | Yes | With the shop | App functionality | Required |

- Data is encrypted in transit: **Yes** (HTTPS)
- Users can request data deletion: **Yes** (in app and via the deletion URL)
- Data sold: **No**. Used for ads: **No**.

---

## 6. Release order

1. Internal testing: upload the `.aab` and test with your own account.
2. Closed testing: 12+ testers for 14 days (new personal accounts only).
3. Production: submit for review (usually 1–7 days).
