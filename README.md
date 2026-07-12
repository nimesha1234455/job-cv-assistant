# 📄 Job & CV Assistant

An AI-powered Flutter app that helps you build a professional CV, generate cover letters, and prep for interviews — all in one place.

## ✨ Screenshots

| Login | Home |
|---|---|
| ![Login](screenshots/01_login.png) | ![Home](screenshots/02_home.png) |

| Personal Details (Step 1/7) | ATS Score & Review (Step 7/7) |
|---|---|
| ![Personal Details](screenshots/06_personal_details.png) | ![ATS Score](screenshots/05_ats_score.png) |

| AI Cover Letter | AI Interview Prep |
|---|---|
| ![Cover Letter](screenshots/04_cover_letter.png) | ![Interview Prep](screenshots/03_interview_prep.png) |

## 🚀 Features

- **🔐 Secure Login** — Email/password or Sign in with Google, powered by Firebase Auth.
- **🏠 Home Dashboard** — Quick access to Create CV, AI Cover Letter, and Interview Prep tools.
- **📝 7-Step CV Builder**
  1. Personal Details
  2. Links (LinkedIn / GitHub)
  3. Professional Summary
  4. Technical Skills
  5. Projects (structured cards + GitHub links)
  6. Experience & Education
  7. Certifications & Review
- **🤖 AI Polish** — Turn rough notes into professional, ATS-friendly wording for Summary, Projects, and Experience.
- **📊 ATS Score** — Real-time 0–100 score with tips on what to improve before applying.
- **👁️ Live Resume Preview** — See exactly how your CV looks as you fill it in.
- **📥 Download CV as PDF** — Clean, recruiter-ready PDF export.
- **✉️ AI Cover Letter Generator** — Generates a tailored cover letter from your CV data, downloadable as PDF.
- **🎤 AI Interview Prep** — AI-generated interview questions based on your actual CV (skills, experience, education).
- **☁️ Cloud Sync** — CV data saved to Firestore so you never lose your progress.

## 🛠️ Tech Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- AI service integration (cover letter, CV section polishing, interview questions)
- `pdf` + `printing` packages for PDF generation

## 📂 Project Structure

```
lib/
 ├─ cv_form_screen.dart     # 7-step CV builder UI
 ├─ ai_service.dart         # AI calls (polish, cover letter, interview prep)
 └─ services/
     └─ pdf_service.dart    # CV & Cover Letter PDF generation
screenshots/
 ├─ 01_login.png
 ├─ 02_home.png
 ├─ 03_interview_prep.png
 ├─ 04_cover_letter.png
 ├─ 05_ats_score.png
 └─ 06_personal_details.png
```

## 📦 Getting Started

```bash
flutter pub get
flutter run
```

Add these dependencies to `pubspec.yaml` if not already present:

```yaml
dependencies:
  firebase_core: ^latest
  firebase_auth: ^latest
  cloud_firestore: ^latest
  pdf: ^3.10.7
  printing: ^5.12.0
```
