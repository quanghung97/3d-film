/** Shared symbolic vocabulary copied from the Remotion generator's pure KB rules. */
export const PLANET_FUNCTION: Record<string, string> = {
  Sun: "identity and vitality",
  Moon: "emotions and belonging",
  Mercury: "learning and communication",
  Venus: "relationships and values",
  Mars: "drive and action",
  Jupiter: "growth and learning",
  Saturn: "duty and boundaries",
  Uranus: "independence and change",
  Neptune: "imagination and intuition",
  Pluto: "power and transformation",
  "North Node": "new experiences and ambition",
  "South Node": "letting go and inward reflection",
  Rahu: "new experiences and ambition",
  Ketu: "letting go and inward reflection",
};

export const HOUSE_THEME: Record<number, string> = {
  1: "identity, vitality and personal direction",
  2: "values, family, speech and resources",
  3: "communication, siblings and practical skills",
  4: "home, family and emotional security",
  5: "creativity, romance, play and learning",
  6: "daily work, health habits and service",
  7: "partnerships, clients and agreements",
  8: "shared resources and transformation",
  9: "beliefs, higher learning and long journeys",
  10: "career, public role and achievement",
  11: "friends, communities and long-term goals",
  12: "rest, solitude, spending and endings",
};

export const HOUSE_ACTION: Record<number, string> = {
  1: "choose how you want to show up in a new situation",
  2: "decide where to put your time and money",
  3: "try a skill in practice or start a useful conversation",
  4: "make space at home for what helps you settle",
  5: "make something for the pleasure of doing it",
  6: "adjust one habit that shapes your working day",
  7: "talk through what each person needs from an agreement",
  8: "say what you are willing to share and what you want to keep",
  9: "test an old assumption against something you are learning",
  10: "choose a result you want to be known for",
  11: "put time into a group or goal that matters to you",
  12: "set aside time to rest and think before your next move",
};

export const SIGN_STYLE: Record<string, string> = {
  Aries: "by taking the first step",
  Taurus: "by building at a steady pace",
  Gemini: "by asking questions and comparing ideas",
  Cancer: "by paying attention to what feels familiar and safe",
  Leo: "by expressing what matters to you openly",
  Virgo: "by breaking things into practical steps",
  Libra: "by weighing what each person needs",
  Scorpio: "by looking beneath the surface",
  Sagittarius: "by exploring beyond what you already know",
  Capricorn: "by choosing a goal and making a plan",
  Aquarius: "by questioning the usual way of doing things",
  Pisces: "by following an intuition or exploring an image",
};

export const PERIOD_THEME: Record<string, string> = {
  Sun: "standing in your own light",
  Moon: "feeling and belonging",
  Mercury: "learning and communication",
  Venus: "love and self-worth",
  Mars: "courage and action",
  Jupiter: "growth and wisdom",
  Saturn: "discipline and patience",
  "North Node": "ambition and new experiences",
  "South Node": "turning inward for answers",
  Rahu: "ambition and new experiences",
  Ketu: "turning inward for answers",
};
