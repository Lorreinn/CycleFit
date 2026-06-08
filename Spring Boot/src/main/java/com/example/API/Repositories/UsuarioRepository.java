package com.example.API.Repositories;

import com.example.API.Entity.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

/**
 * La interfaz se encarga gestionar la persistencia y operaciones de base de datos
 * sobre la entidad Usuario
 */
@Repository
public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    /**
     * Este metodo buscará en la base de datos registros a través de la columna 'email'.
     * Es una pieza crítica para procesos de seguridad y Autenticación (Login), ya que el correo actúa
     * como el identificador de credencial único en el sistema.
     * @param email Correo electrónico ingresado en la pantalla de inicio de sesión.
     * @return Un Optional que contiene al Usuario si las credenciales coinciden, o vacío si no se encuentra.
     */
    Optional<Usuario> findByEmail(String email);
}
