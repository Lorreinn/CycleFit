package com.example.API.Repositories;

import com.example.API.Entity.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

//La interfaz se encarga de todas las operaciones (guardar, buscar, etc) sin escribir códgio sql
@Repository
public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    // Este metodo buscara en MySQL por email para el Login
    Optional<Usuario> findByEmail(String email);
}
