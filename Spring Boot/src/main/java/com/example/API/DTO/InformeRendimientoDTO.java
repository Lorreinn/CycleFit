package com.example.API.DTO;

/**
 * DTO para enviar a Flutter los resultados de rendimiento a largo plazo.
 * Para pintar gráficas comparativas entre fases y mostrar conclusiones (insights)
 * sobre cómo afecta el ciclo menstrual a la fuerza o resistencia.
 */
public class InformeRendimientoDTO {
    private String fase;
    private double rendimientoRelativoPercentage; // Ej: -8.5 (bajó un 8.5%) o 12.3 (subió un 12.3%)
    private String mensajeInsight;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public InformeRendimientoDTO(String fase, double rendimientoRelativoPercentage, String mensajeInsight) {
        this.fase = fase;
        this.rendimientoRelativoPercentage = rendimientoRelativoPercentage;
        this.mensajeInsight = mensajeInsight;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public String getFase() { return fase; }
    public double getRendimientoRelativoPercentage() { return rendimientoRelativoPercentage; }
    public String getMensajeInsight() { return mensajeInsight; }
}