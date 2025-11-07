package com.example.demo.user;

import java.time.LocalDateTime;

public class UserDtos {
    public static class CreateOrUpdateRequest {
        public String username;
        public String password;
        public String role;
    }

    public static class Response {
        public Long id;
        public String username;
        public String role;
        public LocalDateTime createdAt;
    }
}


