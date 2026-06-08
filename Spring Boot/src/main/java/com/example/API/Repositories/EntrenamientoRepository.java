package com.example.API.Repositories;

import com.example.API.Entity.Entrenamiento;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

/**
 * Repositorio encargado de gestionar la persistencia y operaciones de base de datos
 * para la entidad Entrenamiento. Utiliza JpaRepository para disponer de operaciones CRUD.
 */
@Repository
public interface EntrenamientoRepository extends JpaRepository<Entrenamiento, Long> {

    /**
     * Consulta derivada que genera automáticamente la Query SQL buscando por el campo 'idUsuario'.
     * Además, ordena los registros de manera descendente según su 'fecha'.
     * @param idUsuario Identificador único de la usuaria.
     * @return Lista de entrenamientos realizados por la usuaria, ordenados desde el más reciente.
     */
    List<Entrenamiento> findByIdUsuarioOrderByFechaDesc(Long idUsuario);
}