package com.example.API.Services;

import com.example.API.DTO.InformeRendimientoDTO;
import com.example.API.DTO.ProgresoEjercicioDTO;
import com.example.API.DTO.ResumenSesionDTO;
import com.example.API.Entity.Entrenamiento;
import com.example.API.Repositories.EntrenamientoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Servicio encargado de procesar el histórico de entrenamientos de la usuaria.
 * Realiza cálculos estadísticos avanzados para correlacionar el rendimiento físico y
 * la fatiga muscular con las fases del ciclo menstrual.
 */
@Service
public class InformeService {

    @Autowired
    private EntrenamientoRepository entrenamientoRepository;

    /**
     * Calcula el rendimiento relativo de fuerza promedio de la usuaria comparando cada fase
     * del ciclo con su promedio global histórico de fuerza estimada (1RM).
     *
     * @param idUsuario ID de la usuaria bajo análisis.
     * @return Lista de DTOs con los porcentajes de rendimiento e insights por fase.
     */
    public List<InformeRendimientoDTO> generarInformeFuerza(Long idUsuario) {
        List<Entrenamiento> entrenamientos = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario);
        List<InformeRendimientoDTO> informes = new ArrayList<>();

        if (entrenamientos.isEmpty()) return informes;

        // 1. Calcular el 1RM de cada serie individualmente y agrupar los resultados por Fase del Ciclo
        Map<String, List<Double>> unRMEstimadoPorFase = new HashMap<>();

        for (Entrenamiento e : entrenamientos) {

            // Fórmula de Epley para estimar el 1RM (Repetición Máxima Teórica):
            // 1RM = Peso * (1 + Repeticiones / 30.0)
            double unRMEstimado = e.getPeso() * (1 + (e.getRepeticiones() / 30.0));
            // Clasifica el resultado dentro de su fase correspondiente
            unRMEstimadoPorFase
                    .computeIfAbsent(e.getFaseCiclo().toUpperCase(), k -> new ArrayList<>())
                    .add(unRMEstimado);
        }

        // 2. Calcular la media del 1RM global de cada Fase
        Map<String, Double> mediasPorFase = new HashMap<>();
        unRMEstimadoPorFase.forEach((fase, listaDe1RM) -> {
            // Promedio de fuerza de toda la vida útil de registros de la usuaria
            double promedio = listaDe1RM.stream().mapToDouble(val -> val).average().orElse(0.0);
            mediasPorFase.put(fase, promedio);
        });

        // 3. Establecer la Fase Folicular como Línea Base (Línea de rendimiento normal/alto)
        double lineaBaseFolicular = mediasPorFase.getOrDefault("FOLICULAR",
                mediasPorFase.values().stream().mapToDouble(v -> v).average().orElse(1.0));

        // 4. Calcular los porcentajes de desviación para cada fase
        mediasPorFase.forEach((fase, promedioFase) -> {

            // Fórmula de porcentaje de cambio: ((ValorFase - LineaBase) / LineaBase) * 100
            double diferenciaPorcentaje = ((promedioFase - lineaBaseFolicular) / lineaBaseFolicular) * 100;

            // Redondear a 1 decimal
            diferenciaPorcentaje = Math.round(diferenciaPorcentaje * 10.0) / 10.0;

            // Generar el mensaje predictivo dinámico según el resultado
            String mensaje;
            if (fase.equals("FOLICULAR")) {
                mensaje = "Tu fase de fuerza óptima. Úsala para romper récords personales.";
            } else if (diferenciaPorcentaje < 0) {
                mensaje = "Durante tu fase " + fase + " tu rendimiento de fuerza ha bajado un " + Math.abs(diferenciaPorcentaje) + "%. Te recomendamos priorizar la técnica y el descanso.";
            } else {
                mensaje = "Durante tu fase " + fase + " tu rendimiento ha aumentado de manera sustancial un " + diferenciaPorcentaje + "%. ¡Aprovéchalo!";
            }

            informes.add(new InformeRendimientoDTO(fase, diferenciaPorcentaje, mensaje));
        });

        return informes;
    }

    /**
     * Mapea y estructura el progreso histórico lineal de un ejercicio específico en orden cronológico.
     */
    public List<ProgresoEjercicioDTO> obtenerProgresoEjercicio(Long idUsuario, String idEjercicioExterno) {
        return entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario).stream()

                // Filtra para procesar únicamente las series que corresponden al ejercicio solicitado
                .filter(e -> e.getIdEjercicioExterno().equals(idEjercicioExterno))

                // Revertir el orden para que vaya de pasado a presente en la gráfica (X creciente)
                .sorted(Comparator.comparing(Entrenamiento::getFecha))
                .map(e -> {
                    double epley1RM = e.getPeso() * (1 + (e.getRepeticiones() / 30.0));
                    epley1RM = Math.round(epley1RM * 10.0) / 10.0;

                    // Mapea la entidad hacia el DTO que procesará la vista de Flutter
                    return new ProgresoEjercicioDTO(e.getFecha().toLocalDate(), epley1RM, e.getPeso(), e.getFaseCiclo());
                })
                .collect(Collectors.toList());
    }

    /**
     * Genera un resumen analítico completo al finalizar una sesión de entrenamiento, comparando
     * los pesos levantados hoy contra el histórico previo de los mismos ejercicios.
     */
    public ResumenSesionDTO finalizarYCalcularResumenSesion(Long idUsuario, Long idRutina) {
        // 1. Obtener todo el histórico de sets de esta rutina concreta
        List<Entrenamiento> todosLosSets = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario)
                .stream()
                .filter(e -> e.getIdRutina() != null && e.getIdRutina().equals(idRutina))
                .collect(Collectors.toList());

        if (todosLosSets.isEmpty()) {
            return new ResumenSesionDTO(0, 0, 0, "DESCONOCIDA", "¡Primer entrenamiento completado con éxito! Sigue así para empezar a ver tus métricas comparativas.");
        }

        // 2. Agrupar por días de entrenamiento (convertimos LocalDateTime a LocalDate para juntar los sets de un mismo día)
        Map<java.time.LocalDate, List<Entrenamiento>> setsPorDia = todosLosSets.stream()
                .collect(Collectors.groupingBy(e -> e.getFecha().toLocalDate()));

        // Ordenar las fechas de más reciente a más antigua
        List<java.time.LocalDate> fechasOrdenadas = setsPorDia.keySet().stream()
                .sorted(Comparator.reverseOrder())
                .collect(Collectors.toList());

        // Si solo hay un día registrado en la historia, no tenemos un "pasado" directo contra el cual comparar
        if (fechasOrdenadas.size() < 2) {
            String faseActual = todosLosSets.get(0).getFaseCiclo();
            return new ResumenSesionDTO(0, 0, 0, faseActual, "¡Entrenamiento finalizado! Hemos guardado tu base de referencia. La próxima vez compararemos tus fluctuaciones de potencia.");
        }

        // Identificamos los sets de HOY (Sesión Actual) y los de la ÚLTIMA VEZ (Sesión Anterior)
        List<Entrenamiento> setsHoy = setsPorDia.get(fechasOrdenadas.get(0));
        List<Entrenamiento> setsPasado = setsPorDia.get(fechasOrdenadas.get(1));

        String faseCicloHoy = setsHoy.get(0).getFaseCiclo();

        // 3. Calcular el 1RM promedio por ejercicio de HOY
        Map<String, Double> unRMHoyPorEjercicio = calcularMedias1RM(setsHoy);
        // Calcular el 1RM promedio por ejercicio del PASADO
        Map<String, Double> unRMPasadoPorEjercicio = calcularMedias1RM(setsPasado);

        // 4. Comparar ejercicio por ejercicio
        int subidas = 0;
        int bajadas = 0;
        double sumaVariaciones = 0.0;
        int ejerciciosComparados = 0;

        for (String idEjercicio : unRMHoyPorEjercicio.keySet()) {
            if (unRMPasadoPorEjercicio.containsKey(idEjercicio)) {
                double rmHoy = unRMHoyPorEjercicio.get(idEjercicio);
                double rmPasado = unRMPasadoPorEjercicio.get(idEjercicio);

                // Variación porcentual
                double variacion = ((rmHoy - rmPasado) / rmPasado) * 100;
                sumaVariaciones += variacion;
                ejerciciosComparados++;

                if (variacion > 0) subidas++;
                if (variacion < 0) bajadas++;
            }
        }

        double cambioPromedioGlobal = ejerciciosComparados > 0 ? (sumaVariaciones / ejerciciosComparados) : 0.0;
        cambioPromedioGlobal = Math.round(cambioPromedioGlobal * 10.0) / 10.0; // Redondear a 1 decimal

        // 5. Redacción del Insight Clínico-Deportivo inteligente basado en la relación Fuerza-Hormonas
        String mensajeInsight;
        String faseNormalizada = faseCicloHoy.toUpperCase();


        if (cambioPromedioGlobal < 0) {
            // Verificamos si la bajada de rendimiento coincide con las fases de baja energía natural
            if (faseNormalizada.equals("LUTEA") || faseNormalizada.equals("MENSTRUACION") || faseNormalizada.equals("MENSTRUAL")) {
                mensajeInsight = "En este entrenamiento has bajado un " + Math.abs(cambioPromedioGlobal) + "% de fuerza en " + bajadas + " ejercicio(s). " +
                        "No te preocupes, actualmente te encuentras en tu fase " + faseNormalizada + " y es completamente normal biológicamente sentirse más cansada o con menos explosividad. ¡Gran trabajo por no rendirte!";
            } else {
                // Si baja la fuerza en fases de alta energía (Folicular/Ovulatoria), apuntamos a fatiga del SNC o estilo de vida
                mensajeInsight = "En este entrenamiento has bajado un " + Math.abs(cambioPromedioGlobal) + "% de fuerza en " + bajadas + " ejercicio(s). " +
                        "Estando en tu fase " + faseNormalizada + " tu cuerpo debería estar receptivo. Este descenso puede deberse a estrés, mala calidad de sueño o fatiga acumulada. ¡Prioriza tu descanso e hidratación hoy!";
            }

        } else if (cambioPromedioGlobal > 5) {
            // Si el rendimiento ha aumentado, verificamos la fase
            if (faseNormalizada.equals("LUTEA") || faseNormalizada.equals("MENSTRUACION") || faseNormalizada.equals("MENSTRUAL")) {
                // Mensaje de superación en fase de baja energía
                mensajeInsight = "¡Rendimiento extraordinario! Has aumentado tu potencia un " + cambioPromedioGlobal + "% a pesar de estar en tu fase " + faseNormalizada + ". " +
                        "Superar tus marcas en los días de menor energía natural demuestra una fuerza de voluntad y disciplina excepcionales. ¡Eres imparable!";
            } else {
                // Mensaje de récord en fase de alta energía
                mensajeInsight = "¡Increíble rendimiento! Has aumentado de manera significativa tu potencia un " + cambioPromedioGlobal + "% en comparación con la última vez. " +
                        "Estás aprovechando al máximo el entorno hormonal de tu fase " + faseNormalizada + ". ¡A por tus récords!";
            }

        } else {
            // Si el rendimiento se mantiene estable (entre 0% y 5%)
            if (faseNormalizada.equals("LUTEA") || faseNormalizada.equals("MENSTRUACION") || faseNormalizada.equals("MENSTRUAL")) {
                mensajeInsight = "Entrenamiento muy sólido. Has logrado mantener tus niveles de fuerza estables (variación del " + cambioPromedioGlobal + "%) durante tu fase " + faseNormalizada + ". " +
                        "Sostener tu rendimiento cuando el cuerpo naturalmente pide descanso es un gran logro.";
            } else {
                mensajeInsight = "Entrenamiento completado de forma sólida. Has mantenido tus niveles de fuerza estables (variación del " + cambioPromedioGlobal + "%). " +
                        "Tu cuerpo está asimilando bien el trabajo en tu fase " + faseNormalizada + ". ¡Excelente constancia!";
            }
        }

        return new ResumenSesionDTO(cambioPromedioGlobal, bajadas, subidas, faseNormalizada, mensajeInsight);
    }

    /**
     * Revisa el historial de forma descendente, extrae la última rutina ejecutada por la usuaria
     * y realiza los cálculos analíticos de rendimiento correspondientes a dicha rutina.
     */
    public ResumenSesionDTO obtenerUltimoResumenGeneral(Long idUsuario) {
        // 1. Obtener todo el histórico del usuario ordenado por fecha descendente
        List<Entrenamiento> todosLosSets = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario);

        if (todosLosSets.isEmpty()) {
            return new ResumenSesionDTO(0, 0, 0, "DESCONOCIDA",
                    "¡Bienvenida! Registra tu primer entrenamiento para empezar a ver tus métricas analíticas.");
        }

        // 2. Encontrar el idRutina de la sesión más reciente (buscando el primer registro no nulo)
        Long ultimoIdRutina = todosLosSets.stream()
                .map(Entrenamiento::getIdRutina)
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(null);

        if (ultimoIdRutina == null) {
            return new ResumenSesionDTO(0, 0, 0, "DESCONOCIDA",
                    "Registra entrenamientos planificados dentro de una rutina para habilitar tus insights bio-deportivos.");
        }
        // Ejecuta la lógica comparativa sobre la rutina identificada
        return finalizarYCalcularResumenSesion(idUsuario, ultimoIdRutina);
    }

    /**
     * Método privado auxiliar para calcular la fórmula de Epley agrupada y promediada por ejercicio.
     */
    private Map<String, Double> calcularMedias1RM(List<Entrenamiento> sets) {
        Map<String, List<Double>> unRMPorEj = new HashMap<>();
        for (Entrenamiento e : sets) {
            double epley1RM = e.getPeso() * (1 + (e.getRepeticiones() / 30.0));
            unRMPorEj.computeIfAbsent(e.getIdEjercicioExterno(), k -> new ArrayList<>()).add(epley1RM);
        }

        Map<String, Double> medias = new HashMap<>();
        unRMPorEj.forEach((ejId, lista) -> {
            double promedio = lista.stream().mapToDouble(v -> v).average().orElse(0.0);
            medias.put(ejId, promedio);
        });
        return medias;
    }


    /**
     * Genera los puntos de coordenadas de la gráfica agrupados por días del mes solicitado
     * y normalizados basándonos en el rendimiento histórico del ejercicio.
     */
    public List<Map<String, Object>> obtenerDatosGraficaPorMes(Long idUsuario, int mes) {
        List<Entrenamiento> todosLosEntrenamientos = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario);

        if (todosLosEntrenamientos.isEmpty()) return new ArrayList<>();

        // Paso 1: Encontrar el 1RM máximo histórico por cada ejercicio individual de la usuaria
        // Esto sirve como el "100%" de referencia para ese ejercicio
        // y evita saltos caóticos en las gráficas (ej: Prensa vs Sentadilla))
        Map<String, Double> max1RMPorEjercicio = new HashMap<>();
        for (Entrenamiento e : todosLosEntrenamientos) {
            double epley1RM = e.getPeso() * (1 + (e.getRepeticiones() / 30.0));
            max1RMPorEjercicio.merge(e.getIdEjercicioExterno(), epley1RM, Math::max);
        }

        //2: Filtrar los entrenamientos únicamente del mes solicitado (ej: Mayo = 5)
        List<Entrenamiento> filtradosPorMes = todosLosEntrenamientos.stream()
                .filter(e -> e.getFecha().getMonthValue() == mes)
                .collect(Collectors.toList());

        if (filtradosPorMes.isEmpty()) return new ArrayList<>();

        // 3: Agrupar los entrenamientos por el día del mes calendario (1 al 31)
        Map<Integer, List<Entrenamiento>> agrupadosPorDia = filtradosPorMes.stream()
                .collect(Collectors.groupingBy(e -> e.getFecha().getDayOfMonth()));

        List<Map<String, Object>> resultadoGrafica = new ArrayList<>();

        // 4: Calcular el porcentaje de fuerza/rendimiento promedio de cada día
        for (Map.Entry<Integer, List<Entrenamiento>> entrada : agrupadosPorDia.entrySet()) {
            int dia = entrada.getKey();
            List<Entrenamiento> entrenamientosDelDia = entrada.getValue();

            double sumaPorcentajesDelDia = 0.0;

            for (Entrenamiento e : entrenamientosDelDia) {
                // Calcular 1RM actual de la serie
                double current1RM = e.getPeso() * (1 + (e.getRepeticiones() / 30.0));
                // Recuperar el máximo histórico de este ejercicio en concreto
                double maxHistorical1RM = max1RMPorEjercicio.getOrDefault(e.getIdEjercicioExterno(), current1RM);

                // Sacamos el rendimiento relativo: (1RM Actual / 1RM Histórico Máximo) * 100
                double porcentajeSerie = maxHistorical1RM > 0 ? (current1RM / maxHistorical1RM) * 100 : 100;
                sumaPorcentajesDelDia += porcentajeSerie;
            }

            // Promedio del día combinando todas las series/ejercicios ejecutados
            double promedioFuerzaDia = sumaPorcentajesDelDia / entrenamientosDelDia.size();
            promedioFuerzaDia = Math.round(promedioFuerzaDia * 10.0) / 10.0; // Redondear a 1 decimal

            // Obtener la fase del ciclo (utilizamos el string de la primera serie del día)
            String fase = entrenamientosDelDia.get(0).getFaseCiclo();

            // Construir el objeto JSON compatible con el Frontend de Flutter
            Map<String, Object> puntoCoordenada = new HashMap<>();
            puntoCoordenada.put("diaMes", dia);
            puntoCoordenada.put("porcentajeFuerza", promedioFuerzaDia);
            puntoCoordenada.put("fase", fase);

            resultadoGrafica.add(puntoCoordenada);
        }

        // 5: Ordenar los días de menor a mayor (1 al 31) para que Flutter pinte de izquierda a derecha
        resultadoGrafica.sort(Comparator.comparingInt(m -> (int) m.get("diaMes")));

        return resultadoGrafica;
    }

    /**
     * Analiza el tiempo transcurrido desde los últimos estímulos sobre los grupos musculares
     * y aplica un multiplicador dinámico por fase hormonal para estimar las horas de fatiga residuales.
     */
    public List<Map<String, Object>> obtenerEstadoMuscular(Long idUsuario) {
        System.out.println("\n========== 🔍 DEPURACIÓN FATIGA MUSCULAR ==========");
        System.out.println("-> ID Usuario enviado por Flutter: " + idUsuario);

        List<Entrenamiento> entrenamientos = entrenamientoRepository.findByIdUsuarioOrderByFechaDesc(idUsuario);
        System.out.println("-> Series encontradas en la BD para este ID: " + entrenamientos.size());

        // Almacenar el entrenamiento más reciente (por orden desc) de cada músculo trabajado de forma única
        Map<String, Entrenamiento> ultimoEntrenamientoPorMusculo = new HashMap<>();
        for (Entrenamiento e : entrenamientos) {
            String musculo = e.getMusculoTrabajado();
            if (musculo != null && !ultimoEntrenamientoPorMusculo.containsKey(musculo)) {
                ultimoEntrenamientoPorMusculo.put(musculo, e);
            }
        }

        List<Map<String, Object>> resultado = new ArrayList<>();
        for (Map.Entry<String, Entrenamiento> entry : ultimoEntrenamientoPorMusculo.entrySet()) {
            Entrenamiento e = entry.getValue();

            double horasBase = 48.0;
            double multiplicador = 1.0;
            // Modifica el tiempo necesario de recuperación biológica
            // según las tasas de aclaramiento metabólico y daño tisular asociadas a las fluctuaciones hormonales
            if (e.getFaseCiclo() != null) {
                if (e.getFaseCiclo() != null) {
                    switch (e.getFaseCiclo().toUpperCase()) {
                        case "MENSTRUACION":
                        case "MENSTRUAL":
                            multiplicador = 1.2;
                            break;
                        case "FOLICULAR":
                        case "OVULATORIA":
                            multiplicador = 1.0;
                            break;
                        case "LUTEA":
                            multiplicador = 1.4;
                            break;
                    }

                    double horasTotalesNecesarias = horasBase * multiplicador;

                    // Calcular el tiempo exacto que ha transcurrido desde la ejecución del set
                    long minutosPasados = java.time.Duration.between(e.getFecha(), java.time.LocalDateTime.now()).toMinutes();
                    double horasPasadas = minutosPasados / 60.0;
                    double horasRestantes = horasTotalesNecesarias - horasPasadas;

                    System.out.println("   [Músculo: " + e.getMusculoTrabajado() + "]");
                    System.out.println("   |-- Fecha Registro en BD: " + e.getFecha());
                    System.out.println("   |-- Hora Actual Servidor: " + java.time.LocalDateTime.now());
                    System.out.println("   |-- Horas Necesarias: " + horasTotalesNecesarias + " vs Pasadas: " + horasPasadas);
                    System.out.println("   |-- ¿Horas Restantes > 0?: " + horasRestantes + " -> " + (horasRestantes > 0 ? "SÍ (Fatigado)" : "NO (Descansado)"));

                    // Si las horas restantes son mayores a cero, significa que el músculo continúa en su ventana de fatiga
                    if (horasRestantes > 0) {
                        Map<String, Object> mapaMusculo = new HashMap<>();
                        mapaMusculo.put("nombre", e.getMusculoTrabajado());
                        mapaMusculo.put("esFrontal", e.isEsFrontal());
                        mapaMusculo.put("horasRestantes", Math.round(horasRestantes * 10.0) / 10.0);
                        mapaMusculo.put("faseAsociada", e.getFaseCiclo());
                        resultado.add(mapaMusculo);
                    }
                }
            }
            System.out.println("-> Total músculos enviados de vuelta a Flutter: " + resultado.size());
            System.out.println("===================================================\n");
        }
        return resultado;
    }
}