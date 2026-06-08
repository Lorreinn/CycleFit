package com.example.API.Repositories;


import com.example.API.Entity.Sintomas;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/**
 * Repositorio para la gestión de la sintomatología y el estado diario de bienestar reportado.
 * Contiene consultas para evitar redundancias de datos en un mismo día.
 */
@Repository
public interface SintomasRepository extends JpaRepository<Sintomas, Long> {

    /**
     * Consulta para buscar si la usuaria ya tiene un reporte de síntomas guardado en una fecha específica.
     * Ayuda al controlador a decidir si debe realizar una actualización (PUT) o una nueva inserción (POST).
     * @param idUsuario ID de la usuaria que reporta.
     * @param fecha Día que se desea comprobar
     * @return Un contenedor Optional que albergará el síntoma si ya existe registro, o vacío en caso contrario.
     */
    Optional<Sintomas> findByIdUsuarioAndFecha(Long idUsuario, LocalDate fecha);

    /**
     * Devuelve el historial completo de los días registrados por la usuaria con sus respectivos estados de ánimo,
     * ordenados de forma cronológica inversa para mostrar un histórico directo en la interfaz.
     * @param idUsuario ID de la usuaria.
     * @return Lista de reportes de síntomas empezando por el más reciente.
     */
    List<Sintomas> findByIdUsuarioOrderByFechaDesc(Long idUsuario);
}
