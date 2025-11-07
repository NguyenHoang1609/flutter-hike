package com.example.demo.hike;

import java.time.LocalDate;
import java.time.LocalDateTime;

public class HikeDtos {
    public static class CreateOrUpdateRequest {
        public Long userId;
        public String name;
        public String location;
        public LocalDate date;
        public String parkingAvailable;
        public Double lengthKm;
        public String difficulty;
        public String description;
        public String terrainType;
        public String weatherForecast;
        public Double elevationGainM;
        public Double averageDurationHr;
    }

    public static class Response {
        public Long id;
        public Long userId;
        public String name;
        public String location;
        public LocalDate date;
        public String parkingAvailable;
        public Double lengthKm;
        public String difficulty;
        public String description;
        public String terrainType;
        public String weatherForecast;
        public Double elevationGainM;
        public Double averageDurationHr;
        public LocalDateTime createdAt;
        public LocalDateTime updatedAt;
    }
}


