package com.example.API.Repositories;


import com.example.API.Entity.Sintomas;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

// Consulta para buscar si la usuaria ya tiene un reporte guardado en el día de hoy.
@Repository
public interface SintomasRepository extends JpaRepository<Sintomas, Long> {
    // Busca si ya existe un registro para ese usuario en la fecha indicada
    Optional<Sintomas> findByIdUsuarioAndFecha(Long idUsuario, LocalDate fecha);
    // Devuelve todos los días registrados por la usuaria, empezando por el más reciente
    List<Sintomas> findByIdUsuarioOrderByFechaDesc(Long idUsuario);
}
