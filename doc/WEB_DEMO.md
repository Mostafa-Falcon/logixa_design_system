# Interactive Web Showcase Deployment Guide

> Learn how to build and host the `logixa_design_system` interactive demo on **GitHub Pages** or **Vercel** as a Flutter Web application.

## 1. Building Flutter Web Demo Locally

Run these commands from the package root:

```bash
cd example
flutter pub get
flutter build web --release --base-href "/"
```

The compiled single-page web app will be located in `example/build/web/`.

---

## 2. Deploying to Vercel

1. Push your repository to GitHub or GitLab.
2. In the **Vercel Dashboard**, click **New Project** and import the repository.
3. Configure the project settings:
   - **Root Directory**: `packages/logixa_design_system/example`
   - **Build Command**: `flutter build web --release`
   - **Output Directory**: `build/web`
4. Deploy! Vercel will build and assign a custom domain URL (e.g. `logixa-design-system.vercel.app`).

---

## 3. Deploying to GitHub Pages (Automated Workflow)

Create `.github/workflows/deploy_web_demo.yml` in your repository:

```yaml
name: Deploy Web Demo to GitHub Pages

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
      - name: Build Web
        run: |
          cd packages/logixa_design_system/example
          flutter pub get
          flutter build web --release --base-href "/${{ github.event.repository.name }}/"
      - name: Deploy to GitHub Pages
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./packages/logixa_design_system/example/build/web
```
