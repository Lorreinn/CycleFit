package com.example.API.Repositories;

import com.example.API.Entity.Periodo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;


/**
 * Interfaz que se encarga de gestionar la persistencia y operaciones de base de datos y la tabla 'periodos'.
 * Proporciona métodos automatizados para consultar el historial menstrual de las usuarias.
 */
@Repository
public interface PeriodoRepository extends JpaRepository<Periodo, Long> {

    /**
     * Busca todos los periodos registrados de un usuario específico
     * ordenados cronológicamente de forma ascendente por su fecha de inicio.
     * Este metodo permite mapear el historial completo de ciclos para alimentar los algoritmos
     * de predicción hormonal en el Backend.
     * @param usuarioId ID de la entidad Usuario asociada.
     * @return Lista de periodos ordenados desde el más antiguo al más reciente.
     */
    List<Periodo> findByUsuarioIdOrderByFechaInicioAsc(Long usuarioId);

}
