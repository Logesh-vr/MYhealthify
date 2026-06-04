-- ============================================================
-- AI-Enhanced Personal Health Management System
-- PostgreSQL Version (for Neon)
-- Student: Logesh (24BAI1291)
-- ============================================================

-- ============================================================
-- SECTION 1: CREATE CUSTOM TYPES
-- ============================================================

CREATE TYPE gender_enum AS ENUM ('Male', 'Female', 'Other');
CREATE TYPE mealtype_enum AS ENUM ('Breakfast', 'Lunch', 'Dinner', 'Snack');

-- ============================================================
-- SECTION 2: DDL — CREATE TABLE STATEMENTS
-- ============================================================

CREATE TABLE usr (
    userid      SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    dob         DATE NOT NULL,
    gender      gender_enum NOT NULL,
    height      DECIMAL(5,2) NOT NULL
);

CREATE TABLE goal (
    goalid      SERIAL PRIMARY KEY,
    userid      INT NOT NULL REFERENCES usr(userid) ON DELETE CASCADE,
    targettype  VARCHAR(50) NOT NULL,
    targetvalue DECIMAL(8,2) NOT NULL,
    deadline    DATE NOT NULL,
    goalstatus  VARCHAR(20) NOT NULL DEFAULT 'In Progress'
);

CREATE TABLE food_item (
    foodid   SERIAL PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    calories DECIMAL(7,2) NOT NULL,
    protein  DECIMAL(6,2) NOT NULL,
    carbs    DECIMAL(6,2) NOT NULL,
    fat      DECIMAL(6,2) NOT NULL
);

CREATE TABLE meal_log (
    logid     SERIAL PRIMARY KEY,
    userid    INT NOT NULL REFERENCES usr(userid) ON DELETE CASCADE,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    mealtype  mealtype_enum NOT NULL
);

CREATE TABLE meal_details (
    logid    INT NOT NULL REFERENCES meal_log(logid) ON DELETE CASCADE,
    foodid   INT NOT NULL REFERENCES food_item(foodid) ON DELETE RESTRICT,
    quantity DECIMAL(7,2) NOT NULL,
    PRIMARY KEY (logid, foodid)
);

CREATE TABLE workout_type (
    typeid    SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL,
    category  VARCHAR(50) NOT NULL,
    met_value DECIMAL(5,2) NOT NULL
);

CREATE TABLE workout_session (
    sessionid     SERIAL PRIMARY KEY,
    userid        INT NOT NULL REFERENCES usr(userid) ON DELETE CASCADE,
    date          DATE NOT NULL,
    totalduration INT NOT NULL
);

CREATE TABLE session_details (
    sessionid INT NOT NULL REFERENCES workout_session(sessionid) ON DELETE CASCADE,
    typeid    INT NOT NULL REFERENCES workout_type(typeid) ON DELETE RESTRICT,
    sets      INT NOT NULL DEFAULT 0,
    reps      INT NOT NULL DEFAULT 0,
    weight    DECIMAL(6,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (sessionid, typeid)
);

CREATE TABLE biometric_log (
    metricid  SERIAL PRIMARY KEY,
    userid    INT NOT NULL REFERENCES usr(userid) ON DELETE CASCADE,
    date      DATE NOT NULL,
    weight    DECIMAL(6,2) NOT NULL,
    heartrate INT NOT NULL
);

CREATE TABLE device (
    deviceid   SERIAL PRIMARY KEY,
    userid     INT NOT NULL REFERENCES usr(userid) ON DELETE CASCADE,
    devicename VARCHAR(100) NOT NULL,
    lastsync   TIMESTAMP NOT NULL
);

-- ============================================================
-- SECTION 3: SAMPLE INSERT DATA
-- ============================================================

INSERT INTO usr (name, email, dob, gender, height) VALUES
('Logesh',   'logesh@example.com',   '2003-06-15', 'Male',   172.5),
('Priya',   'priya@example.com',    '2001-11-22', 'Female', 160.0),
('Arjun',    'arjun@example.com',    '2000-03-08', 'Male',   178.0);

INSERT INTO goal (userid, targettype, targetvalue, deadline, goalstatus) VALUES
(1, 'Weight',   68.00, '2025-12-31', 'In Progress'),
(2, 'Weight',   55.00, '2025-10-31', 'In Progress'),
(3, 'Calories', 2200,  '2025-09-30', 'In Progress'),
(1, 'Steps',    10000, '2025-12-31', 'In Progress');

INSERT INTO food_item (name, calories, protein, carbs, fat) VALUES
('Oats',          389.00, 16.89, 66.27, 6.90),
('Chicken Breast', 165.00, 31.02,  0.00, 3.60),
('Brown Rice',     216.00,  4.52, 44.77, 1.62),
('Banana',          89.00,  1.09, 22.84, 0.33),
('Egg (Boiled)',   155.00, 12.58,  1.12, 10.61);

INSERT INTO workout_type (name, category, met_value) VALUES
('Running',         'Cardio',      8.0),
('Bench Press',     'Strength',    3.5),
('Yoga',            'Flexibility', 2.5);

INSERT INTO meal_log (userid, timestamp, mealtype) VALUES
(1, '2025-07-01 08:00:00', 'Breakfast'),
(1, '2025-07-01 13:00:00', 'Lunch'),
(1, '2025-07-02 08:30:00', 'Breakfast'),
(2, '2025-07-01 08:15:00', 'Breakfast'),
(2, '2025-07-01 19:00:00', 'Dinner'),
(3, '2025-07-01 09:00:00', 'Breakfast'),
(3, '2025-07-01 14:00:00', 'Lunch'),
(1, '2025-07-01 19:30:00', 'Dinner');

INSERT INTO meal_details (logid, foodid, quantity) VALUES
(1, 1, 100), (1, 4, 120), (2, 2, 200), (2, 3, 150),
(3, 1, 80),  (3, 5, 100), (4, 1, 100), (5, 2, 150),
(5, 3, 100), (6, 5, 100), (6, 4, 100), (7, 2, 250),
(7, 3, 200), (8, 3, 100), (8, 2, 100);

INSERT INTO workout_session (userid, date, totalduration) VALUES
(1, '2025-07-01', 45),
(1, '2025-07-02', 60),
(2, '2025-07-01', 30),
(3, '2025-07-01', 75),
(3, '2025-06-25', 50);

INSERT INTO session_details (sessionid, typeid, sets, reps, weight) VALUES
(1, 1, 0, 0, 0),    (1, 2, 4, 10, 60),  (2, 2, 5, 8,  65),
(3, 3, 0, 0, 0),    (4, 1, 0, 0, 0),    (5, 2, 3, 12, 50);

INSERT INTO biometric_log (userid, date, weight, heartrate) VALUES
(1, '2025-06-01', 74.5, 72),  (1, '2025-06-15', 72.0, 70),
(1, '2025-07-01', 70.0, 68),  (2, '2025-06-01', 60.0, 75),
(2, '2025-06-15', 58.0, 74),  (2, '2025-07-01', 55.0, 72),
(3, '2025-06-01', 82.0, 65),  (3, '2025-07-01', 80.5, 63);

INSERT INTO device (userid, devicename, lastsync) VALUES
(1, 'Fitbit Charge 5',  '2025-07-01 22:00:00'),
(2, 'Apple Watch SE',   '2025-07-01 21:30:00'),
(3, 'Garmin Forerunner','2025-07-01 20:45:00');

-- ============================================================
-- SECTION 4: VIEWS
-- ============================================================

CREATE VIEW daily_calorie_summary AS
SELECT
    cal_in.userid,
    cal_in.mealdate AS date,
    ROUND(cal_in.totalcaloriesin::NUMERIC, 2) AS totalcaloriesin,
    ROUND(COALESCE(cal_out.caloriesburned, 0)::NUMERIC, 2) AS totalcaloriesout
FROM (
    SELECT
        ml.userid,
        DATE(ml.timestamp) AS mealdate,
        SUM((fi.calories/100.0) * md.quantity) AS totalcaloriesin
    FROM meal_log ml
    JOIN meal_details md ON ml.logid = md.logid
    JOIN food_item fi ON md.foodid = fi.foodid
    GROUP BY ml.userid, DATE(ml.timestamp)
) AS cal_in
LEFT JOIN (
    SELECT
        ws.userid,
        ws.date,
        SUM(wt.met_value)
            * (SELECT bl.weight
               FROM biometric_log bl
               WHERE bl.userid = ws.userid AND bl.date <= ws.date
               ORDER BY bl.date DESC LIMIT 1)
            * (ws.totalduration / 60.0) AS caloriesburned
    FROM workout_session ws
    JOIN session_details sd ON ws.sessionid = sd.sessionid
    JOIN workout_type wt ON sd.typeid = wt.typeid
    GROUP BY ws.sessionid, ws.userid, ws.date, ws.totalduration
) AS cal_out
    ON cal_in.userid = cal_out.userid
   AND cal_in.mealdate = cal_out.date;

CREATE VIEW user_goal_status AS
SELECT
    u.userid,
    u.name,
    g.goalid,
    g.targettype AS goaltype,
    g.targetvalue,
    (SELECT weight
     FROM biometric_log
     WHERE userid = u.userid
     ORDER BY date DESC
     LIMIT 1) AS currentvalue,
    CASE
        WHEN g.goalstatus = 'Achieved' THEN 'Achieved'
        WHEN g.targettype = 'Weight' AND (
            SELECT weight
            FROM biometric_log
            WHERE userid = u.userid
            ORDER BY date DESC
            LIMIT 1
        ) <= g.targetvalue THEN 'Achieved'
        ELSE 'In Progress'
    END AS status
FROM usr u
JOIN goal g ON u.userid = g.userid;

CREATE VIEW workout_frequency AS
SELECT
    u.userid,
    u.name,
    COUNT(ws.sessionid) AS workoutsthismonth
FROM usr u
LEFT JOIN workout_session ws
       ON u.userid = ws.userid
      AND EXTRACT(MONTH FROM ws.date) = EXTRACT(MONTH FROM CURRENT_DATE)
      AND EXTRACT(YEAR FROM ws.date) = EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY u.userid, u.name;

-- ============================================================
-- SECTION 5: TRIGGER FOR AUTO-COMPLETE WEIGHT GOALS
-- ============================================================

CREATE OR REPLACE FUNCTION check_weight_goal()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE goal
    SET goalstatus = 'Achieved'
    WHERE userid = NEW.userid
      AND targettype = 'Weight'
      AND NEW.weight <= targetvalue
      AND goalstatus != 'Achieved';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_biometric_insert
AFTER INSERT ON biometric_log
FOR EACH ROW
EXECUTE FUNCTION check_weight_goal();

-- ============================================================
-- SECTION 2: DDL — CREATE TABLE STATEMENTS
-- ============================================================

CREATE TABLE "USER" (
    UserID      SERIAL PRIMARY KEY,
    Name        VARCHAR(100) NOT NULL,
    Email       VARCHAR(150) NOT NULL UNIQUE,
    DOB         DATE NOT NULL,
    Gender      gender_enum NOT NULL,
    Height      DECIMAL(5,2) NOT NULL
);

CREATE TABLE GOAL (
    GoalID      SERIAL PRIMARY KEY,
    UserID      INT NOT NULL REFERENCES "USER"(UserID) ON DELETE CASCADE,
    TargetType  VARCHAR(50) NOT NULL,
    TargetValue DECIMAL(8,2) NOT NULL,
    Deadline    DATE NOT NULL,
    GoalStatus  VARCHAR(20) NOT NULL DEFAULT 'In Progress'
);

CREATE TABLE FOOD_ITEM (
    FoodID   SERIAL PRIMARY KEY,
    Name     VARCHAR(100) NOT NULL,
    Calories DECIMAL(7,2) NOT NULL,
    Protein  DECIMAL(6,2) NOT NULL,
    Carbs    DECIMAL(6,2) NOT NULL,
    Fat      DECIMAL(6,2) NOT NULL
);

CREATE TABLE MEAL_LOG (
    LogID     SERIAL PRIMARY KEY,
    UserID    INT NOT NULL REFERENCES "USER"(UserID) ON DELETE CASCADE,
    Timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    MealType  mealtype_enum NOT NULL
);

CREATE TABLE MEAL_DETAILS (
    LogID    INT NOT NULL REFERENCES MEAL_LOG(LogID) ON DELETE CASCADE,
    FoodID   INT NOT NULL REFERENCES FOOD_ITEM(FoodID) ON DELETE RESTRICT,
    Quantity DECIMAL(7,2) NOT NULL,
    PRIMARY KEY (LogID, FoodID)
);

CREATE TABLE WORKOUT_TYPE (
    TypeID    SERIAL PRIMARY KEY,
    Name      VARCHAR(100) NOT NULL,
    Category  VARCHAR(50) NOT NULL,
    MET_Value DECIMAL(5,2) NOT NULL
);

CREATE TABLE WORKOUT_SESSION (
    SessionID     SERIAL PRIMARY KEY,
    UserID        INT NOT NULL REFERENCES "USER"(UserID) ON DELETE CASCADE,
    Date          DATE NOT NULL,
    TotalDuration INT NOT NULL
);

CREATE TABLE SESSION_DETAILS (
    SessionID INT NOT NULL REFERENCES WORKOUT_SESSION(SessionID) ON DELETE CASCADE,
    TypeID    INT NOT NULL REFERENCES WORKOUT_TYPE(TypeID) ON DELETE RESTRICT,
    Sets      INT NOT NULL DEFAULT 0,
    Reps      INT NOT NULL DEFAULT 0,
    Weight    DECIMAL(6,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (SessionID, TypeID)
);

CREATE TABLE BIOMETRIC_LOG (
    MetricID  SERIAL PRIMARY KEY,
    UserID    INT NOT NULL REFERENCES "USER"(UserID) ON DELETE CASCADE,
    Date      DATE NOT NULL,
    Weight    DECIMAL(6,2) NOT NULL,
    HeartRate INT NOT NULL
);

CREATE TABLE DEVICE (
    DeviceID   SERIAL PRIMARY KEY,
    UserID     INT NOT NULL REFERENCES "USER"(UserID) ON DELETE CASCADE,
    DeviceName VARCHAR(100) NOT NULL,
    LastSync   TIMESTAMP NOT NULL
);

-- ============================================================
-- SECTION 2: SAMPLE INSERT DATA
-- ============================================================

INSERT INTO "USER" (Name, Email, DOB, Gender, Height) VALUES
('Logesh',   'logesh@example.com',   '2003-06-15', 'Male',   172.5),
('Priya',   'priya@example.com',    '2001-11-22', 'Female', 160.0),
('Arjun',    'arjun@example.com',    '2000-03-08', 'Male',   178.0);

INSERT INTO GOAL (UserID, TargetType, TargetValue, Deadline, GoalStatus) VALUES
(1, 'Weight',   68.00, '2025-12-31', 'In Progress'),
(2, 'Weight',   55.00, '2025-10-31', 'In Progress'),
(3, 'Calories', 2200,  '2025-09-30', 'In Progress'),
(1, 'Steps',    10000, '2025-12-31', 'In Progress');

INSERT INTO FOOD_ITEM (Name, Calories, Protein, Carbs, Fat) VALUES
('Oats',          389.00, 16.89, 66.27, 6.90),
('Chicken Breast', 165.00, 31.02,  0.00, 3.60),
('Brown Rice',     216.00,  4.52, 44.77, 1.62),
('Banana',          89.00,  1.09, 22.84, 0.33),
('Egg (Boiled)',   155.00, 12.58,  1.12, 10.61);

INSERT INTO WORKOUT_TYPE (Name, Category, MET_Value) VALUES
('Running',         'Cardio',      8.0),
('Bench Press',     'Strength',    3.5),
('Yoga',            'Flexibility', 2.5);

INSERT INTO MEAL_LOG (UserID, Timestamp, MealType) VALUES
(1, '2025-07-01 08:00:00', 'Breakfast'),
(1, '2025-07-01 13:00:00', 'Lunch'),
(1, '2025-07-02 08:30:00', 'Breakfast'),
(2, '2025-07-01 08:15:00', 'Breakfast'),
(2, '2025-07-01 19:00:00', 'Dinner'),
(3, '2025-07-01 09:00:00', 'Breakfast'),
(3, '2025-07-01 14:00:00', 'Lunch'),
(1, '2025-07-01 19:30:00', 'Dinner');

INSERT INTO MEAL_DETAILS (LogID, FoodID, Quantity) VALUES
(1, 1, 100), (1, 4, 120), (2, 2, 200), (2, 3, 150),
(3, 1, 80),  (3, 5, 100), (4, 1, 100), (5, 2, 150),
(5, 3, 100), (6, 5, 100), (6, 4, 100), (7, 2, 250),
(7, 3, 200), (8, 3, 100), (8, 2, 100);

INSERT INTO WORKOUT_SESSION (UserID, Date, TotalDuration) VALUES
(1, '2025-07-01', 45),
(1, '2025-07-02', 60),
(2, '2025-07-01', 30),
(3, '2025-07-01', 75),
(3, '2025-06-25', 50);

INSERT INTO SESSION_DETAILS (SessionID, TypeID, Sets, Reps, Weight) VALUES
(1, 1, 0, 0, 0),    (1, 2, 4, 10, 60),  (2, 2, 5, 8,  65),
(3, 3, 0, 0, 0),    (4, 1, 0, 0, 0),    (5, 2, 3, 12, 50);

INSERT INTO BIOMETRIC_LOG (UserID, Date, Weight, HeartRate) VALUES
(1, '2025-06-01', 74.5, 72),  (1, '2025-06-15', 72.0, 70),
(1, '2025-07-01', 70.0, 68),  (2, '2025-06-01', 60.0, 75),
(2, '2025-06-15', 58.0, 74),  (2, '2025-07-01', 55.0, 72),
(3, '2025-06-01', 82.0, 65),  (3, '2025-07-01', 80.5, 63);

INSERT INTO DEVICE (UserID, DeviceName, LastSync) VALUES
(1, 'Fitbit Charge 5',  '2025-07-01 22:00:00'),
(2, 'Apple Watch SE',   '2025-07-01 21:30:00'),
(3, 'Garmin Forerunner','2025-07-01 20:45:00');

-- ============================================================
-- SECTION 3: VIEWS
-- ============================================================

CREATE VIEW DailyCalorieSummary AS
SELECT
    cal_in."UserID",
    cal_in."MealDate" AS "Date",
    ROUND(cal_in."TotalCaloriesIn"::NUMERIC, 2) AS "TotalCaloriesIn",
    ROUND(COALESCE(cal_out."CaloriesBurned", 0)::NUMERIC, 2) AS "TotalCaloriesOut"
FROM (
    SELECT
        ml."UserID",
        DATE(ml."Timestamp") AS "MealDate",
        SUM((fi."Calories"/100.0) * md."Quantity") AS "TotalCaloriesIn"
    FROM MEAL_LOG ml
    JOIN MEAL_DETAILS md ON ml."LogID" = md."LogID"
    JOIN FOOD_ITEM fi ON md."FoodID" = fi."FoodID"
    GROUP BY ml."UserID", DATE(ml."Timestamp")
) AS cal_in
LEFT JOIN (
    SELECT
        ws."UserID",
        ws."Date",
        SUM(wt."MET_Value")
            * (SELECT bl."Weight"
               FROM BIOMETRIC_LOG bl
               WHERE bl."UserID" = ws."UserID" AND bl."Date" <= ws."Date"
               ORDER BY bl."Date" DESC LIMIT 1)
            * (ws."TotalDuration" / 60.0) AS "CaloriesBurned"
    FROM WORKOUT_SESSION ws
    JOIN SESSION_DETAILS sd ON ws."SessionID" = sd."SessionID"
    JOIN WORKOUT_TYPE wt ON sd."TypeID" = wt."TypeID"
    GROUP BY ws."SessionID", ws."UserID", ws."Date", ws."TotalDuration"
) AS cal_out
    ON cal_in."UserID" = cal_out."UserID"
   AND cal_in."MealDate" = cal_out."Date";

CREATE VIEW UserGoalStatus AS
SELECT
    u."UserID",
    u."Name",
    g."GoalID",
    g."TargetType" AS "GoalType",
    g."TargetValue",
    (SELECT "Weight"
     FROM BIOMETRIC_LOG
     WHERE "UserID" = u."UserID"
     ORDER BY "Date" DESC
     LIMIT 1) AS "CurrentValue",
    CASE
        WHEN g."GoalStatus" = 'Achieved' THEN 'Achieved'
        WHEN g."TargetType" = 'Weight' AND (
            SELECT "Weight"
            FROM BIOMETRIC_LOG
            WHERE "UserID" = u."UserID"
            ORDER BY "Date" DESC
            LIMIT 1
        ) <= g."TargetValue" THEN 'Achieved'
        ELSE 'In Progress'
    END AS "Status"
FROM "USER" u
JOIN GOAL g ON u."UserID" = g."UserID";

CREATE VIEW WorkoutFrequency AS
SELECT
    u."UserID",
    u."Name",
    COUNT(ws."SessionID") AS "WorkoutsThisMonth"
FROM "USER" u
LEFT JOIN WORKOUT_SESSION ws
       ON u."UserID" = ws."UserID"
      AND EXTRACT(MONTH FROM ws."Date") = EXTRACT(MONTH FROM CURRENT_DATE)
      AND EXTRACT(YEAR FROM ws."Date") = EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY u."UserID", u."Name";

-- ============================================================
-- SECTION 4: TRIGGER FOR AUTO-COMPLETE WEIGHT GOALS
-- ============================================================

CREATE OR REPLACE FUNCTION check_weight_goal()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE GOAL
    SET "GoalStatus" = 'Achieved'
    WHERE "UserID" = NEW."UserID"
      AND "TargetType" = 'Weight'
      AND NEW."Weight" <= "TargetValue"
      AND "GoalStatus" != 'Achieved';
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_biometric_insert
AFTER INSERT ON BIOMETRIC_LOG
FOR EACH ROW
EXECUTE FUNCTION check_weight_goal();

-- ============================================================
-- VERIFICATION: Check all tables created
-- ============================================================

SELECT 
    tablename 
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY tablename;
