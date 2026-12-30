# Payslip Tracker

A single-page payslip tracker (`index.html`). You sign in with an account so you can use it on any phone or computer.

## How sign-in and sync work

There's no account: **your tracker passcode is the only thing you type, on any device.**
- The passcode is stretched (PBKDF2, 600,000 rounds) into the password of the tracker's single private Supabase login (`owner@payslip-tracker.app`), so only your passcode can open the online copy.
- Your payslips, PDFs, goals, receipts and Gemini key are encrypted in the browser with AES-256 under a key wrapped by the same passcode. Only encrypted data is uploaded.
- Because the passcode is the only key online, sync needs a passcode of **at least 10 characters**.
- Devices stay remembered, so after the first unlock it's passcode or Touch ID as usual. Each device keeps an encrypted copy and works offline.

## Setup (already done for coolmilo7221.github.io/payslip-tracker)
1. Supabase project → SQL Editor → run `supabase-setup.sql`.
2. Authentication → Sign In / Providers: **Confirm email off**.
3. Put the Project URL and publishable key in `CLOUD_URL` / `CLOUD_KEY` in `index.html`, then run `node tools/finalize.mjs` (updates the page's security policy; **run it after any script edit**).
4. Push to GitHub (Pages serves `main` / root).
5. Unlock once on the device that has your payslips (it creates the online tracker), then turn **Allow new users to sign up** off in Supabase.

## Good to know
- **Forgot passcode** wipes the tracker on this device *and* in your account, because encrypted data can't be recovered without the passcode.
- **Forget this device** (Security → Sync between devices) can also remove the copy from the device, which is useful on a borrowed computer.
- Touch ID is set up per device.
- Folder auto-import (reading payslips from a Desktop folder) only works in Chrome/Edge on a computer.
