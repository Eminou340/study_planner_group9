# My Study Planner — Phase 1

**Course:** Mobile App Development (Dart & Flutter)  
**Institution:** UNILAK  
**Group:** Group 9  

### Team Members (Registration Numbers):
- 26502/2024
- 26398/2024
- 27133/2024

---

### Phase 1: Static Screen
This phase implements the static user interface of the **My Study Planner** app 

#### App Screenshot:
### Phase 1
![Phase 1 Screenshot](phase1_screenshot.png)
### Phase 2
![Phase 2 Screenshot](phase_2.png)
### Phase 3
<<<<<<< HEAD
![Phase 3 Screenshot](phase_3-1.png)




---

### Phase 4
Added `AddGoalScreen` with `TextEditingControllers`, `Navigator.push`/`await`/`Navigator.pop`, input validation (`subject` non-empty and `hours > 0`), error feedback, and `dispose()` cleanup.

![Phase 4 Screenshot](phase_4.png)
<<<<<<< Updated upstream
=======
Added summary cards (`Total hours`, `Completed goals`, `Remaining goals`) 
![Phase 3 Screenshot](phase_3.png)
>>>>>>> 4434071eccae1e51e061eda31628c4f3e311b5db
=======

---

### Phase 5
Added SQLite persistence via `sqflite` and `path` in `lib/database_helper.dart` (`initDatabase`, `insertGoal`, `getGoals`, `updateGoal`, `deleteGoal` with `bool` ↔ `int` mapping) and wired `lib/main.dart` to load on startup and persist additions, toggles, and deletions.

![Phase 5 Screenshot](phase_5.png)
>>>>>>> Stashed changes
