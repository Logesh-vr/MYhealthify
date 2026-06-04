-- ============================================================
-- AI-Enhanced Personal Health Management System
-- Student: Logesh (24BAI1291)
-- Database: MySQL
-- ============================================================

DROP DATABASE IF EXISTS health_mgmt;
CREATE DATABASE health_mgmt;
USE health_mgmt;

-- ============================================================
-- SECTION 1: DDL — CREATE TABLE STATEMENTS
-- ============================================================

CREATE TABLE USER (
    UserID      INT          NOT NULL AUTO_INCREMENT,
    Name        VARCHAR(100) NOT NULL,
    Email       VARCHAR(150) NOT NULL UNIQUE,
    DOB         DATE         NOT NULL,
    Gender      ENUM('Male','Female','Other') NOT NULL,
    Height      DECIMAL(5,2) NOT NULL COMMENT 'Height in cm',
    PRIMARY KEY (UserID)
);

CREATE TABLE GOAL (
    GoalID      INT          NOT NULL AUTO_INCREMENT,
    UserID      INT          NOT NULL,
    TargetType  VARCHAR(50)  NOT NULL COMMENT 'e.g. Weight, Steps, Calories',
    TargetValue DECIMAL(8,2) NOT NULL,
    Deadline    DATE         NOT NULL,
    GoalStatus  VARCHAR(20)  NOT NULL DEFAULT 'In Progress'
                             COMMENT 'In Progress | Achieved',
    PRIMARY KEY (GoalID),
    FOREIGN KEY (UserID) REFERENCES USER(UserID) ON DELETE CASCADE
);

CREATE TABLE FOOD_ITEM (
    FoodID   INT          NOT NULL AUTO_INCREMENT,
    Name     VARCHAR(100) NOT NULL,
    Calories DECIMAL(7,2) NOT NULL COMMENT 'kcal per 100g',
    Protein  DECIMAL(6,2) NOT NULL COMMENT 'g per 100g',
    Carbs    DECIMAL(6,2) NOT NULL COMMENT 'g per 100g',
    Fat      DECIMAL(6,2) NOT NULL COMMENT 'g per 100g',
    PRIMARY KEY (FoodID)
);

CREATE TABLE MEAL_LOG (
    LogID     INT      NOT NULL AUTO_INCREMENT,
    UserID    INT      NOT NULL,
    Timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    MealType  ENUM('Breakfast','Lunch','Dinner','Snack') NOT NULL,
    PRIMARY KEY (LogID),
    FOREIGN KEY (UserID) REFERENCES USER(UserID) ON DELETE CASCADE
);

CREATE TABLE MEAL_DETAILS (
    LogID    INT            NOT NULL,
    FoodID   INT            NOT NULL,
    Quantity DECIMAL(7,2)   NOT NULL COMMENT 'Quantity in grams',
    PRIMARY KEY (LogID, FoodID),
    FOREIGN KEY (LogID)  REFERENCES MEAL_LOG(LogID)   ON DELETE CASCADE,
    FOREIGN KEY (FoodID) REFERENCES FOOD_ITEM(FoodID) ON DELETE RESTRICT
);

CREATE TABLE WORKOUT_TYPE (
    TypeID    INT          NOT NULL AUTO_INCREMENT,
    Name      VARCHAR(100) NOT NULL,
    Category  VARCHAR(50)  NOT NULL COMMENT 'e.g. Cardio, Strength, Flexibility',
    MET_Value DECIMAL(5,2) NOT NULL COMMENT 'Metabolic Equivalent of Task',
    PRIMARY KEY (TypeID)
);

CREATE TABLE WORKOUT_SESSION (
    SessionID     INT  NOT NULL AUTO_INCREMENT,
    UserID        INT  NOT NULL,
    Date          DATE NOT NULL,
    TotalDuration INT  NOT NULL COMMENT 'Duration in minutes',
    PRIMARY KEY (SessionID),
    FOREIGN KEY (UserID) REFERENCES USER(UserID) ON DELETE CASCADE
);

CREATE TABLE SESSION_DETAILS (
    SessionID INT            NOT NULL,
    TypeID    INT            NOT NULL,
    Sets      INT            NOT NULL DEFAULT 0,
    Reps      INT            NOT NULL DEFAULT 0,
    Weight    DECIMAL(6,2)   NOT NULL DEFAULT 0.00 COMMENT 'Weight in kg (0 for cardio)',
    PRIMARY KEY (SessionID, TypeID),
    FOREIGN KEY (SessionID) REFERENCES WORKOUT_SESSION(SessionID) ON DELETE CASCADE,
    FOREIGN KEY (TypeID)    REFERENCES WORKOUT_TYPE(TypeID)       ON DELETE RESTRICT
);

CREATE TABLE BIOMETRIC_LOG (
    MetricID  INT          NOT NULL AUTO_INCREMENT,
    UserID    INT          NOT NULL,
    Date      DATE         NOT NULL,
    Weight    DECIMAL(6,2) NOT NULL COMMENT 'Weight in kg',
    HeartRate INT          NOT NULL COMMENT 'Resting heart rate in bpm',
    PRIMARY KEY (MetricID),
    FOREIGN KEY (UserID) REFERENCES USER(UserID) ON DELETE CASCADE
);

CREATE TABLE DEVICE (
    DeviceID   INT          NOT NULL AUTO_INCREMENT,
    UserID     INT          NOT NULL,
    DeviceName VARCHAR(100) NOT NULL,
    LastSync   DATETIME     NOT NULL,
    PRIMARY KEY (DeviceID),
    FOREIGN KEY (UserID) REFERENCES USER(UserID) ON DELETE CASCADE
);


-- ============================================================
-- SECTION 2: SAMPLE INSERT DATA
-- ============================================================

-- Users (3 users)
INSERT INTO USER (Name, Email, DOB, Gender, Height) VALUES
('Logesh',   'logesh@example.com',   '2003-06-15', 'Male',   172.5),
('Priya',   'priya@example.com',    '2001-11-22', 'Female', 160.0),
('Arjun',    'arjun@example.com',    '2000-03-08', 'Male',   178.0);

-- Goals
INSERT INTO GOAL (UserID, TargetType, TargetValue, Deadline, GoalStatus) VALUES
(1, 'Weight',   68.00, '2025-12-31', 'In Progress'),
(2, 'Weight',   55.00, '2025-10-31', 'In Progress'),
(3, 'Calories', 2200,  '2025-09-30', 'In Progress'),
(1, 'Steps',    10000, '2025-12-31', 'In Progress');

-- Food Items (5 items)
INSERT INTO FOOD_ITEM (Name, Calories, Protein, Carbs, Fat) VALUES
('Oats',          389.00, 16.89, 66.27, 6.90),
('Chicken Breast', 165.00, 31.02,  0.00, 3.60),
('Brown Rice',     216.00,  4.52, 44.77, 1.62),
('Banana',          89.00,  1.09, 22.84, 0.33),
('Egg (Boiled)',   155.00, 12.58,  1.12, 10.61);

-- Workout Types (3 types)
INSERT INTO WORKOUT_TYPE (Name, Category, MET_Value) VALUES
('Running',         'Cardio',      8.0),
('Bench Press',     'Strength',    3.5),
('Yoga',            'Flexibility', 2.5);

-- Meal Logs (covering different dates and users)
INSERT INTO MEAL_LOG (UserID, Timestamp, MealType) VALUES
(1, '2025-07-01 08:00:00', 'Breakfast'),
(1, '2025-07-01 13:00:00', 'Lunch'),
(1, '2025-07-02 08:30:00', 'Breakfast'),
(2, '2025-07-01 08:15:00', 'Breakfast'),
(2, '2025-07-01 19:00:00', 'Dinner'),
(3, '2025-07-01 09:00:00', 'Breakfast'),
(3, '2025-07-01 14:00:00', 'Lunch'),
(1, '2025-07-01 19:30:00', 'Dinner');

-- Meal Details (LogID, FoodID, Quantity in grams)
INSERT INTO MEAL_DETAILS (LogID, FoodID, Quantity) VALUES
(1, 1, 100), -- Logesh: Oats 100g for Breakfast
(1, 4, 120), -- Logesh: Banana 120g for Breakfast
(2, 2, 200), -- Logesh: Chicken Breast 200g for Lunch
(2, 3, 150), -- Logesh: Brown Rice 150g for Lunch
(3, 1, 80),  -- Logesh: Oats 80g next day Breakfast
(3, 5, 100), -- Logesh: Egg 100g next day Breakfast
(4, 1, 100), -- Priya: Oats 100g for Breakfast
(5, 2, 150), -- Priya: Chicken Breast 150g for Dinner
(5, 3, 100), -- Priya: Brown Rice 100g for Dinner
(6, 5, 100), -- Arjun: Egg 100g for Breakfast
(6, 4, 100), -- Arjun: Banana 100g for Breakfast
(7, 2, 250), -- Arjun: Chicken Breast 250g for Lunch
(7, 3, 200), -- Arjun: Brown Rice 200g for Lunch
(8, 3, 100), -- Logesh: Brown Rice 100g for Dinner
(8, 2, 100); -- Logesh: Chicken Breast 100g for Dinner

-- Workout Sessions
INSERT INTO WORKOUT_SESSION (UserID, Date, TotalDuration) VALUES
(1, '2025-07-01', 45),
(1, '2025-07-02', 60),
(2, '2025-07-01', 30),
(3, '2025-07-01', 75),
(3, '2025-06-25', 50);

-- Session Details
INSERT INTO SESSION_DETAILS (SessionID, TypeID, Sets, Reps, Weight) VALUES
(1, 1, 0, 0, 0),    -- Logesh: Running (Cardio, no sets/reps)
(1, 2, 4, 10, 60),  -- Logesh: Bench Press 60kg
(2, 2, 5, 8,  65),  -- Logesh: Bench Press next day
(3, 3, 0, 0, 0),    -- Priya: Yoga
(4, 1, 0, 0, 0),    -- Arjun: Running
(5, 2, 3, 12, 50);  -- Arjun: Bench Press older session

-- Biometric Logs
INSERT INTO BIOMETRIC_LOG (UserID, Date, Weight, HeartRate) VALUES
(1, '2025-06-01', 74.5, 72),
(1, '2025-06-15', 72.0, 70),
(1, '2025-07-01', 70.0, 68),
(2, '2025-06-01', 60.0, 75),
(2, '2025-06-15', 58.0, 74),
(2, '2025-07-01', 55.0, 72),  -- Priya hits goal weight
(3, '2025-06-01', 82.0, 65),
(3, '2025-07-01', 80.5, 63);

-- Devices
INSERT INTO DEVICE (UserID, DeviceName, LastSync) VALUES
(1, 'Fitbit Charge 5',  '2025-07-01 22:00:00'),
(2, 'Apple Watch SE',   '2025-07-01 21:30:00'),
(3, 'Garmin Forerunner','2025-07-01 20:45:00');


-- ============================================================
-- SECTION 3: 10 SQL QUERIES
-- ============================================================

-- Query 1: Total calories consumed by User 1 on 2025-07-01
SELECT
    u.UserID,
    u.Name,
    DATE(ml.Timestamp)                                      AS MealDate,
    ROUND(SUM((fi.Calories / 100) * md.Quantity), 2)        AS TotalCaloriesIn
FROM USER u
JOIN MEAL_LOG    ml ON u.UserID  = ml.UserID
JOIN MEAL_DETAILS md ON ml.LogID = md.LogID
JOIN FOOD_ITEM   fi ON md.FoodID = fi.FoodID
WHERE u.UserID = 1
  AND DATE(ml.Timestamp) = '2025-07-01'
GROUP BY u.UserID, u.Name, DATE(ml.Timestamp);

-- Query 2: Calories burned per workout session (MET × weight_kg × hours)
-- Uses the most recent biometric weight for the user on or before the session date
SELECT
    ws.SessionID,
    u.Name,
    ws.Date,
    ws.TotalDuration,
    ROUND(
        SUM(wt.MET_Value)
        * (SELECT bl.Weight
           FROM BIOMETRIC_LOG bl
           WHERE bl.UserID = ws.UserID AND bl.Date <= ws.Date
           ORDER BY bl.Date DESC LIMIT 1)
        * (ws.TotalDuration / 60.0),
    2) AS CaloriesBurned
FROM WORKOUT_SESSION ws
JOIN USER           u  ON ws.UserID   = u.UserID
JOIN SESSION_DETAILS sd ON ws.SessionID = sd.SessionID
JOIN WORKOUT_TYPE   wt ON sd.TypeID    = wt.TypeID
GROUP BY ws.SessionID, u.Name, ws.Date, ws.TotalDuration, ws.UserID;

-- Query 3: Net calorie balance (calories in − calories out) per user per day
SELECT
    cal_in.UserID,
    u.Name,
    cal_in.MealDate                           AS Date,
    ROUND(cal_in.TotalCaloriesIn, 2)          AS CaloriesIn,
    ROUND(COALESCE(cal_out.CaloriesBurned,0), 2) AS CaloriesOut,
    ROUND(cal_in.TotalCaloriesIn
          - COALESCE(cal_out.CaloriesBurned,0), 2) AS NetBalance
FROM (
    SELECT
        ml.UserID,
        DATE(ml.Timestamp)            AS MealDate,
        SUM((fi.Calories/100) * md.Quantity) AS TotalCaloriesIn
    FROM MEAL_LOG ml
    JOIN MEAL_DETAILS md ON ml.LogID  = md.LogID
    JOIN FOOD_ITEM    fi ON md.FoodID = fi.FoodID
    GROUP BY ml.UserID, DATE(ml.Timestamp)
) AS cal_in
JOIN USER u ON cal_in.UserID = u.UserID
LEFT JOIN (
    SELECT
        ws.UserID,
        ws.Date,
        SUM(wt.MET_Value)
            * (SELECT bl.Weight
               FROM BIOMETRIC_LOG bl
               WHERE bl.UserID = ws.UserID AND bl.Date <= ws.Date
               ORDER BY bl.Date DESC LIMIT 1)
            * (ws.TotalDuration / 60.0) AS CaloriesBurned
    FROM WORKOUT_SESSION ws
    JOIN SESSION_DETAILS sd ON ws.SessionID = sd.SessionID
    JOIN WORKOUT_TYPE    wt ON sd.TypeID    = wt.TypeID
    GROUP BY ws.SessionID, ws.UserID, ws.Date, ws.TotalDuration
) AS cal_out
    ON cal_in.UserID = cal_out.UserID
   AND cal_in.MealDate = cal_out.Date;

-- Query 4: Users who met their target weight goal
-- (latest biometric weight <= goal target weight)
SELECT
    u.UserID,
    u.Name,
    g.TargetValue  AS TargetWeight,
    bl.Weight      AS CurrentWeight,
    g.GoalStatus
FROM USER u
JOIN GOAL g ON u.UserID = g.UserID AND g.TargetType = 'Weight'
JOIN (
    SELECT UserID, Weight,
           ROW_NUMBER() OVER (PARTITION BY UserID ORDER BY Date DESC) AS rn
    FROM BIOMETRIC_LOG
) AS bl ON u.UserID = bl.UserID AND bl.rn = 1
WHERE bl.Weight <= g.TargetValue;

-- Query 5: Top 3 most logged food items (by number of meal log entries)
SELECT
    fi.FoodID,
    fi.Name,
    COUNT(*) AS TimesLogged
FROM MEAL_DETAILS md
JOIN FOOD_ITEM fi ON md.FoodID = fi.FoodID
GROUP BY fi.FoodID, fi.Name
ORDER BY TimesLogged DESC
LIMIT 3;

-- Query 6: Average heart rate trend per user over the last 30 days
SELECT
    u.UserID,
    u.Name,
    ROUND(AVG(bl.HeartRate), 1) AS AvgHeartRate_Last30Days
FROM USER u
JOIN BIOMETRIC_LOG bl ON u.UserID = bl.UserID
WHERE bl.Date >= CURDATE() - INTERVAL 30 DAY
GROUP BY u.UserID, u.Name
ORDER BY u.UserID;

-- Query 7: Users with NO workout session in the last 7 days
SELECT u.UserID, u.Name, u.Email
FROM USER u
WHERE u.UserID NOT IN (
    SELECT DISTINCT UserID
    FROM WORKOUT_SESSION
    WHERE Date >= CURDATE() - INTERVAL 7 DAY
);

-- Query 8: Workout sessions with total duration > 60 minutes
SELECT
    ws.SessionID,
    u.Name,
    ws.Date,
    ws.TotalDuration AS DurationMins,
    GROUP_CONCAT(wt.Name ORDER BY wt.Name SEPARATOR ', ') AS Exercises
FROM WORKOUT_SESSION ws
JOIN USER            u  ON ws.UserID    = u.UserID
JOIN SESSION_DETAILS sd ON ws.SessionID = sd.SessionID
JOIN WORKOUT_TYPE    wt ON sd.TypeID    = wt.TypeID
WHERE ws.TotalDuration > 60
GROUP BY ws.SessionID, u.Name, ws.Date, ws.TotalDuration;

-- Query 9: Meal breakdown by MealType for User 1
SELECT
    ml.MealType,
    COUNT(DISTINCT ml.LogID)                       AS TotalMeals,
    ROUND(SUM((fi.Calories/100) * md.Quantity), 2) AS TotalCalories,
    ROUND(SUM((fi.Protein /100) * md.Quantity), 2) AS TotalProtein_g,
    ROUND(SUM((fi.Carbs   /100) * md.Quantity), 2) AS TotalCarbs_g,
    ROUND(SUM((fi.Fat     /100) * md.Quantity), 2) AS TotalFat_g
FROM MEAL_LOG ml
JOIN MEAL_DETAILS md ON ml.LogID  = md.LogID
JOIN FOOD_ITEM    fi ON md.FoodID = fi.FoodID
WHERE ml.UserID = 1
GROUP BY ml.MealType
ORDER BY FIELD(ml.MealType,'Breakfast','Lunch','Dinner','Snack');

-- Query 10: Goal completion status (Met / Not Met) for all users
SELECT
    u.UserID,
    u.Name,
    g.GoalID,
    g.TargetType,
    g.TargetValue,
    CASE g.TargetType
        WHEN 'Weight' THEN (
            SELECT Weight FROM BIOMETRIC_LOG
            WHERE UserID = u.UserID
            ORDER BY Date DESC LIMIT 1
        )
        ELSE NULL
    END AS CurrentValue,
    CASE
        WHEN g.GoalStatus = 'Achieved' THEN 'Met'
        WHEN g.TargetType = 'Weight' AND (
            SELECT Weight FROM BIOMETRIC_LOG
            WHERE UserID = u.UserID
            ORDER BY Date DESC LIMIT 1
        ) <= g.TargetValue THEN 'Met'
        ELSE 'Not Met'
    END AS CompletionStatus,
    g.Deadline
FROM USER u
JOIN GOAL g ON u.UserID = g.UserID
ORDER BY u.UserID, g.GoalID;


-- ============================================================
-- SECTION 4: 3 VIEWS
-- ============================================================

-- View 1: DailyCalorieSummary
CREATE OR REPLACE VIEW DailyCalorieSummary AS
SELECT
    cal_in.UserID,
    cal_in.MealDate                                          AS Date,
    ROUND(cal_in.TotalCaloriesIn, 2)                         AS TotalCaloriesIn,
    ROUND(COALESCE(cal_out.CaloriesBurned, 0), 2)            AS TotalCaloriesOut
FROM (
    SELECT
        ml.UserID,
        DATE(ml.Timestamp)                        AS MealDate,
        SUM((fi.Calories / 100) * md.Quantity)    AS TotalCaloriesIn
    FROM MEAL_LOG ml
    JOIN MEAL_DETAILS md ON ml.LogID  = md.LogID
    JOIN FOOD_ITEM    fi ON md.FoodID = fi.FoodID
    GROUP BY ml.UserID, DATE(ml.Timestamp)
) AS cal_in
LEFT JOIN (
    SELECT
        ws.UserID,
        ws.Date,
        SUM(wt.MET_Value)
            * (SELECT bl.Weight
               FROM BIOMETRIC_LOG bl
               WHERE bl.UserID = ws.UserID AND bl.Date <= ws.Date
               ORDER BY bl.Date DESC LIMIT 1)
            * (ws.TotalDuration / 60.0) AS CaloriesBurned
    FROM WORKOUT_SESSION ws
    JOIN SESSION_DETAILS sd ON ws.SessionID = sd.SessionID
    JOIN WORKOUT_TYPE    wt ON sd.TypeID    = wt.TypeID
    GROUP BY ws.SessionID, ws.UserID, ws.Date, ws.TotalDuration
) AS cal_out
    ON cal_in.UserID   = cal_out.UserID
   AND cal_in.MealDate = cal_out.Date;

-- View 2: UserGoalStatus
CREATE OR REPLACE VIEW UserGoalStatus AS
SELECT
    u.UserID,
    u.Name,
    g.GoalID,
    g.TargetType                                       AS GoalType,
    g.TargetValue,
    CASE g.TargetType
        WHEN 'Weight' THEN (
            SELECT Weight
            FROM BIOMETRIC_LOG
            WHERE UserID = u.UserID
            ORDER BY Date DESC
            LIMIT 1
        )
        ELSE NULL
    END                                                AS CurrentValue,
    CASE
        WHEN g.GoalStatus = 'Achieved' THEN 'Achieved'
        WHEN g.TargetType = 'Weight' AND (
            SELECT Weight
            FROM BIOMETRIC_LOG
            WHERE UserID = u.UserID
            ORDER BY Date DESC
            LIMIT 1
        ) <= g.TargetValue THEN 'Achieved'
        ELSE 'In Progress'
    END                                                AS Status
FROM USER u
JOIN GOAL g ON u.UserID = g.UserID;

-- View 3: WorkoutFrequency
CREATE OR REPLACE VIEW WorkoutFrequency AS
SELECT
    u.UserID,
    u.Name,
    COUNT(ws.SessionID)  AS WorkoutsThisMonth
FROM USER u
LEFT JOIN WORKOUT_SESSION ws
       ON u.UserID = ws.UserID
      AND MONTH(ws.Date) = MONTH(CURDATE())
      AND YEAR(ws.Date)  = YEAR(CURDATE())
GROUP BY u.UserID, u.Name;


-- ============================================================
-- SECTION 5: 2 STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Procedure 1: LogMeal — inserts into MEAL_LOG and MEAL_DETAILS
DROP PROCEDURE IF EXISTS LogMeal$$
CREATE PROCEDURE LogMeal(
    IN p_UserID   INT,
    IN p_MealType ENUM('Breakfast','Lunch','Dinner','Snack'),
    IN p_FoodID   INT,
    IN p_Quantity DECIMAL(7,2)
)
BEGIN
    DECLARE v_LogID INT;

    -- Insert into MEAL_LOG
    INSERT INTO MEAL_LOG (UserID, Timestamp, MealType)
    VALUES (p_UserID, NOW(), p_MealType);

    -- Get the newly generated LogID
    SET v_LogID = LAST_INSERT_ID();

    -- Insert into MEAL_DETAILS
    INSERT INTO MEAL_DETAILS (LogID, FoodID, Quantity)
    VALUES (v_LogID, p_FoodID, p_Quantity);

    SELECT v_LogID AS NewLogID, 'Meal logged successfully' AS Message;
END$$

-- Procedure 2: UpdateBiometric — inserts a new BIOMETRIC_LOG record
DROP PROCEDURE IF EXISTS UpdateBiometric$$
CREATE PROCEDURE UpdateBiometric(
    IN p_UserID    INT,
    IN p_Weight    DECIMAL(6,2),
    IN p_HeartRate INT
)
BEGIN
    INSERT INTO BIOMETRIC_LOG (UserID, Date, Weight, HeartRate)
    VALUES (p_UserID, CURDATE(), p_Weight, p_HeartRate);

    SELECT LAST_INSERT_ID() AS NewMetricID,
           'Biometric record added' AS Message;
END$$

DELIMITER ;

-- Test Procedure Calls (uncomment to test):
-- CALL LogMeal(1, 'Snack', 4, 80);
-- CALL UpdateBiometric(1, 69.5, 67);


-- ============================================================
-- SECTION 6: TRIGGER
-- ============================================================

DELIMITER $$

DROP TRIGGER IF EXISTS trg_after_biometric_insert$$
CREATE TRIGGER trg_after_biometric_insert
AFTER INSERT ON BIOMETRIC_LOG
FOR EACH ROW
BEGIN
    -- If the new weight is <= any active weight goal for this user, mark it Achieved
    UPDATE GOAL
    SET    GoalStatus = 'Achieved'
    WHERE  UserID     = NEW.UserID
      AND  TargetType = 'Weight'
      AND  NEW.Weight <= TargetValue
      AND  GoalStatus <> 'Achieved';  -- Avoid redundant updates
END$$

DELIMITER ;

-- Test Trigger (inserts a weight of 67.5 for User 1 whose goal is 68 kg → should trigger Achieved)
-- CALL UpdateBiometric(1, 67.5, 66);
-- SELECT GoalStatus FROM GOAL WHERE UserID = 1 AND TargetType = 'Weight';


-- ============================================================
-- SECTION 7: NORMALIZATION PROOF
-- ============================================================

/*
NORMALIZATION PROOF — AI-Enhanced Personal Health Management System
====================================================================

1NF (First Normal Form):
   All tables contain only atomic (indivisible) values in each column and every
   column holds values of a single type. There are no repeating groups or
   multi-valued attributes. For example, the MEAL_DETAILS table breaks what could
   have been a comma-separated list of food items inside MEAL_LOG into individual
   rows — each row uniquely identified by the composite key (LogID, FoodID) with
   a single scalar Quantity value, satisfying 1NF.

2NF (Second Normal Form):
   Every non-key attribute is fully functionally dependent on the entire primary
   key, not just a part of it. In tables with composite primary keys
   (MEAL_DETAILS and SESSION_DETAILS), no partial dependency exists.
   For example, in MEAL_DETAILS the only non-key attribute is Quantity, which
   depends on BOTH LogID AND FoodID together (the quantity of a food item is
   meaningful only in the context of a specific meal log entry). Attributes like
   food Name or Calories belong to FOOD_ITEM, not here — satisfying 2NF.

3NF (Third Normal Form):
   No non-key attribute transitively depends on the primary key through another
   non-key attribute. For example, in WORKOUT_SESSION the attributes Date and
   TotalDuration depend directly on SessionID (the PK). Workout category and
   MET_Value depend on TypeID, which lives in WORKOUT_TYPE — not inside
   WORKOUT_SESSION or SESSION_DETAILS. This eliminates transitive dependencies
   (TypeID → Category would violate 3NF if stored in SESSION_DETAILS), ensuring
   the schema is fully in 3NF.
*/
