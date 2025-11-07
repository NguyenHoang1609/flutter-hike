package com.example.demo.hike;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface HikeRepository extends JpaRepository<Hike, Long> {
    List<Hike> findByUser_Id(Long userId);
}


