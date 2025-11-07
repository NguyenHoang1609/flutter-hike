package com.example.demo.hike;

import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/v1/hikes")
public class HikeController {
    private final HikeService hikeService;

    public HikeController(HikeService hikeService) {
        this.hikeService = hikeService;
    }

    @PostMapping
    public ResponseEntity<HikeDtos.Response> create(@RequestBody @Validated HikeDtos.CreateOrUpdateRequest request) {
        Hike created = hikeService.create(request);
        return ResponseEntity.created(URI.create("/api/v1/hikes/" + created.getId()))
                .body(toResponse(created));
    }

    @GetMapping("/{id}")
    public ResponseEntity<HikeDtos.Response> get(@PathVariable Long id) {
        return ResponseEntity.ok(toResponse(hikeService.getById(id)));
    }

    @GetMapping
    public ResponseEntity<List<HikeDtos.Response>> list(@RequestParam(value = "userId", required = false) Long userId) {
        List<Hike> hikes = (userId != null) ? hikeService.listByUser(userId) : hikeService.list();
        return ResponseEntity.ok(hikes.stream().map(this::toResponse).toList());
    }

    @PutMapping("/{id}")
    public ResponseEntity<HikeDtos.Response> update(@PathVariable Long id, @RequestBody HikeDtos.CreateOrUpdateRequest request) {
        return ResponseEntity.ok(toResponse(hikeService.update(id, request)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        hikeService.delete(id);
        return ResponseEntity.noContent().build();
    }

    private HikeDtos.Response toResponse(Hike hike) {
        HikeDtos.Response r = new HikeDtos.Response();
        r.id = hike.getId();
        r.userId = hike.getUser() != null ? hike.getUser().getId() : null;
        r.name = hike.getName();
        r.location = hike.getLocation();
        r.date = hike.getDate();
        r.parkingAvailable = hike.getParkingAvailable();
        r.lengthKm = hike.getLengthKm();
        r.difficulty = hike.getDifficulty();
        r.description = hike.getDescription();
        r.terrainType = hike.getTerrainType();
        r.weatherForecast = hike.getWeatherForecast();
        r.elevationGainM = hike.getElevationGainM();
        r.averageDurationHr = hike.getAverageDurationHr();
        r.createdAt = hike.getCreatedAt();
        r.updatedAt = hike.getUpdatedAt();
        return r;
    }
}


