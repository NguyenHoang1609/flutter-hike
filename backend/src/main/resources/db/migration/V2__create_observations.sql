-- Create Observations table
CREATE TABLE
IF NOT EXISTS Observations
(
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  hike_id BIGINT NOT NULL,
  observation_text TEXT NOT NULL,
  time_observed DATETIME NOT NULL,
  comments TEXT NULL,
  CONSTRAINT fk_observations_hike
    FOREIGN KEY
(hike_id)
    REFERENCES Hikes
(id)
    ON
DELETE CASCADE
);


