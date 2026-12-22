import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `Maison ${number}`;

export default {
  copy: {
    groups: {
      overview: "VUE D’ENSEMBLE DU THÈME", ascendant: "ASCENDANT", planets: "PLANÈTES",
      periods: "CHAPITRES DE VIE", houses: "MAISONS", allHouses: "LES 12 MAISONS", signs: "SIGNES DU ZODIAQUE", aspects: "ASPECTS",
    },
    overview: {
      title: "Votre thème natal",
      placements: (count) => `${count} positions astrologiques`,
      reference: (date) => `Date de référence : ${date}`,
      description: (count) => `Votre thème natal présente ${count} positions. Explorez une planète pour voir comment son signe et sa maison façonnent l’expression de ses thèmes.`,
      rising: (sign) => `${sign} se levait à votre naissance.`,
      unverified: "Ajoutez une heure de naissance vérifiée pour voir votre ascendant, vos maisons et vos chapitres de vie.",
    },
    title: {
      planet: (planet, sign) => `${planet} en ${sign}`,
      ascendant: (sign) => `${sign} ascendant`,
      house: (label, sign) => sign ? `${label} en ${sign}` : label,
      aspect: (planet, label) => `${planet} vers ${label}`,
      period: (planet) => `Période de ${planet}`,
    },
    house,
    quarter: (number) => `Quart ${number}`,
    weight: (count) => `${count} ${count === 1 ? "maison" : "maisons"}`,
    strength: (value) => `Intensité : ${({ strong: "forte", moderate: "modérée", weak: "faible", full: "complète", partial: "partielle" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `CHAPITRE DE VIE ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone = false) => {
      const details = `en ${sign}${degree ? ` à ${degree}` : ""}${number ? ` en ${house(number)}` : ""}`;
      return standalone ? `${planet} se situe ${details}.` : `${planet} ${details}`;
    },
    planetMeaning: (subject, manner, houseTheme) =>
      `Vous exprimez ${subject} ${manner}${houseTheme ? `, notamment dans les domaines liés à ${houseTheme}` : ""}.`,
    ascendantPosition: (sign, degree) => `Votre ascendant en ${sign} se trouvait à l’horizon à votre naissance${degree ? `, à ${degree}` : ""}.`,
    ascendantMeaning: (manner) => `Vous avez tendance à aborder les nouvelles situations ${manner}.`,
    ascendantMansion: (mansion, quarter, theme) =>
      `Le point ascendant se trouve dans ${mansion}${quarter ? `, ${quarter.toLowerCase()}` : ""}${theme ? `, une demeure lunaire associée à ${theme}` : ""}.`,
    signMeaning: (sign, manner) => `En astrologie, ${sign} décrit une façon d’exprimer les thèmes planétaires ${manner}.`,
    houseMeaning: (title, theme) => `${title} concerne ${theme}.`,
    occupants: (names, count, aspect) =>
      `${names} ${count === 1 ? "occupe" : "occupent"} ${aspect ? "la maison qui reçoit l’aspect" : "cette maison"}.`,
    emptyHouse: "Cette maison ne contient aucune planète.",
    unlistedPlanets: "Aucune planète répertoriée",
    ruler: (planet, number, occupiedHouse) =>
      `${planet} gouverne cette maison${occupiedHouse ? occupiedHouse === number ? " et se trouve également dans cette même maison" : ` et se trouve en ${house(occupiedHouse)}` : ""}.`,
    aspect: (source, target, count) =>
      `${source} projette ${count ? `un aspect sur ${count} maisons` : "un aspect"} vers ${target}.`,
    aspectMeaning: (planetTheme, houseTheme) => `Ce lien rapproche ${planetTheme} et ${houseTheme}.`,
    period: (planet, vedic, start, end) =>
      `La période ${vedic ? "de Dasha" : "majeure"} de ${planet} s’étend du ${start} au ${end}.`,
    periodMeaning: (theme) => `Cette étape met l’accent sur ${theme}.`,
    periodPlacement: (placement) => `Dans votre thème natal, ${placement}`,
  },
  vocabulary: {
    planets: [
      "votre identité et votre vitalité", "vos émotions et votre sentiment d’appartenance", "l’apprentissage et la communication",
      "vos relations et vos valeurs", "l’élan et l’action", "la croissance et l’apprentissage",
      "le devoir et les limites", "l’indépendance et le changement", "l’imagination et l’intuition",
      "le pouvoir et la transformation", "les nouvelles expériences et l’ambition", "le lâcher-prise et l’introspection",
    ],
    houses: [
      "l’identité, la vitalité et l’orientation personnelle", "les valeurs, la famille, la parole et les ressources",
      "la communication, la fratrie et les compétences pratiques", "le foyer, la famille et la sécurité émotionnelle",
      "la créativité, la romance, le jeu et l’apprentissage", "le travail quotidien, les habitudes de santé et le service",
      "les partenariats, les clients et les accords", "les ressources partagées et la transformation",
      "les croyances, les études supérieures et les longs voyages", "la carrière, le rôle public et les accomplissements",
      "les amis, les communautés et les objectifs à long terme", "le repos, la solitude, les dépenses et les fins",
    ],
    signs: [
      "en faisant le premier pas", "en avançant à un rythme régulier", "en posant des questions et en comparant les idées",
      "en prêtant attention à ce qui est familier et rassurant", "en exprimant ouvertement ce qui compte pour vous",
      "en décomposant les tâches en étapes concrètes", "en évaluant les besoins de chacun",
      "en regardant au-delà des apparences", "en explorant au-delà de ce que vous connaissez déjà",
      "en choisissant un objectif et en établissant un plan", "en remettant en question les habitudes", "en suivant une intuition ou en explorant une image",
    ],
    periods: [
      "l’affirmation de votre propre lumière", "les émotions et le sentiment d’appartenance", "l’apprentissage et la communication",
      "l’amour et l’estime de soi", "le courage et l’action", "la croissance et la sagesse", "la discipline et la patience",
      "l’ambition et les nouvelles expériences", "l’introspection pour trouver des réponses",
    ],
    ascendantMansions: [
      "l’initiative et la réaction rapide", "la responsabilité et les seuils", "le discernement et le raffinement",
      "le soin et une croissance régulière", "la curiosité et la quête de sens", "la recherche et le changement",
      "le renouveau et le retour à l’essentiel", "le soin et une structure fiable", "la perception et l’intégration",
      "l’héritage et la présence", "la créativité et le plaisir", "l’engagement et le soutien mutuel",
      "le savoir-faire et les compétences pratiques", "la conception et l’expression", "l’indépendance et l’adaptabilité",
      "la concentration et l’atteinte des étapes clés", "le lien et la collaboration", "la responsabilité et des limites claires",
      "la recherche et une transformation fondamentale", "la conviction et l’élan", "la persévérance et l’accomplissement",
      "l’écoute et l’apprentissage", "le rythme et la participation", "la recherche et le rétablissement",
      "l’intensité et les principes", "la stabilité et la perspective", "l’orientation et la transition",
    ],
  },
} satisfies ReadingTranslation;
