package com.example.API.DTO;

/**
 * DTO para enviar la información del estado actual del ciclo menstrual de la usuaria.
 * Permite a la interfaz de Flutter renderizar la fase actual, el día del ciclo y
 * un consejo de entrenamiento o salud personalizado.
 */
public class FaseRespuestaDTO {
    private String fase;
    private int diaActual;
    private String consejo;

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public FaseRespuestaDTO(String fase, int diaActual, String consejo) {
        this.fase = fase;
        this.diaActual = diaActual;
        this.consejo = consejo;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public String getFase() { return fase; }
    public void setFase(String fase) { this.fase = fase; }

    public int getDiaActual() { return diaActual; }
    public void setDiaActual(int diaActual) { this.diaActual = diaActual; }

    public String getConsejo() { return consejo; }
    public void setConsejo(String consejo) { this.consejo = consejo; }
}