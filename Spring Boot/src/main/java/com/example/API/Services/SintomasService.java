package com.example.API.Services;

import com.example.API.Entity.Sintomas;
import com.example.API.Repositories.SintomasRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Optional;

/**
 * Servicio encargado de gestionar la lógica relacionada con los síntomas diarios.
 * Permite registrar, actualizar y consultar el historial de síntomas de los usuarios.
 */
@Service
public class SintomasService {

    @Autowired
    private SintomasRepository repository;

    /**
     * Guarda un nuevo registro de síntomas o actualiza uno existente para el mismo usuario y fecha.
     * Si detecta que el usuario ya guardó síntomas hoy, sobreescribe los datos para evitar duplicados.
     * @param nuevoRegistro Objeto con los síntomas y datos enviados por el usuario.
     * @return El objeto Sintomas guardado o actualizado en la base de datos.
     */
    public Sintomas guardarOActualizar(Sintomas nuevoRegistro) {
        // Busca si ya existe un registro previo de este usuario en la misma fecha
        Optional<Sintomas> existente = repository.findByIdUsuarioAndFecha(
                nuevoRegistro.getIdUsuario(),
                nuevoRegistro.getFecha()
        );

        if (existente.isPresent()) {
            //El registro ya existe. Se procede a la actualización
            Sintomas registroActualizar = existente.get();
            // Actualizamos los estados numéricos o de ánimo simples
            registroActualizar.setAnimo(nuevoRegistro.getAnimo());
            registroActualizar.setNivelEnergia(nuevoRegistro.getNivelEnergia());


            // Limpiamos la colección de síntomas antiguos para evitar duplicados o elementos huérfanos
            registroActualizar.getSintomas().clear();
            // Agregamos la nueva lista de síntomas seleccionados por la usuaria en el día
            registroActualizar.getSintomas().addAll(nuevoRegistro.getSintomas());

            return repository.save(registroActualizar);
        } else {
            //No existe registro para hoy. Se guarda el nuevo objeto desde cero
            return repository.save(nuevoRegistro);
        }
    }

    /**
     * Recupera todo el historial de síntomas de una usuaria en orden cronológico inverso.
     * @param idUsuario Identificador único del usuario.
     * @return Lista de síntomas ordenados desde el más reciente al más antiguo.
     */
    public List<Sintomas> obtenerHistorialPorUsuario(Long idUsuario) {
        return repository.findByIdUsuarioOrderByFechaDesc(idUsuario);
    }
}