package com.example.API.Entity;

import com.fasterxml.jackson.annotation.JsonBackReference;
import jakarta.persistence.*;
import java.time.LocalDate;

/**
 * Entidad que registra las fechas de inicio del periodo menstrual de cada usuaria.
 * Información necesaria para estimar los ciclos y predicciones dinámicas.
 */
@Entity
@Table(name = "periodos")
public class Periodo {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private LocalDate fechaInicio;

    @ManyToOne
    @JoinColumn(name = "usuario_id", nullable = false)
    @JsonBackReference // Evita bucles infinitos en la serialización
    private Usuario usuario;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public Periodo() {}
    public Periodo(LocalDate fechaInicio, Usuario usuario) {
        this.fechaInicio = fechaInicio;
        this.usuario = usuario;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public Long getId() { return id; }
    public LocalDate getFechaInicio() { return fechaInicio; }
    public void setFechaInicio(LocalDate fechaInicio) { this.fechaInicio = fechaInicio; }
    public Usuario getUsuario() { return usuario; }
    public void setUsuario(Usuario usuario) { this.usuario = usuario; }
}