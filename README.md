# BabyCare EPI

![BabyCare EPI](screenshots/home.png)

Track your baby's Rwandan EPI vaccine schedule, WHO percentile growth curves, and developmental milestones—shared live between co-parents on any phone you log in from.

## Download

| Direct Download Link | Scan to Download on Phone |
|:---:|:---:|
| [📱 **Download Latest APK**](https://github.com/nshh123/baby-growth-vaccines/releases/latest)<br>*(for Android phones)* | <img src="screenshots/download_qr.png" width="160" alt="Scan QR code to download BabyCare EPI APK" /> |

## Features
- Create a caregiver account and log in with secure **Firebase Authentication**
- Dynamic **Rwandan EPI vaccine schedule** (At Birth, 6w, 10w, 14w, 9m, 15m) computed from date of birth with `Done`, `Due Soon`, and `Overdue` status badges
- Log checkup weight & height plotted live against **WHO Growth Standard curves** (`P3`, `P50 Median`, `P97`)
- **Real-time Co-Parent Cloud Sync** via shared family code (`BABY-9824`) enforced by Cloud Firestore security rules
- Attach baby profile photos from camera or gallery via **Cloudinary**
- Track developmental milestones and export an official printable **Rwanda MoH Clinic Summary PDF**

## Screenshots
| Login | EPI Vaccines | WHO Growth Curves |
|:---:|:---:|:---:|
| ![Login](screenshots/login.png) | ![EPI Vaccines](screenshots/vaccines.png) | ![WHO Growth Curves](screenshots/growth.png) |

| Milestones | Co-Parent Sync | Clinic Summary PDF |
|:---:|:---:|:---:|
| ![Milestones](screenshots/milestones.png) | ![Co-Parent Sync](screenshots/sharing.png) | ![Clinic Summary PDF](screenshots/clinic_pdf.png) |

## Demo Video
> 🎬 **[Watch the Full App Walkthrough & Live Co-Parent Sync Demo](screenshots/demo.mp4)** *(or YouTube Unlisted link once uploaded)*

## How It's Built
- **Flutter** with **Provider** for clean reactive state management
- **Firebase Authentication** & **Cloud Firestore** for real-time multi-caregiver persistence (`firestore.rules`)
- **Cloudinary** for baby profile photo hosting with HTTP multipart uploads
- **fl_chart** & **pdf / printing** for interactive WHO growth curves and printable clinic certificates
- **Clean 4-Layer Architecture**:
  - `models/`: Immutable domain models (`ChildProfile`, `VaccineDose`, `GrowthRecord`, `MilestoneItem`, `CaregiverMember`)
  - `repositories/`: Backend services (`AuthRepository`, `BabyRepository`, `PhotoRepository`)
  - `state/`: Single source of truth state container (`BabyState`)
  - `screens/`: Reactive Material 3 interfaces (`AuthGate`, `LoginScreen`, `HomeShell`, `DashboardScreen`, `ChildProfileScreen`, `VaccineScheduleScreen`, `GrowthTrackerScreen`, `MilestonesScreen`, `FamilySharingScreen`)

## Design Prototype
- **Figma Mobile UI Screens:** [Baby Growth & Vaccines — Figma Design](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y)
- **FigJam User Flow & Architecture:** [FigJam Architecture Board](https://www.figma.com/board/QlZ2xsOIZI4xsG9gx2mvzV)

## Run It Yourself
1. Clone the repository: `git clone https://github.com/nshh123/baby-growth-vaccines.git`
2. Install dependencies: `flutter pub get`
3. Connect your Firebase project (`android/app/google-services.json`) and deploy `firestore.rules`
4. Configure your Cloudinary cloud name & unsigned upload preset in `lib/repositories/photo_repository.dart`
5. Run the app: `flutter run`

## Author
**nshh123**: [GitHub Profile](https://github.com/nshh123)
