# Echo on Google Play — package and steps

## What the app is
- A thin Android shell (a "Trusted Web Activity") that opens **https://app.direct.echo.bioquantiq.ch/** full screen in Chrome.
- Course and engine changes in Chakra show up in the app on their own. A new app version is only needed if the **name, icon, colour or web address** changes.
- Package ID: `ch.bioquantiq.echo`. **This can never be changed after the first upload — confirm it.**
- Version 1.0.0 (code 1), targets Android 16 (API 36), runs on Android 7.0+.

## Files here
| File | What it is |
|---|---|
| `twa-manifest.json` | App settings (name, colours, address, icon) |
| `build.sh` | One command: gets the Android SDK, makes the project, makes the upload key, builds and signs `build/echo-1.0.0-vc1.aab` |
| `gen.js` | Used by build.sh to make the Android project |
| `assetlinks.json.template` | The link file Chakra must host (see step 5) |
| `keys/` | Upload key + password. **Not in git. Save both in the key vault.** If lost, Google can reset it, but that takes days. |

## Before the build (blockers)
1. **Network**: this cloud session must be allowed to reach `dl.google.com`, `public-assets.chakrahq.com` and `app.direct.echo.bioquantiq.ch`. (Or run `build.sh` on the Mac / a PC.)
2. **Reviewer login — the #1 rejection risk.** Echo signs in with an email link or code. Google's reviewer can't receive our emails. We need one of:
   - a reviewer account Chakra lets in with a fixed code or password, or
   - a demo login that needs no email.
   Ask Chakra which works. Without it, expect "App access" rejection.
3. **Link file** (`/.well-known/assetlinks.json`) on `app.direct.echo.bioquantiq.ch`. That domain is hosted by Chakra, so Chakra must add the file. Without it the app still works, but shows a browser address bar at the top. Google may treat that as "just a website" and reject it.

## Steps in Play Console (you)
1. **Create app**: name `Echo: Conversation Practice`, language English (UK), App, Free. Tick the declarations.
2. **App content** (left menu → Policy → App content):
   - Privacy policy URL — *(need the bioquantiq.ch privacy page link)*
   - App access → "Some functionality is restricted" → reviewer login from blocker 2
   - Ads → No
   - Content rating → fill the questionnaire (no violence, no gambling, no user chat) → category "Education"
   - Target audience → 18 and over (keeps us out of the children's rules)
   - Data safety → use the draft below
   - Government app → No. Financial features → None. Health → None.
3. **Store listing**: text below, plus:
   - icon 512×512 PNG
   - feature graphic 1024×500
   - 2–8 phone screenshots (portrait)
4. **Test and release → Internal testing**:
   - create release → upload `echo-1.0.0-vc1.aab`
   - accept "Play App Signing"
   - add your own Gmail as a tester
   - install on an Android phone and check sign-in, a full scenario, and the back button
5. **App integrity** → copy the **App signing key SHA-256**. Send it to me. I fill `assetlinks.json`, and Chakra hosts it.
6. **Production** → Countries: start with Switzerland (add more later) → create release (same AAB) → **Send for review**.

## Realistic timing
| Step | Time |
|---|---|
| Build, once network is allowed | 30–45 min |
| Console forms and graphics (your time) | 1.5–2 h |
| Internal test on a phone | same day |
| Google review, first app on a new account | usually 1–3 days, can be up to 7 |
| Chakra reviewer login + link file | depends on Chakra. Start today; this is the real critical path |

## Draft store text
- **Short description (80 max)**: Practise the moment before it matters. Rehearse big conversations, privately.
- **Full description**:
  Echo helps you get ready for the conversations that matter: a hard talk with your manager, a pay rise, feedback you need to give, or a difficult family moment.

  Pick a situation and Echo builds a realistic practice scenario around you. Work through it at your own pace, see how different choices play out, and walk into the real moment calmer and clearer.

  • Scenarios shaped to your role and situation
  • Practise in private. Tap and type, no microphone or camera
  • Clear, kind guidance after each step
  • Your saved practice can be erased at any time

  An Echo account is required. Sign in with the email you used for Echo.

## Draft Data safety answers (confirm with Chakra before submitting)
- Data collected: **Name, Email** (account management, app functionality); **other info you enter in your profile, e.g. gender, role** (app functionality); **app interactions and answers you type** (app functionality, personalisation).
- Shared with third parties: **No**. Chakra and the AI provider process data on our behalf as service providers, which Google does not count as sharing.
- Encrypted in transit: **Yes**.
- Users can ask for deletion: **Yes** → need a web page or email address for deletion requests. Google asks for this URL.
- Not collected: location, contacts, photos, microphone, payment info (payment happens on the website, not in the app).

## Rules we must keep
- **No buy buttons or "buy on our website" links inside the app.** I checked the current D2C course pages: there are none. Keep it that way.
- Lessons are AI-made. Google's AI-content rule asks for a way to **report offensive AI content** inside the app. A small "Report this" link on the lesson page (in the Chakra template) covers it. Worth adding before review.
- Optional voice input exists in the page code, but the FAQ says no microphone. Keep it switched off, or update the FAQ and the Data safety answers.
