package com.example.demo.observation;

import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/v1/observations")
public class ObservationController {
    private final ObservationService observationService;

    public ObservationController(ObservationService observationService) {
        this.observationService = observationService;
    }

    @PostMapping
    public ResponseEntity<ObservationDtos.Response> create(@RequestBody @Validated ObservationDtos.CreateOrUpdateRequest request) {
        Observation created = observationService.create(request);
        return ResponseEntity.created(URI.create("/api/v1/observations/" + created.getId()))
                .body(toResponse(created));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ObservationDtos.Response> get(@PathVariable Long id) {
        return ResponseEntity.ok(toResponse(observationService.getById(id)));
    }

    @GetMapping
    public ResponseEntity<List<ObservationDtos.Response>> list(@RequestParam(value = "hikeId", required = false) Long hikeId) {
        List<Observation> list = observationService.list(hikeId);
        return ResponseEntity.ok(list.stream().map(this::toResponse).toList());
    }

    @PutMapping("/{id}")
    public ResponseEntity<ObservationDtos.Response> update(@PathVariable Long id, @RequestBody ObservationDtos.CreateOrUpdateRequest request) {
        return ResponseEntity.ok(toResponse(observationService.update(id, request)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        observationService.delete(id);
        return ResponseEntity.noContent().build();
    }

    private ObservationDtos.Response toResponse(Observation o) {
        ObservationDtos.Response r = new ObservationDtos.Response();
        r.id = o.getId();
        r.hikeId = o.getHike() != null ? o.getHike().getId() : null;
        r.observationText = o.getObservationText();
        r.timeObserved = o.getTimeObserved();
        r.comments = o.getComments();
        return r;
    }
}


