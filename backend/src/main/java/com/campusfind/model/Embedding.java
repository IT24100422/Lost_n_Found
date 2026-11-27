package com.campusfind.model;

import jakarta.persistence.*;
import lombok.*;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "embeddings")
public class Embedding {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "item_id", nullable = false)
    private Item item;

    @Column(nullable = false, length = 10000)
    private String vectorData;

    // Manual Getters
    public Long getId() {
        return id;
    }

    public Item getItem() {
        return item;
    }

    public String getVectorData() {
        return vectorData;
    }
}