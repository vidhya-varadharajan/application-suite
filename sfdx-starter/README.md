# Salesforce DX project with GitHub Actions CI/CD

Org: https://lightningquickstart-dev-ed.my.salesforce.com
Repo it creates: https://github.com/vidhya-varadharajan/lightningquickstart-sfdx

## Run it
Install: Git, Node.js, GitHub CLI (gh), Salesforce CLI (`npm install --global @salesforce/cli`).
On Windows, run in Git Bash or WSL.

    ./bootstrap.sh

It will: log you in to Salesforce (browser), create the GitHub repo, save the Salesforce
login as the secret SF_DEV_AUTH_URL, create the dev-org approval environment, push main
(without running CI), and open a demo pull request.

## Then
1. Open the Actions tab and watch "Validate pull request" (dry-run deploy plus tests).
2. Merge the PR. "Deploy to dev org" starts and waits for your approval.
3. Approve it. In your org, Setup > Apex Classes now shows HelloCI.

## Later
- Bring in your own metadata: `sf project generate manifest --from-org dev --output-dir manifest`,
  trim manifest/package.xml, then `sf project retrieve start --manifest manifest/package.xml`.
- Protect main (Settings > Branches) and require the "Validate pull request" check.
- The auth URL holds a refresh token for your user. Treat it like a password and never commit it.
