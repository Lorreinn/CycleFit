package com.example.API.DTO;

/**
 * Este objeto transportará las métricas de la sesión recién cerrada
 * y el mensaje dinámico personalizado que Flutter pintará en un cuadro de diálogo.
 * Sirve como feedback inmediato para que la usuaria vea su balance del día.
 */
public class ResumenSesionDTO {
    private double cambioFuerzaPromedio; // Ej: -5.4 o +12.2
    private int ejerciciosConBajada;
    private int ejerciciosConSubida;
    private String faseCiclo;
    private String mensajeInsight;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public ResumenSesionDTO(double cambioFuerzaPromedio, int ejerciciosConBajada, int ejerciciosConSubida, String faseCiclo, String mensajeInsight) {
        this.cambioFuerzaPromedio = cambioFuerzaPromedio;
        this.ejerciciosConBajada = ejerciciosConBajada;
        this.ejerciciosConSubida = ejerciciosConSubida;
        this.faseCiclo = faseCiclo;
        this.mensajeInsight = mensajeInsight;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public double getCambioFuerzaPromedio() { return cambioFuerzaPromedio; }
    public int getEjerciciosConBajada() { return ejerciciosConBajada; }
    public int getEjerciciosConSubida() { return ejerciciosConSubida; }
    public String getFaseCiclo() { return faseCiclo; }
    public String getMensajeInsight() { return mensajeInsight; }
}