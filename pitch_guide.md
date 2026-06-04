# 🏥 AI-Enhanced Personal Health Management System
### Pitch & Viva Preparation Guide — Logesh (24BAI1291)

---

## 🎯 THE ONE-LINE PITCH

> "A relational database system that tracks what you eat, how much you move, and how your body responds — then automatically tells you whether you're hitting your health goals."

---

## 💡 THE PROBLEM YOU'RE SOLVING

Most people track health data in scattered places — a fitness app here, a diet log there, a smart watch somewhere else. There's **no single unified system** that:
- Links food intake to calorie burn
- Compares your actual body metrics against your goals
- Automatically marks a goal as achieved when you hit it

**This project solves that** by building a normalized relational database that ties all of it together intelligently.

---

## 🏗️ HOW THE SYSTEM WORKS — THE BIG PICTURE

```
User logs food  ──►  MEAL_LOG + MEAL_DETAILS
User exercises  ──►  WORKOUT_SESSION + SESSION_DETAILS
Device syncs    ──►  BIOMETRIC_LOG  ──► TRIGGER fires ──► GOAL auto-updated
                           │
                     Views + Queries
                           │
               📊 Dashboard / Reports
```

### Step-by-Step Flow

1. **User is registered** → stored in USER table with height, DOB, gender
2. **User sets a goal** → e.g., "Reach 68 kg by December" → stored in GOAL
3. **User logs meals** → LogMeal() procedure inserts into MEAL_LOG and MEAL_DETAILS
4. **User works out** → logged in WORKOUT_SESSION + SESSION_DETAILS with exercise type
5. **Device syncs** → UpdateBiometric() inserts weight & heart rate into BIOMETRIC_LOG
6. **Trigger fires automatically** → if new weight ≤ goal weight → GoalStatus = 'Achieved'
7. **Views & Queries** → generate reports like net calorie balance, goal status, trends

---

## 🗄️ THE 10 TABLES — EXPLAINED SIMPLY

| Table | What It Stores | Real-World Analogy |
|---|---|---|
| USER | Who you are | Your profile card |
| GOAL | What you want to achieve | Your fitness target |
| FOOD_ITEM | Nutrition info per food | The nutrition label |
| MEAL_LOG | When you ate & what type | Your food diary entry |
| MEAL_DETAILS | Exact food + quantity per meal | What's on your plate |
| WORKOUT_TYPE | Types of exercises & MET values | Exercise encyclopedia |
| WORKOUT_SESSION | When you worked out | Gym attendance log |
| SESSION_DETAILS | Sets, reps, weight per exercise | Your workout notes |
| BIOMETRIC_LOG | Your weight & heart rate over time | Doctor's measurement log |
| DEVICE | Which wearable is connected | Your paired smartwatch |

---

## 🔑 KEY FEATURES — HOW TO EXPLAIN EACH ONE

### 1️⃣ Calorie Tracking (Query 1)
How it works:
  Calories = (Calories per 100g / 100) × Quantity eaten in grams
  Example: 200g Chicken Breast = (165 / 100) × 200 = 330 kcal

Why it's smart: Joins 3 tables dynamically — no redundant storage.

---

### 2️⃣ Calories Burned — The MET Formula (Query 2)
Formula:
  Calories Burned = MET Value × Body Weight (kg) × Duration (hours)
  Example: Running (MET=8) for 45 min at 70 kg → 8 × 70 × 0.75 = 420 kcal

Why it's smart: Uses a subquery to fetch the user's most recent weight
so the calculation is always based on current body data.

---

### 3️⃣ Net Calorie Balance (Query 3)
  Net Balance = Calories In − Calories Out
  Negative = Deficit (weight loss)
  Positive = Surplus (muscle gain)
  Near zero = Maintenance

---

### 4️⃣ Automatic Goal Achievement (Trigger)
Flow:
  INSERT into BIOMETRIC_LOG
    → TRIGGER fires
       → IF new_weight <= goal_weight
            → UPDATE GOAL SET GoalStatus = 'Achieved'

Why it's impressive: Database-level business rule. Cannot be bypassed.

---

### 5️⃣ Stored Procedures
- LogMeal() — One call inserts into TWO tables atomically
- UpdateBiometric() — Inserts measurement AND fires the goal trigger

Pitch line: "These procedures are the API layer of the database."

---

### 6️⃣ The 3 Views — Dashboard Layer

| View | Purpose |
|---|---|
| DailyCalorieSummary | Calories in vs out per day |
| UserGoalStatus | Live goal progress tracker |
| WorkoutFrequency | Monthly workout count per user |

---

## 🧠 NORMALIZATION — 30-SECOND EXPLANATION

1NF: Every cell holds one atomic value. Instead of a list of foods inside
a meal, MEAL_DETAILS has one row per food item.

2NF: Every non-key column depends on the full composite key. In
MEAL_DETAILS, Quantity depends on BOTH LogID AND FoodID together.

3NF: No transitive dependencies. MET value and Category live in
WORKOUT_TYPE, not in SESSION_DETAILS — changing a category only
requires one update.

---

## 🎤 2-MINUTE PITCH SCRIPT

"Sir/Ma'am, our project is an AI-Enhanced Personal Health Management
System — a relational database that unifies health tracking across meals,
workouts, and body metrics.

The problem we're solving: health data is fragmented across apps.
Our system brings it all together. A user logs food, workouts, and
biometrics — and the system calculates daily calorie balance, tracks
goal progress, and automatically marks a goal as achieved using a
database trigger the moment weight hits the target.

We designed 10 tables normalized to 3NF — no redundancy, no anomalies.
Stored procedures act as the business logic layer — a single LogMeal()
call atomically updates two tables. Three views serve as a real-time
dashboard. Ten queries cover everything from nutrition analysis to
workout intensity using the MET formula.

This database is designed to plug into any health app frontend —
think of it as the backend engine behind MyFitnessPal or Google Fit,
built from scratch with solid database engineering principles."

---

## ❓ EXPECTED VIVA QUESTIONS & PERFECT ANSWERS

Q: Why composite primary key in MEAL_DETAILS?
A: A meal can have multiple foods, and a food appears in many meals.
   (LogID, FoodID) uniquely identifies each entry. A surrogate key
   would hide this natural relationship.

Q: What is a MET value and why store it?
A: MET (Metabolic Equivalent of Task) measures exercise energy cost.
   Storing it in WORKOUT_TYPE lets us calculate calories burned
   dynamically for any exercise without hardcoding formulas.

Q: Why use a trigger instead of application code?
A: A trigger enforces the rule at the database level — it fires
   regardless of which application inserts the data. Cannot be bypassed.

Q: Difference between a view and a stored procedure?
A: A view is a named SELECT — returns data like a virtual table.
   A stored procedure is executable code with parameters and DML logic.
   Views read; procedures act.

Q: Is your schema in BCNF?
A: Yes. Every determinant in our tables is a candidate key,
   so all tables satisfy BCNF (stronger than 3NF).

Q: Why not store calories burned in WORKOUT_SESSION directly?
A: That would be a derived attribute. Computing it from MET + duration
   + current weight avoids update anomalies if weight changes later.

Q: Where does AI fit into this?
A: The schema is the data foundation. An AI layer sits on top —
   DailyCalorieSummary could feed a meal recommendation model.
   BIOMETRIC_LOG heart rate data could feed ML anomaly detection.

Q: What if two users eat the same food on the same day?
A: Each user has separate MEAL_LOG entries (different LogIDs).
   MEAL_DETAILS links to specific LogIDs — data is fully isolated per user.

---

## 🧩 QUICK FACTS CHEAT SHEET

| Item | Detail |
|---|---|
| Total Tables | 10 |
| Normal Form | 3NF / BCNF |
| SQL Queries | 10 |
| Views | 3 |
| Stored Procedures | 2 |
| Triggers | 1 (AFTER INSERT on BIOMETRIC_LOG) |
| DBMS | MySQL |
| Key Formula | MET × Weight(kg) × Duration(hrs) = kcal Burned |
| Sample Users | 3 (Logesh, Priya, Arjun) |
| Sample Foods | 5 (Oats, Chicken, Rice, Banana, Egg) |

---

Confidence tip: If asked something you're unsure about, say:
"We didn't implement that in the current version, but it could be
extended by..." — never just say "I don't know."
