package com.example.demo.hike;

import com.example.demo.user.User;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "Hikes")
public class Hike {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    private String name;
    private String location;
    private LocalDate date;
    @Column(name = "parking_available")
    private String parkingAvailable;
    @Column(name = "length_km")
    private Double lengthKm;
    private String difficulty;
    @Column(columnDefinition = "TEXT")
    private String description;
    @Column(name = "terrain_type")
    private String terrainType;
    @Column(name = "weather_forecast")
    private String weatherForecast;
    @Column(name = "elevation_gain_m")
    private Double elevationGainM;
    @Column(name = "average_duration_hr")
    private Double averageDurationHr;
    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
    @Column(name = "updated_at", insertable = false)
    private LocalDateTime updatedAt;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public LocalDate getDate() { return date; }
    public void setDate(LocalDate date) { this.date = date; }
    public String getParkingAvailable() { return parkingAvailable; }
    public void setParkingAvailable(String parkingAvailable) { this.parkingAvailable = parkingAvailable; }
    public Double getLengthKm() { return lengthKm; }
    public void setLengthKm(Double lengthKm) { this.lengthKm = lengthKm; }
    public String getDifficulty() { return difficulty; }
    public void setDifficulty(String difficulty) { this.difficulty = difficulty; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getTerrainType() { return terrainType; }
    public void setTerrainType(String terrainType) { this.terrainType = terrainType; }
    public String getWeatherForecast() { return weatherForecast; }
    public void setWeatherForecast(String weatherForecast) { this.weatherForecast = weatherForecast; }
    public Double getElevationGainM() { return elevationGainM; }
    public void setElevationGainM(Double elevationGainM) { this.elevationGainM = elevationGainM; }
    public Double getAverageDurationHr() { return averageDurationHr; }
    public void setAverageDurationHr(Double averageDurationHr) { this.averageDurationHr = averageDurationHr; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }
}


