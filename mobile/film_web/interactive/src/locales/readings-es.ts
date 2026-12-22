import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `Casa ${number}`;
const ordinal = (number: number) => ({
  1: "primera", 2: "segunda", 3: "tercera", 4: "cuarta", 5: "quinta", 6: "sexta",
  7: "séptima", 8: "octava", 9: "novena", 10: "décima", 11: "undécima", 12: "duodécima",
} as Record<number, string>)[number] ?? `${number}.ª`;

export default {
  copy: {
    groups: {
      overview: "RESUMEN DE LA CARTA", ascendant: "ASCENDENTE", planets: "PLANETAS",
      periods: "ETAPAS DE VIDA", houses: "CASAS", allHouses: "LAS 12 CASAS", signs: "SIGNOS DEL ZODÍACO", aspects: "ASPECTOS",
    },
    overview: {
      title: "Tu carta natal",
      placements: (count) => `${count} posiciones astrales`,
      reference: (date) => `Fecha de referencia: ${date}`,
      description: (count) => `Tu carta natal muestra ${count} posiciones. Explora un planeta para ver cómo su signo y su casa dan forma a la manera en que se expresan sus temas.`,
      rising: (sign) => `${sign} ascendía cuando naciste.`,
      unverified: "Añade una hora de nacimiento verificada para ver tu ascendente, las casas y las etapas de vida.",
    },
    title: {
      planet: (planet, sign) => `${planet} en ${sign}`,
      ascendant: (sign) => `${sign} ascendente`,
      house: (label, sign) => sign ? `${label} en ${sign}` : label,
      aspect: (planet, label) => `${planet} hacia ${label}`,
      period: (planet) => `Periodo de ${planet}`,
    },
    house,
    quarter: (number) => `Cuarto ${number}`,
    weight: (count) => `${count} ${count === 1 ? "casa" : "casas"}`,
    strength: (value) => `Intensidad: ${({ strong: "fuerte", moderate: "moderada", weak: "débil", full: "completa", partial: "parcial" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `ETAPA DE VIDA ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone = false) => {
      const details = `en ${sign}${degree ? ` a ${degree}` : ""}${number ? ` en ${house(number)}` : ""}`;
      return standalone ? `${planet} se encuentra ${details}.` : `${planet} ${details}`;
    },
    planetMeaning: (subject, manner, houseTheme) =>
      `Expresas ${subject} ${manner}${houseTheme ? `, especialmente en asuntos relacionados con ${houseTheme}` : ""}.`,
    ascendantPosition: (sign, degree) => `Tu ascendente en ${sign} estaba en el horizonte cuando naciste${degree ? `, a ${degree}` : ""}.`,
    ascendantMeaning: (manner) => `Tiendes a afrontar las situaciones nuevas ${manner}.`,
    ascendantMansion: (mansion, quarter, theme) =>
      `El punto ascendente cae en ${mansion}${quarter ? `, ${quarter.toLowerCase()}` : ""}${theme ? `, una mansión lunar asociada con ${theme}` : ""}.`,
    signMeaning: (sign, manner) => `En astrología, ${sign} expresa los temas planetarios ${manner}.`,
    houseMeaning: (title, theme) => `${title} abarca ${theme}.`,
    occupants: (names, count, aspect) =>
      `${names} ${count === 1 ? "ocupa" : "ocupan"} ${aspect ? "la casa que recibe el aspecto" : "esta casa"}.`,
    emptyHouse: "Esta casa no tiene planetas.",
    unlistedPlanets: "Sin planetas registrados",
    ruler: (planet, number, occupiedHouse) =>
      `${planet} rige esta casa${occupiedHouse ? occupiedHouse === number ? " y también se encuentra en esta misma casa" : ` y se encuentra en la ${ordinal(occupiedHouse)} casa` : ""}.`,
    aspect: (source, target, count) =>
      `${source} proyecta ${count ? `un aspecto a la ${ordinal(count)} casa` : "un aspecto"} sobre ${target}.`,
    aspectMeaning: (planetTheme, houseTheme) => `Esto conecta ${planetTheme} con ${houseTheme}.`,
    period: (planet, vedic, start, end) =>
      `El periodo ${vedic ? "Dasha" : "principal"} de ${planet} va del ${start} al ${end}.`,
    periodMeaning: (theme) => `Esta etapa pone ${theme} en primer plano.`,
    periodPlacement: (placement) => `En tu carta natal, ${placement}`,
  },
  vocabulary: {
    planets: [
      "tu identidad y vitalidad", "tus emociones y sentido de pertenencia", "el aprendizaje y la comunicación",
      "tus relaciones y valores", "la iniciativa y la acción", "el crecimiento y el aprendizaje",
      "el deber y los límites", "la independencia y el cambio", "la imaginación y la intuición",
      "el poder y la transformación", "las experiencias nuevas y la ambición", "soltar y mirar hacia dentro",
    ],
    houses: [
      "la identidad, la vitalidad y la dirección personal", "los valores, la familia, la palabra y los recursos",
      "la comunicación, los hermanos y las habilidades prácticas", "el hogar, la familia y la seguridad emocional",
      "la creatividad, el romance, el juego y el aprendizaje", "el trabajo cotidiano, los hábitos de salud y el servicio",
      "las relaciones de pareja, los clientes y los acuerdos", "los recursos compartidos y la transformación",
      "las creencias, los estudios superiores y los viajes largos", "la carrera, el papel público y los logros",
      "las amistades, las comunidades y las metas a largo plazo", "el descanso, la soledad, los gastos y los cierres",
    ],
    signs: [
      "al dar el primer paso", "construyendo a un ritmo constante", "haciendo preguntas y comparando ideas",
      "prestando atención a lo familiar y seguro", "expresando abiertamente lo que te importa",
      "dividiendo las tareas en pasos prácticos", "considerando lo que necesita cada persona",
      "mirando bajo la superficie", "explorando más allá de lo que ya conoces", "eligiendo una meta y trazando un plan",
      "cuestionando las formas habituales de hacer las cosas", "siguiendo la intuición o explorando una imagen",
    ],
    periods: [
      "tu propia luz", "el sentir y el sentido de pertenencia", "el aprendizaje y la comunicación", "el amor y la autoestima",
      "el valor y la acción", "el crecimiento y la sabiduría", "la disciplina y la paciencia",
      "la ambición y las experiencias nuevas", "mirar hacia dentro para encontrar respuestas",
    ],
    ascendantMansions: [
      "la iniciativa y la respuesta rápida", "la responsabilidad y los umbrales", "el discernimiento y el refinamiento",
      "el cuidado y el crecimiento constante", "la curiosidad y la búsqueda de sentido", "la indagación y el cambio",
      "la renovación y el regreso a lo esencial", "el cuidado y una estructura fiable", "la percepción y la integración",
      "la herencia y la presencia", "la creatividad y el disfrute", "el compromiso y el apoyo mutuo",
      "el oficio y la habilidad práctica", "el diseño y la expresión", "la independencia y la adaptación",
      "la concentración y el logro de metas", "la conexión y la colaboración", "la responsabilidad y los límites claros",
      "la indagación y el cambio desde los cimientos", "la convicción y el impulso", "la perseverancia y la culminación",
      "la escucha y el aprendizaje", "el ritmo y la participación", "la investigación y la restauración",
      "la intensidad y los principios", "la estabilidad y la perspectiva", "la orientación y la transición",
    ],
  },
} satisfies ReadingTranslation;
