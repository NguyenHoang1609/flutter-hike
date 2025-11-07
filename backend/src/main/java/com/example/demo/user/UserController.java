package com.example.demo.user;

import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/v1/users")
public class UserController {
    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @PostMapping
    public ResponseEntity<UserDtos.Response> create(@RequestBody @Validated UserDtos.CreateOrUpdateRequest request) {
        User created = userService.create(request);
        return ResponseEntity.created(URI.create("/api/v1/users/" + created.getId()))
                .body(toResponse(created));
    }

    @GetMapping("/{id}")
    public ResponseEntity<UserDtos.Response> get(@PathVariable Long id) {
        return ResponseEntity.ok(toResponse(userService.getById(id)));
    }

    @GetMapping
    public ResponseEntity<List<UserDtos.Response>> list() {
        return ResponseEntity.ok(userService.list().stream().map(this::toResponse).toList());
    }

    @PutMapping("/{id}")
    public ResponseEntity<UserDtos.Response> update(@PathVariable Long id, @RequestBody UserDtos.CreateOrUpdateRequest request) {
        return ResponseEntity.ok(toResponse(userService.update(id, request)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        userService.delete(id);
        return ResponseEntity.noContent().build();
    }

    private UserDtos.Response toResponse(User user) {
        UserDtos.Response r = new UserDtos.Response();
        r.id = user.getId();
        r.username = user.getUsername();
        r.role = user.getRole();
        r.createdAt = user.getCreatedAt();
        return r;
    }
}


