# GitHub Setup Guide

## Initializing Git Repository

Follow these steps to set up this project on GitHub:

### 1. Initialize Git Repository

```bash
cd /home/aida/johnrey_dir/Porfolio/AWSProject
git init
```

### 2. Add All Files

```bash
git add .
```

### 3. Create Initial Commit

```bash
git commit -m "Initial commit: AWS Project portfolio documentation and simplified application"
```

### 4. Create Repository on GitHub

1. Go to [GitHub](https://github.com)
2. Click "New repository"
3. Repository name: `aws-cloud-project` (or your preferred name)
4. Description: "AWS EC2 Infrastructure Project - Portfolio showcase demonstrating cloud architecture, DevOps practices, and scalable application deployment"
5. Choose Public or Private
6. **DO NOT** initialize with README, .gitignore, or license (we already have these)
7. Click "Create repository"

### 5. Connect Local Repository to GitHub

```bash
# Add remote (replace YOUR_USERNAME and REPO_NAME)
git remote add origin https://github.com/YOUR_USERNAME/REPO_NAME.git

# Or using SSH (if you have SSH keys set up)
# git remote add origin git@github.com:YOUR_USERNAME/REPO_NAME.git
```

### 6. Push to GitHub

```bash
# Rename branch to main (if needed)
git branch -M main

# Push to GitHub
git push -u origin main
```

## Updating Repository

After making changes:

```bash
git add .
git commit -m "Description of changes"
git push
```

## Repository Settings to Configure

### 1. Add Topics/Tags

Go to repository Settings → Topics, add:
- `aws`
- `ec2`
- `devops`
- `cloud-infrastructure`
- `portfolio`
- `infrastructure-as-code`
- `deployment-automation`

### 2. Add Description

Update repository description:
```
AWS Cloud Infrastructure Project - Complete documentation and simplified rebuild of EC2-deployed application. Demonstrates AWS architecture, DevOps practices, automated deployment, and production-ready code structure.
```

### 3. Enable GitHub Pages (Optional)

If you want to host documentation:
1. Go to Settings → Pages
2. Source: Deploy from a branch
3. Branch: `main` / `docs` folder
4. Save

### 4. Add README Badges (Optional)

Add to top of README.md:

```markdown
![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
```

## Making It Look Professional

### 1. Add Screenshots

Create a `screenshots/` folder and add:
- AWS Console screenshots (architecture)
- Application running screenshots
- Deployment process screenshots

### 2. Update README

- Add your name and contact info
- Add links to live demo (if available)
- Add architecture diagrams
- Add screenshots

### 3. Add Contributing Guidelines

Create `CONTRIBUTING.md` if you want others to contribute.

### 4. Add Issue Templates

Create `.github/ISSUE_TEMPLATE/` for bug reports and feature requests.

## Example Git Commands

```bash
# Check status
git status

# View changes
git diff

# View commit history
git log --oneline

# Create new branch
git checkout -b feature/new-feature

# Merge branch
git checkout main
git merge feature/new-feature
```

## Troubleshooting

### If you get authentication errors:

```bash
# Use personal access token instead of password
# Or set up SSH keys:
ssh-keygen -t ed25519 -C "your_email@example.com"
# Then add to GitHub: Settings → SSH and GPG keys
```

### If you need to update remote URL:

```bash
git remote set-url origin https://github.com/YOUR_USERNAME/REPO_NAME.git
```

## Next Steps

1. ✅ Initialize git repository
2. ✅ Create GitHub repository
3. ✅ Push code to GitHub
4. ✅ Add repository description and topics
5. ✅ Update README with your information
6. ✅ Add screenshots (optional)
7. ✅ Share your portfolio!

---

**Tip**: Make sure to update the README.md with your actual:
- Name
- GitHub username
- LinkedIn profile
- Project-specific details

