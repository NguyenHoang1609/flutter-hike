package com.example.demo.observation;

import com.example.demo.hike.Hike;
import com.example.demo.hike.HikeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class ObservationService {
    private final ObservationRepository observationRepository;
    private final HikeRepository hikeRepository;

    public ObservationService(ObservationRepository observationRepository, HikeRepository hikeRepository) {
        this.observationRepository = observationRepository;
        this.hikeRepository = hikeRepository;
    }

    public Observation create(ObservationDtos.CreateOrUpdateRequest request) {
        Observation o = new Observation();
        apply(o, request);
        return observationRepository.save(o);
    }

    @Transactional(readOnly = true)
    public Observation getById(Long id) {
        return observationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Observation not found"));
    }

    @Transactional(readOnly = true)
    public List<Observation> list(Long hikeId) {
        if (hikeId != null) {
            return observationRepository.findByHike_Id(hikeId);
        }
        return observationRepository.findAll();
    }

    public Observation update(Long id, ObservationDtos.CreateOrUpdateRequest request) {
        Observation o = getById(id);
        apply(o, request);
        return observationRepository.save(o);
    }

    public void delete(Long id) {
        observationRepository.deleteById(id);
    }

    private void apply(Observation o, ObservationDtos.CreateOrUpdateRequest request) {
        if (request.hikeId == null) {
            throw new IllegalArgumentException("hikeId is required");
        }
        Hike hike = hikeRepository.findById(request.hikeId)
                .orElseThrow(() -> new IllegalArgumentException("Hike not found"));
        o.setHike(hike);
        o.setObservationText(request.observationText);
        o.setTimeObserved(request.timeObserved);
        o.setComments(request.comments);
    }
}


