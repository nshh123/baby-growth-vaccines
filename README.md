![BabyCare EPI Poster](poster.png)

# BabyCare EPI

A shared digital child health booklet for Rwandan parents and caregivers to track their baby's EPI vaccine schedule, WHO growth curves, and developmental milestones live across phones.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Backend-Firebase_Auth_%26_Firestore-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![State Management](https://img.shields.io/badge/State-Provider-0D9488)](https://pub.dev/packages/provider)
[![Figma](https://img.shields.io/badge/Design-Figma_Prototype-F24E1E?logo=figma&logoColor=white)](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y)

[**Demo**](#demo) · [**Download**](#download) · [**Features**](#features) · [**Screenshots**](#screenshots) · [**How It's Built**](#how-its-built) · [**Run It Yourself**](#run-it-yourself) · [**Author**](#author)

---

## Demo

[![Watch the demo](screenshots/home.png)](https://www.youtube.com/watch?v=VIDEO_ID)

> 🎬 *Click the preview above to watch the full 2–4 minute walkthrough (Sign In & Registration → Rwandan EPI Vaccine Logging → WHO Percentile Growth Curves → Printable MoH Clinic PDF → Live Co-Parent Cloud Sync).*

## Download

| Direct Download Link | Scan to Download on Phone |
|:---:|:---:|
| [📱 **Download Latest APK (`v1.0.0`)**](https://github.com/nshh123/baby-growth-vaccines/releases/latest)<br>*(Android `arm64-v8a` Release APK)* | <img src="screenshots/download_qr.png" width="160" alt="Scan QR code to download BabyCare EPI APK" /> |

## Features

- **Accounts & Co-Parent Sync**
  - Sign up and log in with **Firebase Authentication**
  - Share a baby's profile between two parents using a unique family sync code (`BABY-9824`), protected by **Cloud Firestore** security rules (`firestore.rules`)
- **Rwandan EPI Vaccine Schedule**
  - Automatically computes target dates from birth date across **At Birth, 6 Weeks, 10 Weeks, 14 Weeks, 9 Months, and 15 Months**
  - Live status badges (`Done`, `Due Soon`, `Overdue`, `Pending`), quick status filter chips, clinic/lot recording, and custom vaccine support
- **WHO Percentile Growth Curves**
  - Log weight (`kg`) and height (`cm`) checkups with undo-safe deletion
  - Visualizes your child's growth trajectory against **WHO Standard curves** (`P3`, `P50 Median`, and `P97`)
- **Milestones, Photos & Clinic PDF**
  - Upload baby profile photos via **Cloudinary** (camera or gallery)
  - Track age-grouped developmental milestones (`2m`, `4m`, `6m`, `9m`) and export an official printable **Rwanda MoH EPI Clinic Summary PDF**

## Screenshots

| Dashboard | Login | EPI Vaccines |
|:---:|:---:|:---:|
| ![Dashboard](screenshots/home.png) | ![Login](screenshots/login.png) | ![EPI Vaccines](screenshots/vaccines.png) |

| WHO Growth Curves | Milestones | Co-Parent Sync |
|:---:|:---:|:---:|
| ![WHO Growth Curves](screenshots/growth.png) | ![Milestones](screenshots/milestones.png) | ![Co-Parent Sync](screenshots/sharing.png) |

| Printable Clinic Summary PDF |
|:---:|
| <img src="screenshots/clinic_pdf.png" width="260" alt="Clinic Summary PDF" /> |

## How It's Built

- **Frontend:** Flutter (Material 3) & Dart
- **State Management:** `provider` (`ChangeNotifier` single source of truth with computed getters)
- **Backend & Security:** Firebase Authentication, Cloud Firestore (`children/{childId}` + subcollections), and `firestore.rules`
- **Media, Charts & Export:** Cloudinary HTTP multipart uploads (`http` + `image_picker`), `fl_chart`, and `pdf` / `printing`
- **Design Prototype:** [Figma Mobile Screens](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y) · [FigJam Architecture & User Flow](https://www.figma.com/board/QlZ2xsOIZI4xsG9gx2mvzV)

### Folder Structure (4-Layer Architecture)
```text
lib/
├── main.dart                     # Firebase initialization & root MaterialApp
├── core/                         # Theme palette, Rwanda EPI & WHO constants, PDF builder
├── models/                       # Immutable domain models (ChildProfile, VaccineDose, GrowthRecord, ...)
├── repositories/                 # Backend talkers (AuthRepository, BabyRepository, PhotoRepository)
├── state/                        # Reactive Provider brain (BabyState)
└── screens/                      # UI screens (AuthGate, LoginScreen, HomeShell, Dashboard, ...)
```

## Run It Yourself

1. **Clone the repository and install packages:**
   ```bash
   git clone https://github.com/nshh123/baby-growth-vaccines.git
   cd baby_growth_vaccines
   flutter pub get
   ```
2. **Configure backend services:**
   - Place your Firebase `google-services.json` inside `android/app/` and deploy `firestore.rules`.
   - Set your unsigned Cloudinary preset in `lib/repositories/photo_repository.dart`.
3. **Run in debug mode or build the release APK:**
   ```bash
   flutter run
   flutter build apk --release --split-per-abi
   ```

## Author

- **Name:** Nshuti Sam
- **Student ID:** *(Add your AUCA Student ID here)*
- **GitHub:** [@nshh123](https://github.com/nshh123)
