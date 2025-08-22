# Quick Commands for Repository Setup

## Create GitHub Repository (choose one method):

### Method 1: GitHub CLI
```bash
gh repo create your-org/module-ec2 \
  --description "Enterprise AWS EC2 Terraform module with VPC discovery, security, and InfraWeave integration" \
  --public \
  --clone=false
```

### Method 2: Manual via GitHub Web Interface
1. Go to: https://github.com/organizations/your-org/repositories/new
2. Name: `module-ec2`
3. Description: `Enterprise AWS EC2 Terraform module with VPC discovery, security, and InfraWeave integration`
4. Public repository
5. Do NOT initialize with README
6. Click "Create repository"

## Push Code to GitHub

```bash
# Add remote repository
git remote add origin git@github.com:your-org/module-ec2.git

# Push code to main branch
git push -u origin main

# Create and push first release tag
git tag v1.0.0
git push origin v1.0.0
```

## Repository Configuration

### Required Secrets (Repository Settings > Secrets and variables > Actions):
- `AWS_ROLE_ARN`: ARN of the IAM role for OIDC authentication

### Recommended Repository Topics:
- terraform
- aws
- ec2
- infrastructure
- infraweave
- security
- compliance

### Branch Protection Rules (Settings > Branches):
- Protect `main` branch
- Require pull request reviews
- Require status checks to pass
- Require branches to be up to date

## Verify Setup

After pushing, check that:
1. ✅ Repository is created and code is visible
2. ✅ GitHub Actions workflows are available
3. ✅ README.md displays properly
4. ✅ CI/CD runs successfully on commits
5. ✅ Release workflow triggers on tags
