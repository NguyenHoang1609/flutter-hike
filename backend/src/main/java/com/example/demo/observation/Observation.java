package com.example.demo.observation;

import java.time.LocalDateTime;

import com.example.demo.hike.Hike;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "Observations")
public class Observation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "hike_id", nullable = false)
    private Hike hike;

    @Column(name = "observation_text", columnDefinition = "TEXT", nullable = false)
    private String observationText;

    @Column(name = "time_observed", nullable = false)
    private LocalDateTime timeObserved;

    @Column(name = "comments", columnDefinition = "TEXT")
    private String comments;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Hike getHike() { return hike; }
    public void setHike(Hike hike) { this.hike = hike; }

    public String getObservationText() { return observationText; }
    public void setObservationText(String observationText) { this.observationText = observationText; }

    public LocalDateTime getTimeObserved() { return timeObserved; }
    public void setTimeObserved(LocalDateTime timeObserved) { this.timeObserved = timeObserved; }

    public String getComments() { return comments; }
    public void setComments(String comments) { this.comments = comments; }
}


