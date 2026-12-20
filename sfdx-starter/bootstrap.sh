#!/usr/bin/env bash
# Creates the GitHub repo, stores the Salesforce login as a secret, pushes the project,
# and opens a demo pull request so you can watch the pipeline run.
set -euo pipefail
OWNER="vidhya-varadharajan"
REPO="lightningquickstart-sfdx"
ORG_URL="https://lightningquickstart-dev-ed.my.salesforce.com"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing $1. Install: $2"; exit 1; }; }
need git "https://git-scm.com"
need node "https://nodejs.org"
need gh "https://cli.github.com"
need sf "npm install --global @salesforce/cli"

gh auth status >/dev/null 2>&1 || gh auth login
read -rp "Repo visibility [public/private] (public lets the approval gate work on free plans) [public]: " VIS
VIS="${VIS:-public}"

echo "A browser window will open. Log in to your Salesforce dev org."
sf org login web --alias dev --instance-url "$ORG_URL" --set-default
AUTH_URL="$(sf org display --target-org dev --verbose --json | node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
  const r=JSON.parse(s).result;
  if(!r.sfdxAuthUrl){console.error("No auth URL returned");process.exit(1)}
  process.stdout.write(r.sfdxAuthUrl)})')"

[ -d .git ] || git init -b main
git add .
git commit -m "Initial SFDX project with CI/CD workflows [skip ci]" || true

if gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$OWNER/$REPO.git"
  git push -u origin main
else
  gh repo create "$OWNER/$REPO" "--$VIS" --source . --remote origin --push
fi

printf '%s' "$AUTH_URL" | gh secret set SF_DEV_AUTH_URL --repo "$OWNER/$REPO"

echo "Creating the dev-org approval environment..."
gh api -X PUT "repos/$OWNER/$REPO/environments/dev-org" \
  -F "reviewers[][type]=User" -F "reviewers[][id]=$(gh api user --jq .id)" >/dev/null 2>&1 \
  || echo "Could not add yourself as reviewer. Add one in Settings > Environments > dev-org."

echo "Opening a demo pull request..."
git checkout -b demo/hello-ci
sed -i.bak "s/+ name;/+ name + '!';/" force-app/main/default/classes/HelloCI.cls
rm -f force-app/main/default/classes/HelloCI.cls.bak
git commit -am "Demo: add exclamation to greeting"
git push -u origin demo/hello-ci
gh pr create --repo "$OWNER/$REPO" --base main --head demo/hello-ci \
  --title "Demo: change greeting" --body "Triggers the Validate pull request workflow."
git checkout main

echo
echo "Done. Watch the run: https://github.com/$OWNER/$REPO/actions"
echo "Then merge the PR and approve the deploy under the run's 'Review deployments' button."
