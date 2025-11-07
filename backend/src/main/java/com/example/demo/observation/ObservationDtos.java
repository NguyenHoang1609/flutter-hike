package com.example.demo.observation;

import java.time.LocalDateTime;

public class ObservationDtos {
    public static class CreateOrUpdateRequest {
        public Long hikeId;
        public String observationText;
        public LocalDateTime timeObserved;
        public String comments;
    }

    public static class Response {
        public Long id;
        public Long hikeId;
        public String observationText;
        public LocalDateTime timeObserved;
        public String comments;
    }
}


