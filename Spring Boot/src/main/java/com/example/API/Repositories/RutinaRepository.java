package com.example.API.Repositories;

import com.example.API.Entity.Rutina;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

/**
 * Interfaz de persistencia filtrada por usuario para la entidad Rutina.
 * Permite interactuar con rutinas de ejercicios guardadas por las usuarias.
 */
@Repository
public interface RutinaRepository extends JpaRepository<Rutina, Long> {

    /**
     * Recupera todas las rutinas personalizadas que han sido creadas por una usuaria en específico.
     * @param idUsuario ID de la usuaria propietaria de las rutinas.
     * @return Lista con las rutinas asociadas a dicha usuaria.
     */
    List<Rutina> findByIdUsuario(Long idUsuario);
}