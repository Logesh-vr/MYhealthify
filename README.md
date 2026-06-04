# 🏥 MYhealthify — AI-Enhanced Personal Health Management System

> A relational database system that tracks what you eat, how much you move, and how your body responds — then automatically tells you whether you're hitting your health goals.

<div align="center">

![Node.js](https://img.shields.io/badge/Node.js-v18+-339933?style=for-the-badge&logo=node.js&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Gemini AI](https://img.shields.io/badge/Gemini_AI-2.5_Flash-4285F4?style=for-the-badge&logo=google&logoColor=white)
![Express](https://img.shields.io/badge/Express.js-4.x-000000?style=for-the-badge&logo=express&logoColor=white)

**DBMS Project — Logesh (24BAI1291)**

</div>

---

## 📌 Project Overview

**MYhealthify** is an AI-powered personal health management system built as a DBMS academic project. It combines a fully normalized relational database (PostgreSQL) with a natural language chatbot interface powered by Google Gemini AI, allowing users to query their health data in plain English.

### The Problem It Solves
Most people track health data in scattered places — a fitness app here, a diet log there, a smartwatch somewhere else. There's **no single unified system** that:
- Links food intake to calorie burn
- Compares actual body metrics against goals
- Automatically marks a goal as achieved when you hit it

**MYhealthify solves that** with a normalized relational database that ties all of it together intelligently, plus an AI chatbot to query it in plain English.

---

## 🏗️ System Architecture

```
Frontend Chatbot (HTML + CSS + JS)
         │  Natural Language Question
         ▼
Express.js Backend (server.js)
         │  Sends question to Gemini AI
         ▼
  Gemini 2.5 Flash ──► Generates SQL Query
         │
         ▼
  Neon PostgreSQL (Cloud DB)
         │  Executes query, returns results
         ▼
  Response rendered in Chat UI
```

### Data Flow
```
User logs food   ──►  MEAL_LOG + MEAL_DETAILS
User exercises   ──►  WORKOUT_SESSION + SESSION_DETAILS
Device syncs     ──►  BIOMETRIC_LOG ──► TRIGGER fires ──► GOAL auto-updated
                              │
                        Views + Queries
                              │
                   📊 HealthSQL Chatbot Dashboard
```

---

## 🗄️ Database Design

### 10 Tables — Normalized to 3NF / BCNF

| Table | What It Stores | Real-World Analogy |
|---|---|---|
| `USER` | User profiles | Your profile card |
| `GOAL` | Fitness targets | Your gym target board |
| `FOOD_ITEM` | Nutrition info per 100g | The nutrition label |
| `MEAL_LOG` | When & what type of meal | Your food diary entry |
| `MEAL_DETAILS` | Exact food + quantity per meal | What's on your plate |
| `WORKOUT_TYPE` | Exercise types & MET values | Exercise encyclopedia |
| `WORKOUT_SESSION` | When you worked out | Gym attendance log |
| `SESSION_DETAILS` | Sets, reps, weight per exercise | Your workout notes |
| `BIOMETRIC_LOG` | Weight & heart rate over time | Doctor's measurement log |
| `DEVICE` | Connected wearables | Your paired smartwatch |

### Key Database Features

- **🔁 Trigger** — Auto-marks a goal as `Achieved` the moment biometric weight hits the target
- **🔧 Stored Procedures** — `LogMeal()` and `UpdateBiometric()` as DB-level API
- **📊 3 Views** — `DailyCalorieSummary`, `UserGoalStatus`, `WorkoutFrequency`
- **📐 10 Analytical Queries** — covering calorie tracking, workout intensity, goal progress, and trends

### Normalization

| Form | How It's Applied |
|---|---|
| **1NF** | Every cell holds one atomic value — `MEAL_DETAILS` has one row per food item |
| **2NF** | Non-key columns depend on the full composite key — `Quantity` depends on `(LogID, FoodID)` |
| **3NF** | No transitive dependencies — MET value lives in `WORKOUT_TYPE`, not `SESSION_DETAILS` |

### Key Formulas

```
Calories Consumed  = (FoodItem.Calories / 100) × Quantity_grams
Calories Burned    = MET_Value × Weight_kg × (Duration_minutes / 60)
Net Balance        = Calories_In − Calories_Out
```

---

## 🤖 HealthSQL Chatbot

A sleek chat interface where you type questions in plain English:

> *"How many calories did Logesh consume on 2025-07-01?"*
> *"Which users have achieved their weight goal?"*
> *"Show average heart rate for all users in the last 30 days"*

Gemini AI converts it → SQL → runs against Neon DB → displays results in real time.

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Database** | PostgreSQL (hosted on Neon) |
| **AI Engine** | Google Gemini 2.5 Flash |
| **Backend** | Node.js + Express.js |
| **Frontend** | Vanilla HTML, CSS, JavaScript |
| **Fonts** | Inter + JetBrains Mono (Google Fonts) |

---

## 🚀 Getting Started

### Prerequisites
- Node.js v18+
- A [Neon](https://neon.tech) PostgreSQL database
- A [Google Gemini API Key](https://aistudio.google.com/app/apikey)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/Logesh-vr/MYhealthify.git
cd MYhealthify

# 2. Install dependencies
npm install

# 3. Set up environment variables
cp .env.example .env
# Edit .env with your credentials

# 4. Initialize the database
npm run setup

# 5. Start the server
npm start
```

### Environment Variables

Create a `.env` file in the root directory:

```env
DATABASE_URL=postgresql://<user>:<password>@<host>/<dbname>?sslmode=require
PORT=3000
GEMINI_API_KEY=your_gemini_api_key_here
GEMINI_MODEL=gemini-2.5-flash
```

### Scripts

| Command | Description |
|---|---|
| `npm run setup` | Initialize database tables and seed data |
| `npm start` | Start the production server |
| `npm run dev` | Start with hot-reload (node --watch) |

Open your browser at **http://localhost:3000**

---

## 📁 Project Structure

```
MYhealthify/
├── chatbot/
│   ├── index.html          # Chat UI frontend
│   ├── style.css           # Glassmorphism UI styles
│   └── app.js              # Frontend logic & API calls
├── health_management_system.sql   # MySQL schema (original)
├── setup_postgres.sql             # PostgreSQL schema
├── server.js               # Express.js API server
├── setup-db.js             # DB initialization script
├── package.json
├── .env.example            # Environment variable template
└── pitch_guide.md          # Viva/presentation guide
```

---

## 📊 Sample Data

| Entity | Details |
|---|---|
| **Users** | Logesh, Priya, Arjun |
| **Foods** | Oats (389 kcal), Chicken Breast (165 kcal), Brown Rice (216 kcal), Banana (89 kcal), Egg Boiled (155 kcal) |
| **Workouts** | Running (MET=8), Bench Press (MET=3.5), Yoga (MET=2.5) |

---

## 🔒 Security

- Only `SELECT` queries are allowed through the chatbot — no destructive operations
- Environment variables are used for all sensitive credentials
- SSL enforced on all database connections

---

## 📄 License

This project is developed for academic purposes as part of the DBMS course.

---

<div align="center">
  Made with ❤️ by <strong>Logesh (24BAI1291)</strong>
</div>
