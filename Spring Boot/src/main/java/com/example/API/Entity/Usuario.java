package com.example.API.Entity;
import com.fasterxml.jackson.annotation.JsonManagedReference;
import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.List;
import java.util.ArrayList;

/**
 * Entidad central del sistema que almacena las credenciales, perfiles y la configuración
 * biológica de la usuaria. Sirve para el cálculo dinámico de sus ciclos.
 */
@Entity
@Table(name = "usuarios") //Nombre de la tabla
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY) // Hace que el ID sea Autoincremental en MySQL
    private Long id;

    @Column(nullable = false, length = 100)
    private String nombre;

    @Column(nullable = false, length = 200)
    private String apellidos;


    @Column(nullable = false, unique = true, length = 150) // El email no se puede repetir
    private String email;

    @Column(nullable = false)
    private String password;

    @Column(name = "duracion_ciclo", nullable = false)
    private int duracionCiclo; // Ejemplo: 28 (días promedio del ciclo)

    //Agregamos esta nueva columna para que no haga un calculo estático solo con dos datos y pueda calcular de manera dinámica.
    @Column(name = "fecha_ultimo_periodo", nullable = false)
    private LocalDate fechaUltimoPeriodo; // (AAAA-MM-DD)

    /**
     * Relación uno a muchos con el historial de periodos.
     * @OrderBy garantiza que la BD devuelva la lista ordenada cronológicamente de forma ascendente,
     * dejando el registro más actual de la menstruación al final de la colección de manera automática.
     * @JsonManagedReference coordina la serialización correcta de la relación previniendo bucles infinitos.
     */
    @OneToMany(mappedBy = "usuario", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @OrderBy("fechaInicio ASC")// Nos asegura que el último periodo siempre estará al final de la lista
    @JsonManagedReference
    private List<Periodo> historialPeriodos = new ArrayList<>();

    public List<Periodo> getHistorialPeriodos() { return historialPeriodos; }
    public void setHistorialPeriodos(List<Periodo> historialPeriodos) { this.historialPeriodos = historialPeriodos; }

    // ==========================================
    // CONSTRUCTORES
    // ==========================================

    // Constructor vacío
    public Usuario() {
    }

    // Constructor lleno para que crear usuarios
    public Usuario(String nombre, String apellidos, String email, String password, int duracionCiclo, LocalDate fechaUltimoPeriodo) {
        this.nombre = nombre;
        this.apellidos = apellidos;
        this.email = email;
        this.password = password;
        this.duracionCiclo = duracionCiclo;
        this.fechaUltimoPeriodo = fechaUltimoPeriodo;
        this.historialPeriodos = new ArrayList<>(); // <-- Nos aseguramos de que no sea null
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getApellidos() {
        return apellidos;
    }

    public void setApellidos(String apellidos) {
        this.apellidos = apellidos;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public int getDuracionCiclo() {
        return duracionCiclo;
    }

    public void setDuracionCiclo(int duracionCiclo) {
        this.duracionCiclo = duracionCiclo;
    }

    public LocalDate getFechaUltimoPeriodo() {
        return fechaUltimoPeriodo;
    }

    public void setFechaUltimoPeriodo(LocalDate fechaUltimoPeriodo) {
        this.fechaUltimoPeriodo = fechaUltimoPeriodo;
    }
}
