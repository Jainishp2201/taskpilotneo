# Taskpilot — Flutter Developer Assessment

This is a mini version of the Taskpilot field operations mobile app, built as part of the Flutter Developer test task.

## 🚀 How to Run the App

1.  **Clone the project:**
    ```bash
    git clone <your-repo-link>
    cd taskpilot
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Run the application:**
    ```bash
    flutter run
    ```

## 🏗 Tech Stack & Architecture

-   **Framework:** Flutter (Material 3)
-   **State Management:** `Provider` — Chosen for its simplicity and robustness in handling shared application state across screens.
-   **Typography:** Google Fonts (`Syne` for headings, `Inter` for body).
-   **Key Packages:**
    -   `provider`: Global state management.
    -   `image_picker`: Capturing/uploading parcel photos.
    -   `intl`: Date and time formatting.
    -   `share_plus`: Sharing bill information (Bonus Task).
    -   `google_fonts`: Custom typography integration.

## ✅ Completed Tasks

-   **[T-01] Login Screen:** Dual-role support (Employee/Party) with mock credentials and 1-second loading simulation.
-   **[T-02] Party — Create Request:** Service request form with date/time pickers and a list of own requests.
-   **[T-03] Employee — Request List:** Filterable list of all pending, accepted, and completed requests.
-   **[T-04] Employee — Complete with Photo:** Integrated camera/gallery support via `image_picker` to capture proof and mark requests as complete.
-   **[T-05] Bonus — Bill View:** Separate billing module with payment collection simulation and WhatsApp sharing functionality.

## 📁 Project Structure

```text
lib/
├── models/         # Data models and enums
├── providers/      # Provider classes for state management
├── screens/        # UI Pages/Screens
├── widgets/        # Reusable UI components
├── utils/          # Constants and Themes
└── main.dart       # Application entry point
```

## 🛠 Features Included

-   **Role-Based Navigation:** Automatically routes to Party or Employee dashboard on login.
-   **Real-time Updates:** Status updates (Accepting/Completing) reflect instantly across the 앱 using Provider listeners.
-   **Clean UI:** Modern Neo-Brutalist inspired aesthetic with custom status chips and cards.
-   **Filtering:** Functional filtering system for employees to sort requests by status.

---
**Built for the Taskpilot Junior Flutter Developer Interview.**
