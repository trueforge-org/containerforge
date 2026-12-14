**Description**
Add a new `gaps` container image. Gaps is a Java app that finds missing media in a Plex/TMDb library, packaged from the upstream GitHub release `GapsAsJar-0.10.4.zip` (MIT). It runs on the `ghcr.io/trueforge-org/java17` base, listens on port 8484, and keeps its state in `/config`.

Fixes #

**⚙️ Type of change**

- [x] 🧰 New container/image
- [ ] 🛠️ Update existing container/image
- [ ] 🐛 Bugfix (Dockerfile, scripts, chart values)
- [ ] 🔃 Refactor (no functional change)
- [ ] ⚠️ Breaking change (image tag, chart API change)

**🧪 How Has This Been Tested?**

- [ ] ✅ Built container locally
- [ ] ✅ Ran container tests (unit/integration)
- [ ] ✅ Verified image in staging environment
- [ ] ✅ Checked container logs for errors

**📃 Notes**
🤖 This PR is AI generated.

The build downloads the `GapsAsJar-0.10.4.zip` release asset at build time; the SHA256 is pinned via `GAPS_SHA256` (no upstream checksum published yet — computed and pinned manually). Upstream profile names for `ENABLE_SSL`/`ENABLE_LOGIN` were not verified; the default `no-ssl-no-login` profile is what CI tests. The http probe path `/` and read-only-rootfs run were not verified locally.

**✔️ Checklist:**

- [x] ⚖️ Changes follow the style guidelines of this project
- [x] 👀 Self-review completed
- [x] ✍️ Dockerfile and scripts are clear and accurate
- [x] 🔗 Internal references (base images) are correct
- [ ] 🧪 Test instructions included
- [x] 🏷️ The PR title follows the convention:
  - `feat(page):`
  - `fix(content):`
  - `docs(site):`
  - `chore(site):`
