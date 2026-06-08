package com.example.API.Repositories;

import com.example.API.Entity.Periodo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;


//La interfaz se encarga de hacer de puente entre SpringBoot y Sql
@Repository
public interface PeriodoRepository extends JpaRepository<Periodo, Long> {

    /**
     * Busca todos los periodos registrados de un usuario específico
     * ordenados cronológicamente por su fecha de inicio.
     * Este metodo permite hacer consultas directas o limpiar el historial de forma segmentada más adelante.
     */

    List<Periodo> findByUsuarioIdOrderByFechaInicioAsc(Long usuarioId);

}
