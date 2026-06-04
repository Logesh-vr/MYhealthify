import express from 'express';
import cors from 'cors';
import pkg from 'pg';
import fetch from 'node-fetch';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

dotenv.config();

const { Pool } = pkg;
const app = express();
const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'chatbot')));

// PostgreSQL connection pool
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: { rejectUnauthorized: false }
});

// Test database connection
pool.on('error', (err) => {
  console.error('Unexpected error on idle client', err);
});

// DB Schema for Gemini context
const DB_SCHEMA = `
Database: health_mgmt (PostgreSQL)
Tables and their columns:

USER        (UserID INT PK, Name VARCHAR, Email VARCHAR, DOB DATE, Gender ENUM('Male','Female','Other'), Height DECIMAL)
GOAL        (GoalID INT PK, UserID INT FK→USER, TargetType VARCHAR, TargetValue DECIMAL, Deadline DATE, GoalStatus VARCHAR DEFAULT 'In Progress')
FOOD_ITEM   (FoodID INT PK, Name VARCHAR, Calories DECIMAL, Protein DECIMAL, Carbs DECIMAL, Fat DECIMAL)
MEAL_LOG    (LogID INT PK, UserID INT FK→USER, Timestamp TIMESTAMP, MealType VARCHAR)
MEAL_DETAILS(LogID INT FK→MEAL_LOG, FoodID INT FK→FOOD_ITEM, Quantity DECIMAL, PK(LogID,FoodID))
WORKOUT_TYPE(TypeID INT PK, Name VARCHAR, Category VARCHAR, MET_Value DECIMAL)
WORKOUT_SESSION(SessionID INT PK, UserID INT FK→USER, Date DATE, TotalDuration INT)
SESSION_DETAILS(SessionID INT FK→WORKOUT_SESSION, TypeID INT FK→WORKOUT_TYPE, Sets INT, Reps INT, Weight DECIMAL, PK(SessionID,TypeID))
BIOMETRIC_LOG(MetricID INT PK, UserID INT FK→USER, Date DATE, Weight DECIMAL, HeartRate INT)
DEVICE      (DeviceID INT PK, UserID INT FK→USER, DeviceName VARCHAR, LastSync TIMESTAMP)

Sample data snapshots:
- 3 users: Logesh (UserID=1), Priya (UserID=2), Arjun (UserID=3)
- Food items: Oats(389 kcal/100g), Chicken Breast(165), Brown Rice(216), Banana(89), Egg Boiled(155)
- Workout types: Running(MET=8), Bench Press(MET=3.5), Yoga(MET=2.5)
- Meal logs dated around 2025-07-01 to 2025-07-02
- Biometric logs from 2025-06-01 to 2025-07-01
- Calories formula: (FoodItem.Calories / 100) * MealDetails.Quantity
- Calories burned formula: MET_Value * weight_kg * (duration_minutes / 60)
`;

// ─── Gemini API call to generate SQL ────────────────────────
async function callGemini(userQuestion) {
  const systemPrompt = `You are a PostgreSQL expert assistant for a personal health management database. 
Given the user's question in natural language, generate a valid SELECT SQL query for the health_mgmt database.

${DB_SCHEMA}

Rules:
1. Generate ONLY a SELECT query (no INSERT, UPDATE, DELETE, DROP, etc.)
2. Use PostgreSQL syntax
3. For date comparisons with "last 7 days" or "this week", compare against '2025-07-01' as the reference "today" date
4. Use proper JOINs and column aliases for readability
5. To calculate calories consumed: SUM((fi."Calories" / 100.0) * md."Quantity")
6. To calculate calories burned: SUM(wt."MET_Value") * weight_kg * ("TotalDuration" / 60.0)
7. Wrap numeric results with ROUND(..., 2)
8. Use double quotes for identifiers and single quotes for strings
9. Return EXACTLY this JSON format and nothing else:
{
  "sql": "the SQL query here",
  "explanation": "A brief, friendly 1-2 sentence explanation of what the query does and what the results mean"
}`;

  const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/${process.env.GEMINI_MODEL}:generateContent?key=${process.env.GEMINI_API_KEY}`;

  const response = await fetch(GEMINI_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [
        { role: 'user', parts: [{ text: systemPrompt + '\n\nUser question: ' + userQuestion }] }
      ],
      generationConfig: { temperature: 0.1, maxOutputTokens: 2000 }
    })
  });

  if (!response.ok) {
    const err = await response.json();
    throw new Error(err.error?.message || 'Gemini API request failed');
  }

  const data = await response.json();
  const rawText = data.candidates?.[0]?.content?.parts?.[0]?.text || '';

  // Extract JSON from the response
  const jsonMatch = rawText.match(/\{[\s\S]*\}/);
  if (!jsonMatch) throw new Error('Could not parse Gemini response as JSON');

  return JSON.parse(jsonMatch[0]);
}

// ─── API Endpoints ────────────────────────────────────────────

// Health check
app.get('/api/health', async (req, res) => {
  try {
    const result = await pool.query('SELECT NOW()');
    res.json({ status: 'ok', timestamp: result.rows[0].now });
  } catch (err) {
    res.status(500).json({ error: 'Database connection failed', details: err.message });
  }
});

// Query endpoint - converts natural language to SQL and executes
app.post('/api/query', async (req, res) => {
  const { question } = req.body;

  if (!question) {
    return res.status(400).json({ error: 'No question provided' });
  }

  try {
    // Step 1: Generate SQL from Gemini
    console.log(`📝 Query: ${question}`);
    const { sql, explanation } = await callGemini(question);
    console.log(`🔍 Generated SQL: ${sql}`);

    // Step 2: Execute the query
    const result = await pool.query(sql);

    res.json({
      success: true,
      explanation,
      columns: result.fields.map(f => f.name),
      rows: result.rows,
      rowCount: result.rows.length,
      sql: sql
    });
  } catch (err) {
    console.error('Error:', err.message);
    res.status(500).json({
      success: false,
      error: err.message,
      details: err.message.includes('Gemini') ? 'Failed to generate SQL' : 'Query execution failed'
    });
  }
});

// Direct SQL execution (for testing)
app.post('/api/execute-sql', async (req, res) => {
  const { sql } = req.body;

  if (!sql) {
    return res.status(400).json({ error: 'No SQL provided' });
  }

  // Security check: only allow SELECT queries
  if (!/^\s*SELECT/i.test(sql.trim())) {
    return res.status(403).json({ error: 'Only SELECT queries are allowed' });
  }

  try {
    const result = await pool.query(sql);
    res.json({
      success: true,
      columns: result.fields.map(f => f.name),
      rows: result.rows,
      rowCount: result.rows.length
    });
  } catch (err) {
    res.status(500).json({
      success: false,
      error: err.message
    });
  }
});

// Routes
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'chatbot', 'index.html'));
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal server error', details: err.message });
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n🚀 HealthSQL Server running on http://localhost:${PORT}`);
  console.log(`📊 Connected to: ${process.env.DATABASE_URL.split('@')[1]?.split(':')[0] || 'Neon'}`);
  console.log(`💡 Use /api/query with { question: "your question" } to chat\n`);
});
