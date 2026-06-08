package com.example.API.DTO;

import java.time.LocalDate;

/**
 * DTO que consolida el progreso histórico de un ejercicio específico.
 * Mapea la evolución de la fuerza estimada (1RM) y el peso levantado a lo largo del tiempo,
 * permitiendo correlacionar directamente estos datos con la fase del ciclo menstrual en la que ocurrieron.
 */
public class ProgresoEjercicioDTO {
    private LocalDate fecha;
    private Double unRMEstimado;
    private Double peso;
    private String faseCiclo;


    // ==========================================
    // CONSTRUCTORES
    // ==========================================

    public ProgresoEjercicioDTO(LocalDate fecha, Double unRMEstimado, Double peso, String faseCiclo) {
        this.fecha = fecha;
        this.unRMEstimado = unRMEstimado;
        this.peso = peso;
        this.faseCiclo = faseCiclo;
    }

    // ==========================================+
    // GETTERS Y SETTERS
    // ==========================================
    public LocalDate getFecha() { return fecha; }
    public Double getUnRMEstimado() { return unRMEstimado; }
    public Double getPeso() { return peso; }
    public String getFaseCiclo() { return faseCiclo; }

}