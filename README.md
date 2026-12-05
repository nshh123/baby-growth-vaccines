# BabyCare EPI — Baby Growth & Vaccines Tracker

A shared digital child health booklet built with Flutter for Rwandan parents and caregivers to track the national EPI vaccine schedule, WHO percentile growth curves, and developmental milestones live across devices.

> Smart. Offline-Resilient. Co-Parent Synced. Built with Flutter, Firebase Auth, Cloud Firestore & Provider.

<p align="center">
  <a href="https://flutter.dev"><img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" /></a>
  <a href="https://dart.dev"><img alt="Dart" src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" /></a>
  <a href="https://pub.dev/packages/provider"><img alt="Provider" src="https://img.shields.io/badge/Provider-6.x-0D9488?style=for-the-badge" /></a>
  <a href="https://firebase.google.com/"><img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth_%26_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" /></a>
  <a href="https://pub.dev/packages/fl_chart"><img alt="FL Chart" src="https://img.shields.io/badge/FL_Chart-WHO_Curves-10B981?style=for-the-badge" /></a>
  <a href="https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y"><img alt="Figma" src="https://img.shields.io/badge/Figma-Design-F24E1E?style=for-the-badge&logo=figma&logoColor=white" /></a>
</p>

<p align="center">
  <a href="#-highlights">Highlights</a> ·
  <a href="#-babycare-epi-video-demo">Demo</a> ·
  <a href="#-download-for-android">Download</a> ·
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-how-its-built">How It's Built</a> ·
  <a href="#-run-it-yourself">Run It Yourself</a> ·
  <a href="#-author">Author</a>
</p>

---

## 🚀 Highlights

- **Firebase Authentication & Sessions**: Secure email/password Sign In and Registration with persistent caregiver sessions (`sam@gmail.com` & `keza@gmail.com` co-parent demo family included).
- **Dynamic Rwandan EPI Schedule**: Automatically computes target dates from your child's birth date across **At Birth, 6 Weeks, 10 Weeks, 14 Weeks, 9 Months, and 15 Months** with live `Done`, `Due Soon`, `Overdue`, and `Pending` badges.
- **Custom Doses & Clinic Logging**: Record clinic name, vaccine lot/batch number, administration date, and clinical notes—or add supplemental custom vaccines.
- **WHO Percentile Growth Curves**: Interactive weight (`kg`) and height (`cm`) checkup charts plotted live against **WHO P3, P50 Median, and P97** reference curves (`fl_chart`), with delta gain metrics and undoable delete.
- **Co-Parent Cloud Sync (`BABY-9824`)**: Link a second parent or pediatrician via unique family Share Code or invite dialog, secured by `firestore.rules`.
- **Cloudinary Baby Photo Upload**: Attach and sync a baby profile photo from camera or gallery via HTTP multipart uploads.
- **Developmental Milestones & Clinic Summary PDF**: Track age-grouped milestones (`2m`, `4m`, `6m`, `9m`) and export an official printable **Republic of Rwanda MoH EPI Clinic Summary PDF**.

---

<div align="center">

## 🎬 BabyCare EPI Video Demo

### 🌟 Experience Connected Child Health Tracking

<a href="https://www.youtube.com/watch?v=8q0Rn7LsYMA">
  <img src="poster.png" alt="Watch BabyCare EPI Demo Video" width="100%" />
</a>

<br>

<a href="https://youtu.be/8q0Rn7LsYMA">
  <img src="https://img.shields.io/badge/▶%20Watch%20Demo%20on%20YouTube-FF0000?style=for-the-badge&logo=youtube&logoColor=white&labelColor=CC0000" alt="Watch Demo on YouTube" />
</a>

<p><em>2:26 walkthrough: Firebase Sign In → Dashboard → Rwandan EPI Vaccines → WHO Growth Curves → Milestones & Clinic PDF → Co-Parent Sync.</em></p>

</div>

---

<div align="center">

## 📱 Download for Android

<table>
  <tr>
    <td align="center" width="50%">
      <h4>📸 Scan QR Code</h4>
      <img src="screenshots/download_qr.png" width="165" alt="Scan QR code to download BabyCare EPI APK" />
      <p><sub>Scan to download the APK instantly on Android</sub></p>
    </td>
    <td align="center" width="50%">
      <h4>⬇️ Direct APK Download</h4>
      <br />
      <a href="https://github.com/nshh123/baby-growth-vaccines/releases/latest/download/app-arm64-v8a-release.apk">
        <img src="https://img.shields.io/badge/Download_APK_v1.0.0-0D9488?style=for-the-badge&logo=android&logoColor=white" alt="Download BabyCare EPI APK" />
      </a>
      <br /><br />
      <p><b>20.6 MB · Release APK (<code>app-arm64-v8a-release.apk</code>)</b></p>
      <p><sub>Android 6.0+ · Signed release build · <a href="https://github.com/nshh123/baby-growth-vaccines/releases/latest">Release notes</a></sub></p>
    </td>
  </tr>
</table>

</div>

---

## 📸 Screenshots

<div align="center">

### 🩺 Core Health & Immunization Tracking

<table>
  <tr>
    <td align="center" width="25%">
      <b>🏠 Dashboard</b><br /><br />
      <img src="screenshots/home.png" width="190" alt="Dashboard Home Screen" /><br />
      <sub>Child summary, upcoming dose alert & quick stats</sub>
    </td>
    <td align="center" width="25%">
      <b>💉 EPI Vaccines</b><br /><br />
      <img src="screenshots/vaccines.png" width="190" alt="Rwanda EPI Vaccine Schedule" /><br />
      <sub>Filterable EPI doses with dynamic status badges</sub>
    </td>
    <td align="center" width="25%">
      <b>📈 WHO Growth Curves</b><br /><br />
      <img src="screenshots/growth.png" width="190" alt="WHO Percentile Growth Curves" /><br />
      <sub>Weight/height plotted on P3–P50–P97 curves</sub>
    </td>
    <td align="center" width="25%">
      <b>⭐ Milestones</b><br /><br />
      <img src="screenshots/milestones.png" width="190" alt="Developmental Milestones Screen" /><br />
      <sub>Age-based progress tracker & PDF shortcut</sub>
    </td>
  </tr>
</table>

### 🔐 Auth, Co-Parent Sync & Clinic Export

<table>
  <tr>
    <td align="center" width="33%">
      <b>🔐 Firebase Auth</b><br /><br />
      <img src="screenshots/login.png" width="205" alt="Firebase Auth Login Screen" /><br />
      <sub>Validated Sign In & caregiver registration</sub>
    </td>
    <td align="center" width="33%">
      <b>👨‍👩‍👦 Co-Parent Sharing</b><br /><br />
      <img src="screenshots/sharing.png" width="205" alt="Co-Parent Family Sync Screen" /><br />
      <sub>Family sync code & caregiver role access</sub>
    </td>
    <td align="center" width="33%">
      <b>📄 Clinic Summary PDF</b><br /><br />
      <img src="screenshots/clinic_pdf.png" width="205" alt="Printable MoH Clinic Summary PDF" /><br />
      <sub>Official printable MoH immunization report</sub>
    </td>
  </tr>
</table>

</div>

---

## 🧩 How It's Built

BabyCare EPI uses a clean **4-layer reactive architecture** powered by `Provider` (`ChangeNotifier`), Firebase Authentication, and Cloud Firestore so UI widgets stay purely declarative while computed metrics (`doneVaccinesCount`, `nextUpcomingVaccine`, `weightDelta`, `heightDelta`) stay strictly synchronized.

### Architecture Layers

| Layer | Responsibility | Implementation |
|-------|----------------|----------------|
| **Models** | Immutable domain entities & Firestore serialization | `ChildProfile`, `VaccineDose`, `GrowthRecord`, `MilestoneItem`, `CaregiverMember` |
| **Repositories** | Auth, Cloud Firestore & Cloudinary API access | `AuthRepository`, `BabyRepository`, `PhotoRepository` |
| **State** | Single-source-of-truth reactive brain (`ChangeNotifier`) | `BabyState` (`context.watch<BabyState>()` / `context.read<BabyState>()`) |
| **Screens** | Material 3 UI, charts & modal flows | `AuthGate`, `LoginScreen`, `HomeShell`, `DashboardScreen`, `ChildProfileScreen`, `VaccineScheduleScreen`, `GrowthTrackerScreen`, `MilestonesScreen`, `FamilySharingScreen` |
| **Core** | Theme palette, Rwanda EPI & WHO standards, PDF export | `AppColors`, `AppTheme`, `RwandaEpiSchedule`, `WhoGrowthStandards`, `ClinicPdfGenerator` |

### 🔄 Data Flow

<div align="center">

```mermaid
flowchart TB
    User["Mother / Co-Parent"] --> UI["Flutter UI Layer (Screens)"]

    UI -->|watches| P["Provider State Layer"]
    P -->|notifies| UI

    subgraph StateLayer ["State Management"]
        direction TB
        AG["AuthGate Stream"]
        BS["BabyState (ChangeNotifier)"]
        CG["Computed Getters (EPI / WHO / Deltas)"]
    end

    P --> StateLayer

    subgraph RepoLayer ["Repositories Layer"]
        direction TB
        AR["AuthRepository"]
        BR["BabyRepository"]
        PR["PhotoRepository"]
    end

    StateLayer --> RepoLayer

    subgraph StorageLayer ["Cloud & Local Persistence"]
        direction LR
        FBA[("Firebase Auth")]
        CFS[("Cloud Firestore + Rules")]
        CLD[("Cloudinary CDN")]
        SP[("SharedPreferences Cache")]
    end

    RepoLayer --> StorageLayer

    subgraph CoreLayer ["Clinical Standards & Export"]
        direction TB
        EPI["Rwanda EPI Schedule"]
        WHO["WHO Growth Curves"]
        PDF["MoH Clinic PDF Generator"]
    end

    UI --> CoreLayer

    classDef userStyle fill:#0F766E,stroke:#2DD4BF,stroke-width:3px,color:#fff
    classDef uiStyle fill:#EA580C,stroke:#FDBA74,stroke-width:2px,color:#fff
    classDef stateStyle fill:#2196F3,stroke:#64B5F6,stroke-width:2px,color:#fff
    classDef repoStyle fill:#10B981,stroke:#6EE7B7,stroke-width:2px,color:#fff
    classDef storageStyle fill:#8B5CF6,stroke:#C4B5FD,stroke-width:2px,color:#fff
    classDef coreStyle fill:#F59E0B,stroke:#FDE68A,stroke-width:2px,color:#fff
    classDef nodeStyle fill:#134E4A,stroke:#2DD4BF,stroke-width:1.5px,color:#fff

    class User userStyle
    class UI uiStyle
    class P,StateLayer stateStyle
    class RepoLayer repoStyle
    class StorageLayer storageStyle
    class CoreLayer coreStyle
    class AG,BS,CG,AR,BR,PR,FBA,CFS,CLD,SP,EPI,WHO,PDF nodeStyle
```

</div>

### Tech Stack

| Category | Tools |
|----------|-------|
| **Framework** | Flutter 3.x (Material 3) & Dart |
| **State Management** | Provider (`provider`) |
| **Authentication & Database** | Firebase Auth (`firebase_auth`), Cloud Firestore (`cloud_firestore`), `firestore.rules` |
| **Offline Resilience** | `shared_preferences` JSON persistence + instant demo family seed |
| **Charts & PDF Export** | `fl_chart`, `pdf`, `printing`, `intl` |
| **Media & Typography** | `image_picker`, `http` (Cloudinary multipart upload), `google_fonts` |
| **Design Prototype** | [Figma Mobile Prototype](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y) · [FigJam User Flow](https://www.figma.com/board/QlZ2xsOIZI4xsG9gx2mvzV) |

### Folder Structure

```text
lib/
├── main.dart                         # Firebase initialization & root MaterialApp
├── core/
│   ├── constants/
│   │   ├── rwanda_epi_schedule.dart  # Official Birth–15m EPI vaccine definitions
│   │   └── who_growth_standards.dart # WHO P3 / P50 / P97 weight & height curves
│   ├── theme/
│   │   ├── app_colors.dart           # Teal & medical semantic status palette
│   │   └── app_theme.dart            # Material 3 ThemeData & typography
│   └── utils/
│       └── pdf_generator.dart        # Rwanda MoH Clinic Summary PDF builder
├── models/
│   ├── caregiver_member.dart
│   ├── child_profile.dart
│   ├── growth_record.dart
│   ├── milestone_item.dart
│   └── vaccine_dose.dart
├── repositories/
│   ├── auth_repository.dart          # Firebase Auth + co-parent demo login support
│   ├── baby_repository.dart          # Firestore children/{childId} + subcollections
│   └── photo_repository.dart         # Cloudinary HTTP multipart photo uploader
├── state/
│   └── baby_state.dart               # Single-source-of-truth ChangeNotifier brain
└── screens/
    ├── auth_gate.dart                # Reactive auth stream router
    ├── login_screen.dart             # Sign In & Registration screen
    ├── home_shell.dart               # 5-tab navigation shell & onboarding
    ├── dashboard_screen.dart         # Hero child card, alerts & quick metrics
    ├── child_profile_screen.dart     # Child demographics & photo upload form
    ├── vaccine_schedule_screen.dart  # EPI schedule, filters & Mark Given flow
    ├── growth_tracker_screen.dart    # Interactive WHO curves & checkup history
    ├── milestones_screen.dart        # Developmental checklist & PDF export
    └── family_sharing_screen.dart    # Share code & connected caregivers
```

---

## 🔧 Run It Yourself

### Prerequisites
- Flutter SDK (`>= 3.0.0`, stable channel) & Android Studio / VS Code
- A connected Android phone (`SM A055F` or similar) or Android Emulator

### Setup & Run

```bash
# 1. Clone the repository
git clone https://github.com/nshh123/baby-growth-vaccines.git
cd baby-growth-vaccines

# 2. Install packages
flutter pub get

# 3. Verify static analysis & tests
flutter analyze
flutter test

# 4. Run on a connected phone or emulator
flutter run

# 5. Build the release APK
flutter build apk --release --split-per-abi
```

### Firebase & Cloudinary Setup
1. Create a project in [Firebase Console](https://console.firebase.google.com), enable **Email/Password Authentication** and **Cloud Firestore**.
2. Place your `google-services.json` in `android/app/` and deploy `firestore.rules`.
3. Add your Cloudinary `cloudName` and unsigned `uploadPreset` in `lib/repositories/photo_repository.dart`.

---

## 👤 Author

- **Full Name:** Musoni Nshuti Sam
- **Student ID:** `28857`
- **Course:** Mobile Programming — AUCA Innovation Center (Capstone Project 14)
- **GitHub:** [@nshh123](https://github.com/nshh123)

<div align="center">

**"Every dose tracked on time, every milestone celebrated together."**

</div>
