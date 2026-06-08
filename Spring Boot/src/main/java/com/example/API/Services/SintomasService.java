package com.example.API.Services;

import com.example.API.Entity.Sintomas;
import com.example.API.Repositories.SintomasRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

//Aquí gestionamos la lógica de negocio. Si encuentra un registro previo de hoy, lo sobreescribe; si no, crea uno nuevo desde cero.
@Service
public class SintomasService {

    @Autowired
    private SintomasRepository repository;

    public Sintomas guardarOActualizar(Sintomas nuevoRegistro) {
        Optional<Sintomas> existente = repository.findByIdUsuarioAndFecha(
                nuevoRegistro.getIdUsuario(),
                nuevoRegistro.getFecha()
        );

        if (existente.isPresent()) {
            Sintomas registroActualizar = existente.get();
            registroActualizar.setAnimo(nuevoRegistro.getAnimo());
            registroActualizar.setNivelEnergia(nuevoRegistro.getNivelEnergia());


            // Vaciamos los síntomas viejos y añadimos los nuevos elegidos en el día
            registroActualizar.getSintomas().clear();
            registroActualizar.getSintomas().addAll(nuevoRegistro.getSintomas());

            return repository.save(registroActualizar);
        } else {
            return repository.save(nuevoRegistro);
        }
    }
    public List<Sintomas> obtenerHistorialPorUsuario(Long idUsuario) {
        return repository.findByIdUsuarioOrderByFechaDesc(idUsuario);
    }
}