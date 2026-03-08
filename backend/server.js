const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());

// Configure PostgreSQL connection (Cloud SQL parameters passed via ENV)
const pool = new Pool({
  user: process.env.DB_USER || 'postgres',
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'prospecto',
  password: process.env.DB_PASSWORD || 'password',
  port: process.env.DB_PORT || 5432,
});

app.post('/api/profile/save', async (req, res) => {
  const {
      user_id, name, school, grade, graduation_year, gpa, intended_major,
      family_income, financial_need, extracurriculars, leadership_roles,
      personal_story, leadership_essay, community_impact, career_goals
  } = req.body;

  try {
    const upsertQuery = `
      INSERT INTO user_profiles (
        user_id, name, school, grade, graduation_year, gpa, intended_major,
        family_income, financial_need, extracurriculars, leadership_roles,
        personal_story, leadership_essay, community_impact, career_goals, updated_at
      ) VALUES (
        $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, CURRENT_TIMESTAMP
      )
      ON CONFLICT (user_id) DO UPDATE SET
        name = EXCLUDED.name,
        school = EXCLUDED.school,
        grade = EXCLUDED.grade,
        graduation_year = EXCLUDED.graduation_year,
        gpa = EXCLUDED.gpa,
        intended_major = EXCLUDED.intended_major,
        family_income = EXCLUDED.family_income,
        financial_need = EXCLUDED.financial_need,
        extracurriculars = EXCLUDED.extracurriculars,
        leadership_roles = EXCLUDED.leadership_roles,
        personal_story = EXCLUDED.personal_story,
        leadership_essay = EXCLUDED.leadership_essay,
        community_impact = EXCLUDED.community_impact,
        career_goals = EXCLUDED.career_goals,
        updated_at = CURRENT_TIMESTAMP
      RETURNING *;
    `;

    const values = [
        user_id, name, school, grade, graduation_year, gpa, intended_major,
        family_income, financial_need, extracurriculars, leadership_roles,
        personal_story, leadership_essay, community_impact, career_goals
    ];

    const result = await pool.query(upsertQuery, values);
    
    res.status(200).json({
      success: true,
      message: 'Profile saved successfully.',
      profile: result.rows[0]
    });
  } catch (error) {
    console.error('Error saving profile:', error);
    res.status(500).json({ success: false, error: 'Failed to save profile' });
  }
});

app.listen(port, () => {
  console.log(`Server running on port ${port}`);
});
