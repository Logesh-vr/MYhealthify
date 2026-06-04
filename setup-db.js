import pkg from 'pg';
import fs from 'fs';
import dotenv from 'dotenv';

dotenv.config();

const { Pool } = pkg;

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: { rejectUnauthorized: false }
});

async function setupDatabase() {
  const client = await pool.connect();
  
  try {
    console.log('📦 Setting up PostgreSQL database...\n');
    
    // Clean up by dropping tables one by one
    console.log('🧹 Cleaning existing schema...\n');
    
    const drops = [
      'DROP TRIGGER IF EXISTS trg_after_biometric_insert ON biometric_log CASCADE',
      'DROP FUNCTION IF EXISTS check_weight_goal() CASCADE',
      'DROP VIEW IF EXISTS daily_calorie_summary CASCADE',
      'DROP VIEW IF EXISTS user_goal_status CASCADE',
      'DROP VIEW IF EXISTS workout_frequency CASCADE',
      'DROP TABLE IF EXISTS device CASCADE',
      'DROP TABLE IF EXISTS biometric_log CASCADE',
      'DROP TABLE IF EXISTS session_details CASCADE',
      'DROP TABLE IF EXISTS workout_session CASCADE',
      'DROP TABLE IF EXISTS workout_type CASCADE',
      'DROP TABLE IF EXISTS meal_details CASCADE',
      'DROP TABLE IF EXISTS meal_log CASCADE',
      'DROP TABLE IF EXISTS goal CASCADE',
      'DROP TABLE IF EXISTS food_item CASCADE',
      'DROP TABLE IF EXISTS usr CASCADE',
      'DROP TYPE IF EXISTS mealtype_enum CASCADE',
      'DROP TYPE IF EXISTS gender_enum CASCADE'
    ];
    
    for (const drop of drops) {
      try {
        await client.query(drop);
      } catch (e) {
        console.log(`   Note: ${drop.split(' ').slice(0, 4).join(' ')} - ${e.message.substring(0, 40)}`);
      }
    }
    console.log('✅ Cleanup complete\n');
    
    // Read and execute the SQL setup file
    const sql = fs.readFileSync('./setup_postgres.sql', 'utf8');
    
    console.log('⏳ Creating tables and inserting data...\n');
    console.log('DEBUG: SQL file size:', sql.length, 'bytes');
    
    try {
      await client.query(sql);
    } catch (sqlErr) {
      console.error('Error executing SQL:');
      console.error('  Message:', sqlErr.message);
      console.error('  Code:', sqlErr.code);
      console.error('  Position:', sqlErr.position);
      // Print a snippet of the SQL around the error position if available
      if (sqlErr.position) {
        const pos = parseInt(sqlErr.position);
        const start = Math.max(0, pos - 100);
        const end = Math.min(sql.length, pos + 100);
        console.error('  SQL excerpt:', sql.substring(start, end));
      }
      throw sqlErr;
    }
    console.log('✅ All statements executed\n');
    
    // Verify tables were created
    const result = await client.query(`
      SELECT tablename 
      FROM pg_tables 
      WHERE schemaname = 'public'
      ORDER BY tablename;
    `);
    
    // Verify data  
    const userCount = await client.query('SELECT COUNT(*) as count FROM usr');
    const mealCount = await client.query('SELECT COUNT(*) as count FROM meal_log');
    
    console.log('✨ Tables created:');
    result.rows.forEach(row => {
      console.log(`  ✓ ${row.tablename}`);
    });
    
    console.log(`\n📈 Data Summary:`);
    console.log(`  • Users: ${userCount.rows[0].count}`);
    console.log(`  • Meal Logs: ${mealCount.rows[0].count}`);
    
    console.log(`\n✅ Database setup complete with ${result.rows.length} tables`);
    console.log('\n🚀 Start your server:\n');
    console.log('   npm start\n');
    
  } catch (err) {
    console.error('❌ Setup failed:', err.message);
    if (err.detail) console.error('   Details:', err.detail);
    process.exit(1);
  } finally {
    await client.end();
    await pool.end();
  }
}

setupDatabase();
