data base: SQL
-- users
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'admin',
  created_at TIMESTAMP DEFAULT now()
);

-- schools
CREATE TABLE schools (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  district TEXT,
  address TEXT,
  latitude NUMERIC,
  longitude NUMERIC,
  enrollment INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT now()
);

-- students (optional)
CREATE TABLE students (
  id SERIAL PRIMARY KEY,
  school_id INT REFERENCES schools(id) ON DELETE CASCADE,
  grade TEXT,
  gender TEXT,
  status TEXT,
  created_at TIMESTAMP DEFAULT now()
);

-- attendance (aggregated per school, per date, per grade)
CREATE TABLE attendance (
  id SERIAL PRIMARY KEY,
  school_id INT REFERENCES schools(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  grade TEXT,
  enrolled INT,
  present INT,
  created_at TIMESTAMP DEFAULT now(),
  UNIQUE(school_id, date, grade)
);

-- exams (meta)
CREATE TABLE exams (
  id SERIAL PRIMARY KEY,
  school_id INT REFERENCES schools(id) ON DELETE CASCADE,
  exam_date DATE NOT NULL,
  grade TEXT,
  subject TEXT,
  average_score NUMERIC,
  pass_count INT,
  total_count INT,
  created_at TIMESTAMP DEFAULT now()
);

-- resources
CREATE TABLE resources (
  id SERIAL PRIMARY KEY,
  school_id INT REFERENCES schools(id) ON DELETE CASCADE,
  resource_type TEXT NOT NULL, -- e.g., 'textbook', 'computer', 'latrine'
  quantity INT DEFAULT 0,
  notes TEXT,
  last_updated TIMESTAMP DEFAULT now()
);

-- indexes for analytics
CREATE INDEX idx_attendance_school_date ON attendance(school_id, date);
CREATE INDEX idx_exams_school_date ON exams(school_id, exam_date);
INSERT INTO schools (name, district, address, latitude, longitude, enrollment)
VALUES
('St Mary Primary', 'North District', '12 Church St', 9.072264, 7.491302, 450),
('Central Secondary', 'Central District', '5 Market Rd', 9.081999, 7.497000, 820);

-- Attendance sample
INSERT INTO attendance (school_id, date, grade, enrolled, present)
VALUES
(1, '2025-09-01', 'Grade 1', 60, 54),
(1, '2025-09-02', 'Grade 1', 60, 50),
(2, '2025-09-01', 'Grade 10', 120, 110);

-- Exams sample
INSERT INTO exams (school_id, exam_date, grade, subject, average_score, pass_count, total_count)
VALUES
(1, '2025-06-20', 'Grade 6', 'Math', 62.5, 45, 60),
(2, '2025-06-20', 'Grade 10', 'English', 70.2, 90, 120);

-- Resources sample
INSERT INTO resources (school_id, resource_type, quantity)
VALUES
(1, 'textbook', 150),
(2, 'computer', 12);



