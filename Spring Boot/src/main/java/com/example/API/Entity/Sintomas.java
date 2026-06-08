package com.example.API.Entity;
import jakarta.persistence.*;
import com.fasterxml.jackson.annotation.JsonFormat;
import java.time.LocalDate;
import java.util.List;

/**
 * Entidad encargada del registro diario de la sintomatologia.
 * Incorpora un índice único compuesto para evitar registros duplicados de un mismo usuario en el mismo día.
 */
@Entity
@Table(name = "sintomas",
        uniqueConstraints = {@UniqueConstraint(columnNames = {"idUsuario", "fecha"})})

public class Sintomas {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long idUsuario;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate fecha;

    @Enumerated(EnumType.STRING)
    private Animo animo;

    private int nivelEnergia;

    /**
     * Mapea una colección de elementos simples (Strings) en una tabla secundaria automática.
     * FetchType.EAGER fuerza la carga inmediata de los síntomas cuando se consulta esta entidad.
     */
    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "usuario_sintomas_lista", joinColumns = @JoinColumn(name = "sintoma_diario_id"))
    @Column(name = "sintoma_nombre")
    private List<String> sintomas;

    // Enums para limitar los estados de ánimo permitidos
    public enum Animo {
        RADIANTE, NEUTRAL, TRISTE, IRRITABLE, CANSADA
    }

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public Sintomas() {}

    public Sintomas(Long idUsuario, LocalDate fecha, Animo animo, int nivelEnergia, List<String> sintomas) {
        this.idUsuario = idUsuario;
        this.fecha = fecha;
        this.animo = animo;
        this.nivelEnergia = nivelEnergia;
        this.sintomas = sintomas;
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getIdUsuario() { return idUsuario; }
    public void setIdUsuario(Long idUsuario) { this.idUsuario = idUsuario; }

    public LocalDate getFecha() { return fecha; }
    public void setFecha(LocalDate fecha) { this.fecha = fecha; }

    public Animo getAnimo() { return animo; }
    public void setAnimo(Animo animo) { this.animo = animo; }

    public int getNivelEnergia() { return nivelEnergia; }
    public void setNivelEnergia(int nivelEnergia) { this.nivelEnergia = nivelEnergia; }

    public List<String> getSintomas() { return sintomas; }
    public void setSintomas(List<String> sintomas) { this.sintomas = sintomas; }
}
