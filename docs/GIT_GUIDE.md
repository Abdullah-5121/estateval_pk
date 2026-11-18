# Git workflow for EstateVal PK

Rule: nobody commits straight to `main`. Every week gets a feature branch and a pull request (PR).

## One-time setup (do once)

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
```

1. On github.com click **New repository**, name it `estateval_pk`, leave it empty
   (no README, no .gitignore - they already exist in the project).
2. Add your teammate (and your sir) under Settings -> Collaborators.

## First push: put `main` on GitHub

`main` should start nearly empty so that Week 1 shows up as a real pull request.
From the project folder:

```bash
git init -b main
git add README.md .gitignore
git commit -m "chore: initial commit with README and .gitignore"
git remote add origin https://github.com/<your-username>/estateval_pk.git
git push -u origin main
```

## Every week (the loop)

```bash
# 1. start from an up-to-date main
git checkout main
git pull origin main

# 2. create the week's branch
git checkout -b feature/setup-design-system

# 3. add the week's files, then check what changed
git status

# 4. commit in small logical steps (3-6 commits per week looks professional)
git add pubspec.yaml analysis_options.yaml setup.sh setup.bat
git commit -m "chore: add Flutter project setup"

git add lib/core lib/data
git commit -m "feat(core): add theme, PKR formatters and constants"

git add lib/widgets
git commit -m "feat(widgets): add shared UI components"

git add lib/main.dart lib/screens
git commit -m "feat(demo): add design system demo screen"

git add test docs README.md
git commit -m "test: add formatter and validator tests; add docs"

# 5. push the branch
git push -u origin feature/setup-design-system
```

Then on GitHub: **Compare & pull request** -> base `main`, compare `feature/setup-design-system`
-> write a short description (what was added, how to test) -> **Create pull request**.
Let your teammate review it, then **Merge pull request**.

```bash
# 6. after the merge, update your local main
git checkout main
git pull origin main
git branch -d feature/setup-design-system
```

Next week repeat from step 1 with the next branch name.

## Commit message style

`type: short description`, where type is one of `feat`, `fix`, `docs`, `test`, `chore`, `refactor`.

## Handy commands

| Need | Command |
|------|---------|
| See what changed | `git status`, `git diff` |
| See history | `git log --oneline --graph` |
| Undo changes to a file (not committed) | `git restore <file>` |
| Unstage a file | `git restore --staged <file>` |
| Fix the last commit message | `git commit --amend -m "new message"` |
| Which branch am I on? | `git branch` |

## If something goes wrong

- **"rejected - non-fast-forward"**: someone pushed first. Run `git pull --rebase origin <branch>`, then push again.
- **Merge conflict**: open the marked files, keep the right lines, remove the `<<<<<<<`/`=======`/`>>>>>>>` markers,
  then `git add <file>` and `git commit` (or `git rebase --continue`).
- **Committed on `main` by mistake (not pushed)**: `git branch feature/x` then `git reset --hard origin/main`
  and `git checkout feature/x`.
- Never commit `google-services.json`, `.env`, keystores - they are in `.gitignore`.
