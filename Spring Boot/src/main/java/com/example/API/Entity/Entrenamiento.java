package com.example.API.Entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * Entidad que representa el registro histórico de un ejercicio realizado por una usuaria.
 * Almacena los datos de carga (series, repeticiones, peso) y los vincula con la fase
 * del ciclo menstrual y el grupo muscular para análisis posteriores de rendimiento y recuperación.
 */
@Entity
@Table(name = "entrenamientos")
public class Entrenamiento {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long idUsuario;

    @Column(nullable = false)
    private String idEjercicioExterno;

    @Column(nullable = false)
    private String nombreEjercicio;

    private Long idRutina;
    private String nombreRutina;

    @Column(nullable = false)
    private int series;

    @Column(nullable = false)
    private int repeticiones;

    @Column(nullable = false)
    private double peso;

    @Column(nullable = false)
    private LocalDateTime fecha;

    @Column(nullable = false)
    private String faseCiclo;

    // CAMPOS PARA EL MAPA DE RECUPERACIÓN HORMONAL-MUSCULAR
    @Column(nullable = false)
    private String musculoTrabajado; // Guardará valores de la API: "quads", "glutes", "pectorals", etc.

    @Column(nullable = false)
    private boolean esFrontal; // true = Vista Frontal, false = Vista Posterior


     //Asigna la fecha y hora actual automáticamente
    @PrePersist
    protected void onCreate() {
        if (this.fecha == null) {
            this.fecha = LocalDateTime.now();
        }
    }

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public Entrenamiento() {}

    public Entrenamiento(Long idUsuario, String idEjercicioExterno, String nombreEjercicio, Long idRutina,
                         String nombreRutina, int series, int repeticiones, double peso, String faseCiclo,
                         String musculoTrabajado, boolean esFrontal, LocalDateTime fecha) {
        this.idUsuario = idUsuario;
        this.idEjercicioExterno = idEjercicioExterno;
        this.nombreEjercicio = nombreEjercicio;
        this.idRutina = idRutina;
        this.nombreRutina = nombreRutina;
        this.series = series;
        this.repeticiones = repeticiones;
        this.peso = peso;
        this.faseCiclo = faseCiclo;
        this.musculoTrabajado = musculoTrabajado;
        this.esFrontal = esFrontal;
        this.fecha = fecha;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getIdUsuario() { return idUsuario; }
    public void setIdUsuario(Long idUsuario) { this.idUsuario = idUsuario; }

    public String getIdEjercicioExterno() { return idEjercicioExterno; }
    public void setIdEjercicioExterno(String idEjercicioExterno) { this.idEjercicioExterno = idEjercicioExterno; }

    public String getNombreEjercicio() { return nombreEjercicio; }
    public void setNombreEjercicio(String nombreEjercicio) { this.nombreEjercicio = nombreEjercicio; }

    public Long getIdRutina() { return idRutina; }
    public void setIdRutina(Long idRutina) { this.idRutina = idRutina; }

    public String getNombreRutina() { return nombreRutina; }
    public void setNombreRutina(String nombreRutina) { this.nombreRutina = nombreRutina; }

    public int getSeries() { return series; }
    public void setSeries(int series) { this.series = series; }

    public int getRepeticiones() { return repeticiones; }
    public void setRepeticiones(int repeticiones) { this.repeticiones = repeticiones; }

    public double getPeso() { return peso; }
    public void setPeso(double peso) { this.peso = peso; }

    public String getFaseCiclo() { return faseCiclo; }
    public void setFaseCiclo(String faseCiclo) { this.faseCiclo = faseCiclo; }

    public LocalDateTime getFecha() { return fecha; }
    public void setFecha(LocalDateTime fecha) { this.fecha = fecha; }

    public String getMusculoTrabajado() { return musculoTrabajado; }
    public void setMusculoTrabajado(String musculoTrabajado) { this.musculoTrabajado = musculoTrabajado; }

    public boolean isEsFrontal() { return esFrontal; }
    public void setEsFrontal(boolean esFrontal) { this.esFrontal = esFrontal; }
}