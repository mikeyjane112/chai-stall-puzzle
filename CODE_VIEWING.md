# How to view and edit this code in a browser

You asked to "show the code" and to use "Codemagic or VS Code web
version anything". Here is the honest split — they are three
different tools, for three different jobs.

## 1. VS Code Web — this is the code viewer / editor

**VS Code Web = vscode.dev.** It is VS Code running in a browser
tab. No install, no download. You can read code, edit it, and
commit — from your phone or any computer.

### Once this repo is on GitHub (see "Push it first" below)

**Easiest — github.dev (same as VS Code Web, one keypress):**

1. Push the repo to GitHub (commands below).
2. Open the repo page on github.com in your browser.
3. Press **`.` (full stop / period key)** on your keyboard.
   The page turns into VS Code in the browser, with the repo open.
   Or change the URL: `github.com/<you>/chai-stall-puzzle`
   → `github.dev/<you>/chai-stall-puzzle`
4. Browse the folders on the left (`scripts/`, `scenes/`, `data/`),
   click any `.gd` file to read it.
5. Edit a file, then use the Source Control icon (left sidebar)
   to commit and push — same as VS Code on a computer.

**Or — vscode.dev directly:**

1. Go to https://vscode.dev
2. It opens empty. Use File → Open, or paste the GitHub repo URL
   when it asks for a repository.
3. Same editor, same files.

**What you can do there:** read, edit, commit, push, open pull
requests, review diffs. It is a real editor, not a preview.

**What you cannot do there:** run the Godot game. VS Code Web
cannot run Godot, and it cannot build an Android APK. For that
you need Godot itself (on a computer) or a CI build — see below.
Godot's `.tscn` scene files will open as text, which is fine for
reading, but you edit scenes properly in the Godot editor.

### Before it is on GitHub

Right now this code only exists in this workspace
(`~/workspace/games/chai-stall-puzzle/`). VS Code Web cannot see
it until it is pushed to GitHub. There is no way around that step
— push first, then the `.` trick works.

## 2. Codemagic — this is NOT a code viewer

**Codemagic = a build server (CI/CD) for mobile apps.** You
connect a GitHub repo, it builds the app in the cloud and gives
you an APK / AAB / IPA to install. That is all it does.

- **It is for:** Flutter / React Native / native Android / iOS
  builds. You push code, Codemagic builds it, you download the
  app file. It is genuinely useful *later*, for building the
  Android version without owning a build machine.
- **It is NOT for:** viewing code, editing code, or running a
  game in the browser. You cannot open Codemagic and "see the
  code" — it shows build logs, not an editor.
- **It is NOT a Godot builder by default.** Codemagic has no
  built-in Godot workflow. You *can* make it build a Godot game
  with a custom script (install Godot + export templates, run
  `godot --headless --export-release`), but that is a custom
  setup job, not a one-click thing — and it only makes sense
  once the game actually runs in Godot locally. Do not set up
  Codemagic for this project yet.
- **Rule of thumb:** VS Code Web = read/edit code. Godot =
  run/test the game. Codemagic = build the installable app
  file, later, when there is a game worth installing.

If the game were built in **Flutter** instead of Godot, Codemagic
would be the natural choice for Android builds (Flutter is its
home turf). For Godot, the natural CI is GitHub Actions with a
Godot export step — also a later job, not a v1 job.

## 3. Push it first — the exact commands

On the machine where this repo lives (this workspace), after
creating an **empty** repo on GitHub called `chai-stall-puzzle`
(do not add a README / .gitignore / licence there — this repo
already has them):

```bash
cd ~/workspace/games/chai-stall-puzzle
git remote add origin https://github.com/<your-username>/chai-stall-puzzle.git
git branch -M main
git push -u origin main
```

GitHub will ask you to sign in. **Sign in in the browser / with
a Personal Access Token — never paste a password into chat or
into a terminal someone else can see.** If GitHub asks for a
token, create one at GitHub → Settings → Developer settings →
Personal access tokens → Tokens (classic), with `repo` scope,
and use it as the password when pushing. Store it in a password
manager, not in chat.

After the push, open `https://github.com/<your-username>/chai-stall-puzzle`
and press `.` — you are now editing the game in VS Code Web.

## Checklist

- [ ] Create empty `chai-stall-puzzle` repo on GitHub
- [ ] Push (commands above) — nothing pushed yet, on purpose
- [ ] Press `.` on the GitHub repo page → VS Code Web opens
- [ ] Install Godot 4.4+ on a computer to actually run the game
- [ ] Codemagic: ignore for now; revisit at Android export time
