package com.example.API.DTO;

import java.time.LocalDateTime;

/**
 * DTO que representa los datos específicos de una serie realizada en un entrenamiento.
 * A diferencia del progreso general por ejercicio, este registra el detalle exacto por serie
 * incluyendo la marca de tiempo y las repeticiones ejecutadas junto a su fase correspondiente.
 */
public class ProgresoSerieDTO {
    private LocalDateTime fecha;
    private double peso;
    private int repeticiones;
    private String faseCiclo;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public ProgresoSerieDTO(LocalDateTime fecha, double peso, int repeticiones, String faseCiclo) {
        this.fecha = fecha;
        this.peso = peso;
        this.repeticiones = repeticiones;
        this.faseCiclo = faseCiclo;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public LocalDateTime getFecha() { return fecha; }
    public double getPeso() { return peso; }
    public int getRepeticiones() { return repeticiones; }
    public String getFaseCiclo() { return faseCiclo; }
}