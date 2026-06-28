# NetOut iOS App

WKWebView wrapper for https://netout.pages.dev

## How to get the IPA

### Step 1 — Upload to GitHub
1. Go to github.com → New repository → name it `netout-ios` → Create
2. Upload ALL these files keeping the folder structure exactly as-is
   (drag and drop the whole NetOut folder contents)

### Step 2 — Trigger the build
- Go to your repo → **Actions** tab
- Click **Build NetOut IPA** → **Run workflow** → **Run workflow**
- Wait ~5 minutes for it to finish (green checkmark)

### Step 3 — Download the IPA
- Click the completed workflow run
- Scroll down to **Artifacts**
- Download **NetOut-unsigned.zip**
- Extract it → you'll have `NetOut.ipa`

### Step 4 — Sideload via SideStore
1. Transfer `NetOut.ipa` to your iPhone (AirDrop, Files app, etc.)
2. Open SideStore → tap `+` → select the IPA
3. Done ✓

## Notes
- Requires internet (it's a web wrapper)
- Video playback works inline
- Supports both portrait and landscape
