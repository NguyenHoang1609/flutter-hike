-- Create Users table
CREATE TABLE
IF NOT EXISTS Users
(
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR
(255) UNIQUE NOT NULL,
  password VARCHAR
(255) NOT NULL,
  role ENUM
('user','admin') NOT NULL DEFAULT 'user',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Hikes table
CREATE TABLE
IF NOT EXISTS Hikes
(
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT,
  name VARCHAR
(255),
  location VARCHAR
(255),
  date DATE,
  parking_available VARCHAR
(50),
  length_km DOUBLE,
  difficulty VARCHAR
(50),
  description TEXT,
  terrain_type VARCHAR
(100),
  weather_forecast VARCHAR
(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON
UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_hikes_user
FOREIGN KEY
(user_id) REFERENCES Users
(id) ON
DELETE CASCADE
);


