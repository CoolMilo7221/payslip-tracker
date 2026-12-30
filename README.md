# Payslip Tracker

A single-page payslip tracker (`index.html`). You sign in with an account so you can use it on any phone or computer.

## How sign-in and sync work

1. **Account sign-in (Supabase).** Email and password. This tells the tracker whose data to sync.
2. **Tracker passcode (unchanged).** Your payslips, PDFs, goals, receipts and Gemini key are encrypted in the browser with AES-256, using a key that only your passcode (or Touch ID on a device where you set it up) can unlock. Only the encrypted data is uploaded, so neither Supabase nor anyone who gets into the database can read it.

Each device keeps its own encrypted copy, so it still opens offline and uploads changes once it's back online. Syncing is per item (payslip list, jobs, goals…), and the most recent save wins. PDFs download the first time you open them on a new device.

## One-time setup

### 1. Supabase (free tier is plenty)
1. Create a project at supabase.com.
2. **SQL Editor → New query**: paste all of `supabase-setup.sql` and click **Run**.
3. **Project Settings → API**: copy the **Project URL** and the **anon public** key.
4. **Authentication → URL Configuration**: set **Site URL** to the tracker's address (e.g. `https://<your-github-name>.github.io/payslip-tracker/`) and add it under **Redirect URLs** as well.
5. Open the tracker, choose **Create your account**, and confirm the email.
6. After you've made your account: **Authentication → Sign In / Providers → Email**, turn off **Allow new users to sign up**, so nobody else can make accounts on your project.

### 2. Put the keys in the page
In `index.html`, set:
```js
var CLOUD_URL='https://xxxx.supabase.co';
var CLOUD_KEY='<anon public key>';
```
Then run `node tools/finalize.mjs`. The page's security policy only runs a script whose exact fingerprint it lists, and only lets the page contact the servers it names. This command updates both. **Run it after any edit to the script.**

### 3. Host on GitHub Pages
Push this folder to a GitHub repository, then **Settings → Pages → Deploy from a branch → main / (root)**.

### 4. Move your existing payslips in
Open the updated page **on the Mac, in the same place and browser you use now**, sign in, and unlock with your passcode. It uploads everything. After that, sign in on any other device and unlock with the same passcode.

## Good to know
- **Forgot passcode** wipes the tracker on this device *and* in your account, because encrypted data can't be recovered without the passcode.
- **Sign out** (Security → Account & sync) can also remove the copy from the device, which is useful on a borrowed computer.
- Touch ID is set up per device.
- Folder auto-import (reading payslips from a Desktop folder) only works in Chrome/Edge on a computer.
