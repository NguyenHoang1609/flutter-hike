package com.example.demo.hike;

import com.example.demo.user.User;
import com.example.demo.user.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class HikeService {
    private final HikeRepository hikeRepository;
    private final UserRepository userRepository;

    public HikeService(HikeRepository hikeRepository, UserRepository userRepository) {
        this.hikeRepository = hikeRepository;
        this.userRepository = userRepository;
    }

    public Hike create(HikeDtos.CreateOrUpdateRequest request) {
        Hike hike = new Hike();
        apply(hike, request);
        return hikeRepository.save(hike);
    }

    @Transactional(readOnly = true)
    public Hike getById(Long id) {
        return hikeRepository.findById(id).orElseThrow(() -> new IllegalArgumentException("Hike not found"));
    }

    @Transactional(readOnly = true)
    public List<Hike> list() {
        return hikeRepository.findAll();
    }

    @Transactional(readOnly = true)
    public List<Hike> listByUser(Long userId) {
        return hikeRepository.findByUser_Id(userId);
    }

    public Hike update(Long id, HikeDtos.CreateOrUpdateRequest request) {
        Hike hike = getById(id);
        apply(hike, request);
        return hikeRepository.save(hike);
    }

    public void delete(Long id) {
        hikeRepository.deleteById(id);
    }

    private void apply(Hike hike, HikeDtos.CreateOrUpdateRequest request) {
        if (request.userId != null) {
            User user = userRepository.findById(request.userId)
                    .orElseThrow(() -> new IllegalArgumentException("User not found"));
            hike.setUser(user);
        }
        if (request.name != null) hike.setName(request.name);
        if (request.location != null) hike.setLocation(request.location);
        if (request.date != null) hike.setDate(request.date);
        if (request.parkingAvailable != null) hike.setParkingAvailable(request.parkingAvailable);
        if (request.lengthKm != null) hike.setLengthKm(request.lengthKm);
        if (request.difficulty != null) hike.setDifficulty(request.difficulty);
        if (request.description != null) hike.setDescription(request.description);
        if (request.terrainType != null) hike.setTerrainType(request.terrainType);
        if (request.weatherForecast != null) hike.setWeatherForecast(request.weatherForecast);
        if (request.elevationGainM != null) hike.setElevationGainM(request.elevationGainM);
        if (request.averageDurationHr != null) hike.setAverageDurationHr(request.averageDurationHr);
    }
}


