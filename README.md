# neobrutalism

`neobrutalism` is a Flutter mobile app for field operations workflows.  
It implements role-based request handling for Party and Employee users with a clean Neo-Brutalist visual system, mock business logic, and provider-driven state updates.

## Run Locally

1. Clone the repository
   ```bash
   git clone <your-repo-link>
   cd neobrutalism
   ```
2. Install packages
   ```bash
   flutter pub get
   ```
3. Run the app
   ```bash
   flutter run
   ```

## Overview

The app simulates a real operational flow:

- Party users create pickup requests with schedule and notes.
- Employee users monitor incoming requests, accept jobs, complete tasks with photo proof, and handle payment collection.
- Billing records update from request completion and can be shared as formatted receipt text.

## Features

- **Role-based authentication** with mock credentials and route-based navigation
- **Party workflow** for request creation and personal request history
- **Employee dashboard** with filterable request list (All/Pending/In Progress/Completed)
- **Request lifecycle actions** (accept, complete with camera/gallery image)
- **Billing module** for payment capture, status updates, and share action
- **Profile section** with gallery image upload and save behavior

## UI and Design

The project uses a professional Neo-Brutalist style:

- solid high-contrast surfaces
- bold borders and structured spacing
- hard shadow hierarchy
- no glassmorphism, no liquid blur layers
- consistent bottom navigation and interaction states

## Tech Stack

- Flutter (Material 3)
- Provider (`ChangeNotifier`) for state management
- Google Fonts (`Syne`, `Inter`)
- `image_picker` for image input
- `intl` for date/time formatting
- `share_plus` for receipt sharing

## State Management Approach

State is separated by responsibility:

- `AuthProvider`: login, user session, saved profile photo path
- `TaskProvider`: requests, status transitions, bills, and payment updates
- `UiStateProvider`: UI-only state (tab index, filters, selected role, picker values, profile draft image)

This keeps business state and UI state explicit, testable, and easier to evolve.

## Project Structure

```text
lib/
├── models/          # app entities and enums
├── providers/       # auth/task/ui state providers
├── screens/         # all primary user flows
├── utils/           # helper utilities
├── widgets/         # reusable neo-brutalist UI widgets
└── main.dart        # app entry and provider wiring
```


## Demo Credentials

- Employee: `emp1` / `1234`
- Party: `party1` / `1234`

## Notes

- Data is currently mock/in-memory (no backend integration).
- Intended for portfolio/demo and product flow validation.
