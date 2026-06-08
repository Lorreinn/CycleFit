package com.example.API.Repositories;

import com.example.API.Entity.Entrenamiento;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

//La interfaz se encarga de añadir una consulta personalizada para obtener el historial filtrado por el ID del usuario.
@Repository
public interface EntrenamientoRepository extends JpaRepository<Entrenamiento, Long> {

    // genera automáticamente la Query SQL buscando por el campo idUsuario
    List<Entrenamiento> findByIdUsuarioOrderByFechaDesc(Long idUsuario);
}