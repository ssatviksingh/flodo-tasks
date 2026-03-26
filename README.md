# Flodo Tasks

A premium dark-mode task management app built for the Flodo AI
take-home assignment.

## Track

Track B — Mobile Specialist  
Frontend: Flutter Web (Dart)  
Storage: SharedPreferences (local JSON persistence)

## Stretch Goal

Debounced Autocomplete Search with Text Highlighting

- 300ms debounce on search input
- Matching text highlighted in yellow inside task cards

## Setup Instructions

1. Install Flutter SDK (3.x or above)
2. Run: cd D:/Project/flodo_tasks
3. Run: flutter pub get
4. Run: flutter run -d chrome

## Features

- Full CRUD task management
- Task fields: Title, Description, Due Date, Status, Blocked By
- Blocked tasks shown with grey overlay and red lock icon badge
- Draft persistence across app restarts using SharedPreferences
- Search with 300ms debounce and yellow text highlighting
- Filter by status: All / To-Do / In Progress / Done
- 2-second simulated delay on create/update with loading state
- Save button disabled during loading to prevent double-tap
- Delete with Undo via SnackBar (3 second window)
- Smooth animations using flutter_animate

## Tech Stack

- Flutter Web
- Riverpod 2.x (state management, manual syntax)
- SharedPreferences (local storage)
- go_router (navigation)
- flutter_animate (animations)
- Google Fonts: Inter + Syne

## AI Usage Report

Tool: Blackbox AI (Minimax M2.5)

Most effective prompts:

- Specifying exact import paths in every prompt eliminated
  the most common compile errors
- Providing full class structure and field names gave
  significantly better output than describing behavior only
- Splitting work into small focused prompts per file
  worked better than asking for everything at once

Example where AI gave wrong output:

- AI consistently generated incorrect relative import paths
  (e.g. ../../../providers/ instead of ../providers/) across
  widget and screen files, causing path-not-found compile errors.
  Fixed by manually identifying the correct relative depth
  for each file and applying find-and-replace in VS Code.
