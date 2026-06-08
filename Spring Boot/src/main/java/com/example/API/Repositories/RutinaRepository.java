package com.example.API.Repositories;

import com.example.API.Entity.Rutina;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

//interfaz de persistencia filtrada por usuario
@Repository
public interface RutinaRepository extends JpaRepository<Rutina, Long> {
    List<Rutina> findByIdUsuario(Long idUsuario);
}