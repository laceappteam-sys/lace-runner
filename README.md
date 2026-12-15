# Lace runner

Public repo that holds ONLY deploy workflows (no app code). The private source repo stays private; this repo reads it with a
read-only token and, for write jobs, pauses on the GitHub Environment `production` until the owner approves.
Why public: unlimited free Actions minutes and no secrets in the source repo's fork surface. Lives at
`laceappteam-sys/lace-runner`; source repo `FlavioApric/connect-organize-do`, shared with `laceappteam-sys` (docs/DECISIONI.md D16/D17).

| Workflow | Writes? | What it does |
|---|---|---|
| hotfix-verify | no | lint, typecheck, build, unit tests; says OTA vs store build (`tests/launch/ota-compat.test.mjs`) |
| ship-web | yes (approval) | verify, merge the PR on the source repo, wait for the OTA manifest |
| ship-migration | yes (approval) | apply one migration file via the Supabase Management API (dry-run default, destructive guard) |
| deploy-functions | yes (approval) | deploy listed edge functions |
| verify-ota | no | checks `/ota/manifest.json` reaches a commit |
| check-tokens | no | reports what each token can do (never the token) |
| ios-build | yes (approval) | TestFlight build with fastlane |
| e2e-verify | no | Playwright E2E on a ref, local Supabase on the runner (nothing uploaded) |
| maestro-verify | no | debug APK + Maestro flows on an Android 34 emulator, local Supabase (nothing uploaded) |

Setup: `gh auth login`, then `./setup.ps1` and `./setup-environment.ps1` (see `docs/MANUAL_STEPS.md`). All runs are manual
(`workflow_dispatch`); there are no schedules and no PR triggers. Operating guide: `docs/RUNNER_E_HOTFIX.md`.
