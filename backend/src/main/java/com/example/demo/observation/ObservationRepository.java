package com.example.demo.observation;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface ObservationRepository extends JpaRepository<Observation, Long> {
    List<Observation> findByHike_Id(Long hikeId);
}


