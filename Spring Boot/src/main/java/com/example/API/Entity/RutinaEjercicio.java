package com.example.API.Entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;

/**
 * Entidad intermedia que representa un ejercicio configurado dentro de una rutina específica.
 * Guarda los parámetros objetivo preestablecidos (series, repeticiones y peso planeado).
 */
@Entity
@Table(name = "rutina_ejercicios")
public class RutinaEjercicio {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String idEjercicioExterno; // ID de ExerciseDB

    @Column(nullable = false)
    private String nombreEjercicio; // Nombre guardado en caché interna

    @Column(nullable = false)
    private int series;

    @Column(nullable = false)
    private int repeticiones;

    @Column(nullable = false)
    private double peso;

    @ManyToOne
    @JoinColumn(name = "rutina_id", nullable = false)
    @JsonIgnore // Evita bucles infinitos al serializar a JSON
    private Rutina rutina;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public RutinaEjercicio() {}

    public RutinaEjercicio(String idEjercicioExterno, String nombreEjercicio, int series, int repeticiones, double peso) {
        this.idEjercicioExterno = idEjercicioExterno;
        this.nombreEjercicio = nombreEjercicio;
        this.series = series;
        this.repeticiones = repeticiones;
        this.peso = peso;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getIdEjercicioExterno() { return idEjercicioExterno; }
    public void setIdEjercicioExterno(String idEjercicioExterno) { this.idEjercicioExterno = idEjercicioExterno; }

    public String getNombreEjercicio() { return nombreEjercicio; }
    public void setNombreEjercicio(String nombreEjercicio) { this.nombreEjercicio = nombreEjercicio; }

    public int getSeries() { return series; }
    public void setSeries(int series) { this.series = series; }

    public int getRepeticiones() { return repeticiones; }
    public void setRepeticiones(int repeticiones) { this.repeticiones = repeticiones; }

    public double getPeso() { return peso; }
    public void setPeso(double peso) { this.peso = peso; }

    public Rutina getRutina() { return rutina; }
    public void setRutina(Rutina rutina) { this.rutina = rutina; }
}