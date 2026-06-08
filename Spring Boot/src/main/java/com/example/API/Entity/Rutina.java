package com.example.API.Entity;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Entidad que representa una plantilla de entrenamiento estructurada por la usuaria.
 * Una rutina actúa como contenedor principal agrupando múltiples ejercicios específicos.
 */
@Entity
@Table(name = "rutinas")
public class Rutina {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private Long idUsuario;

    @Column(nullable = false)
    private String nombre;

    // Al guardar o borrar una rutina se operará en cascada sobre todos sus ejercicios asociados
    // orphanRemoval = true garantiza que si se quita un ejercicio de la lista, se elimina físicamente de la BD.
    @OneToMany(mappedBy = "rutina", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private List<RutinaEjercicio> ejercicios = new ArrayList<>();

    // ==========================================
    // CONSTRUCTORES
    // ==========================================
    public Rutina() {}

    public Rutina(Long idUsuario, String nombre) {
        this.idUsuario = idUsuario;
        this.nombre = nombre;
    }

    /**
     * Metodo de utilidad para gestionar la relación bidireccional de forma segura.
     * Sincroniza tanto la adición del ejercicio en la lista interna de la rutina como
     * el enlace de la rutina dentro del propio objeto ejercicio.
     */
    public void agregarEjercicio(RutinaEjercicio ejercicio) {
        ejercicios.add(ejercicio);
        ejercicio.setRutina(this);
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getIdUsuario() { return idUsuario; }
    public void setIdUsuario(Long idUsuario) { this.idUsuario = idUsuario; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public List<RutinaEjercicio> getEjercicios() { return ejercicios; }
    public void setEjercicios(List<RutinaEjercicio> ejercicios) { this.ejercicios = ejercicios; }
}