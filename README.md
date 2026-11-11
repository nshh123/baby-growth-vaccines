# BabyCare EPI — Baby Growth & Vaccines (Rwanda Health & Wellbeing)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Figma](https://img.shields.io/badge/Figma-Design_Prototype-F24E1E?logo=figma)](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y)
[![License](https://img.shields.io/badge/License-Academic-green.svg)]()

> **Capstone Project 14: Baby Growth & Vaccines**  
> Mobile Programming Course — Health & Wellbeing Track  
> **Author / Student:** Sam Nshuti (`nshh123` / `nshutisam61@gmail.com`)  
> **Figma Design Canvas:** [Baby Growth & Vaccines in Figma](https://www.figma.com/design/tejPGJ2CQIf2SaBf31xX0y)  
> **FigJam User Flow & Architecture:** [FigJam Flow Diagram](https://www.figma.com/board/QlZ2xsOIZI4xsG9gx2mvzV)

---

## 1. Project Overview & Clinical Context

In Rwanda, the **Ministry of Health Expanded Programme on Immunization (EPI)** establishes scheduled vaccinations from birth through 15 months to protect infants from preventable diseases including Tuberculosis, Polio, Pertussis, Rotavirus, Pneumonia, Measles, and Rubella. 

**BabyCare EPI** provides parents and healthcare workers with a digital child health booklet that:
1. **Computes vaccine schedules dynamically** based on the child's exact date of birth.
2. **Flags upcoming and overdue doses** with color-coded status badges (`Done`, `Due Soon`, `Overdue`, `Pending`).
3. **Plots growth measurements** (weight & height) against **WHO Growth Standard percentile curves** (P3, P50 Median, and P97).
4. **Supports shared caregiver access** using unique family share codes (`BABY-9824`) and QR scanning so both parents stay synchronized.
5. **Tracks developmental milestones** and exports an **official printable Clinic Health Summary PDF** for pediatric checkups.

---

## 2. Core Features & Screen Architecture

The mobile application faithfully implements the 8 screens designed and verified in Figma:

| Screen | Description | Features Implemented |
|---|---|---|
| **01. Authentication** | Parent & Caregiver Login / Registration | Form validation, password visibility toggle, quick demo mode switch. |
| **02. Child Profile** | Add / Edit Infant Demographics | Name, gender, DOB picker, birth weight/height, blood group, allergies, age calculator. |
| **03. Dashboard** | Central Health Status & Quick Actions | Hero child card, upcoming vaccine alert banner, latest growth metrics, 5-tab navigation. |
| **04. Vaccine Schedule** | Rwandan EPI Immunization Matrix | Filter chips (`All`, `Done`, `Due`, `Late`), age categorization, "Mark Given" modal, Custom vaccine adder. |
| **05. Growth Tracker** | WHO Standard Growth Curves (`fl_chart`) | P3/P50/P97 curves vs actual logs, delta comparisons (+0.9 kg gain), checkup history, delete entries. |
| **06. Co-Parent Sharing** | Shared Family Access & Sync | Unique family sync code, QR code display, caregiver permission management (Owner/Editor). |
| **07. Milestones & Export** | Developmental Stages & Clinic PDF | Motor/cognitive checklist, progression bar, printable Ministry of Health PDF summary. |
| **08. UI States & Feedback** | Resilient UX Components | Shimmer skeleton loading cards, offline/error retry cards, empty states with call-to-actions. |

---

## 3. Technology Stack & Architecture

- **Framework:** Flutter 3 with Material 3 theming.
- **State Management:** `provider` (MultiProvider architecture):
  - `AuthProvider`: Session management and caregiver credentials.
  - `ChildProvider`: Active child profile selection, sibling management, and age derivation.
  - `VaccineProvider`: Rwanda EPI matrix logic, dynamic status calculation, custom doses.
  - `GrowthProvider`: Weight/height time-series logging and delta tracking.
  - `MilestoneProvider`: Developmental milestones checklist and progress metrics.
  - `CaregiverProvider`: Multi-user family sync codes and role permissions.
- **Persistence:** Resilient `shared_preferences` storage with initial realistic seed data (`MockDataSeed`) so the app runs smoothly offline and during academic evaluation.
- **Interactive Visualizations:** `fl_chart` with Bézier interpolation and multi-curve WHO standard overlays.
- **Document Generation:** `pdf` and `printing` generating official Ministry of Health EPI clinic certificates.
- **Typography & Theming:** `google_fonts` (Inter) with custom Rwandan health medical palette.

---

## 4. Rwandan EPI Immunization Schedule Reference

| Age Due | Vaccines Administered | Disease Target | Route |
|---|---|---|---|
| **At Birth** | BCG, OPV 0 | Tuberculosis, Polio | Intradermal / Oral drops |
| **6 Weeks** | Pentavalent 1, Rotavirus 1, PCV 1, OPV 1 | DTP-HepB-Hib, Rotaviral Diarrhea, Pneumonia, Polio | IM / Oral |
| **10 Weeks** | Pentavalent 2, Rotavirus 2, PCV 2 | DTP-HepB-Hib, Rotavirus, Pneumonia | IM / Oral |
| **14 Weeks** | Pentavalent 3, PCV 3, IPV | DTP-HepB-Hib, Pneumonia, Polio | IM (Inactivated Polio) |
| **9 Months** | Measles-Rubella 1, Yellow Fever | Measles, Rubella, Yellow Fever | Subcutaneous |
| **15 Months** | Measles-Rubella 2 (MR 2 Booster) | Measles & Rubella Booster | Subcutaneous |

---

## 5. Verification Screenshots

*(Screenshots captured from Samsung Galaxy A05 / Android Emulator)*

| 01. Authentication | 02. Child Profile | 03. Dashboard |
|:---:|:---:|:---:|
| ![Auth](screenshots/01_auth.png) | ![Profile](screenshots/02_profile.png) | ![Dashboard](screenshots/03_dashboard.png) |

| 04. Vaccine Schedule | 05. WHO Growth Curves | 06. Co-Parent Sharing |
|:---:|:---:|:---:|
| ![Vaccines](screenshots/04_vaccines.png) | ![Growth](screenshots/05_growth.png) | ![Sharing](screenshots/06_sharing.png) |

| 07. Milestones & PDF Export | 08. Printable Clinic PDF |
|:---:|:---:|
| ![Milestones](screenshots/07_milestones.png) | ![PDF Preview](screenshots/08_clinic_pdf.png) |

---

## 6. How to Run Locally

### Prerequisites
- Flutter SDK (stable channel, >= 3.13)
- Android Studio with Android SDK and NDK installed
- Physical Android phone (e.g. Samsung Galaxy A05 `SM A055F`) with USB Debugging enabled, or an Android emulator.

### Steps
1. Clone the repository:
   ```bash
   git clone https://github.com/nshh123/baby-growth-vaccines.git
   cd "baby-growth-vaccines"
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run code analysis & unit/widget tests:
   ```bash
   flutter analyze
   flutter test
   ```

4. Launch the application on your device:
   ```bash
   flutter run
   ```

---

## 7. Division of Responsibilities & Git Progression
- Scaffolding & Architecture: Flutter Material 3 modular structure.
- Coding & Quality Standards: Avoided deprecated APIs (`Color.withValues(...)`), resilient fallback storage.
- Git Commits: Multi-step clean commit progression reflecting iterative development.
