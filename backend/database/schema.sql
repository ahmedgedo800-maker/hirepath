-- HirePath schema (MySQL 8 / MariaDB 10.5+)
-- شغّله مرة واحدة:  mysql -u root -p hirepath_db < database/schema.sql

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(40) NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'seeker',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS company_profiles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  company_name VARCHAR(190) NOT NULL,
  industry VARCHAR(120) NULL,
  address VARCHAR(255) NULL,
  commercial_register_number VARCHAR(80) NULL,
  tech_center VARCHAR(190) NULL,
  about TEXT NULL,
  website VARCHAR(255) NULL,
  verification_status VARCHAR(20) NOT NULL DEFAULT 'pending',
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS seeker_profiles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  is_student TINYINT NOT NULL DEFAULT 1,
  major VARCHAR(190) NULL,
  graduation_year VARCHAR(10) NULL,
  headline VARCHAR(190) NULL,
  summary TEXT NULL,
  skills TEXT NULL,
  cv_file_name VARCHAR(255) NULL,
  github_url VARCHAR(255) NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS jobs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  company_id INT NOT NULL,
  title VARCHAR(190) NOT NULL,
  description TEXT NULL,
  location VARCHAR(190) NULL,
  work_type VARCHAR(80) NULL,
  experience_level VARCHAR(60) NULL,
  min_salary INT NULL,
  max_salary INT NULL,
  skills TEXT NULL,
  benefits TEXT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (company_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS applications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  job_id INT NOT NULL,
  seeker_id INT NOT NULL,
  cover_letter TEXT NULL,
  github_url VARCHAR(255) NULL,
  experience VARCHAR(60) NULL,
  cv_file_name VARCHAR(255) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'submitted',
  match_score INT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (job_id, seeker_id),
  FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE,
  FOREIGN KEY (seeker_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS bookmarks (
  user_id INT NOT NULL,
  job_id INT NOT NULL,
  PRIMARY KEY (user_id, job_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (job_id) REFERENCES jobs(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS interviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  job_id INT NULL,
  company_id INT NOT NULL,
  seeker_id INT NULL,
  candidate_name VARCHAR(190) NULL,
  title VARCHAR(190) NOT NULL,
  interview_type VARCHAR(80) NULL,
  scheduled_at VARCHAR(40) NOT NULL,
  slot VARCHAR(60) NULL,
  committee VARCHAR(190) NULL,
  description TEXT NULL,
  meeting_link VARCHAR(500) NULL,
  reminded_day TINYINT NOT NULL DEFAULT 0,
  reminded_hour TINYINT NOT NULL DEFAULT 0,
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (company_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS password_resets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(190) NOT NULL,
  otp_hash VARCHAR(255) NOT NULL,
  expires_at BIGINT NOT NULL,
  verified TINYINT NOT NULL DEFAULT 0,
  attempts INT NOT NULL DEFAULT 0,
  used TINYINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type VARCHAR(30) NOT NULL DEFAULT 'general',
  title VARCHAR(190) NOT NULL,
  body TEXT NULL,
  related_id INT NULL,
  is_read TINYINT NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
