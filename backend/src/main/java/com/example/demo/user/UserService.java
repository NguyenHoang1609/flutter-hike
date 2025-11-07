package com.example.demo.user;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class UserService {
    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    public User create(UserDtos.CreateOrUpdateRequest request) {
        if (userRepository.existsByUsername(request.username)) {
            throw new IllegalArgumentException("Username already exists");
        }
        User user = new User();
        user.setUsername(request.username);
        user.setPassword(request.password);
        user.setRole(request.role != null ? request.role : "user");
        return userRepository.save(user);
    }

    @Transactional(readOnly = true)
    public User getById(Long id) {
        return userRepository.findById(id).orElseThrow(() -> new IllegalArgumentException("User not found"));
    }

    @Transactional(readOnly = true)
    public List<User> list() {
        return userRepository.findAll();
    }

    public User update(Long id, UserDtos.CreateOrUpdateRequest request) {
        User user = getById(id);
        if (request.username != null && !request.username.equals(user.getUsername())) {
            if (userRepository.existsByUsername(request.username)) {
                throw new IllegalArgumentException("Username already exists");
            }
            user.setUsername(request.username);
        }
        if (request.password != null) {
            user.setPassword(request.password);
        }
        if (request.role != null) {
            user.setRole(request.role);
        }
        return userRepository.save(user);
    }

    public void delete(Long id) {
        userRepository.deleteById(id);
    }
}


