import type { FilmChartPayload } from "./chart";
import type { FilmReading } from "./content";
import { filmPlanetName, filmSignName } from "./film-astrology-names.ts";
import { filmLabels, filmLocale, type FilmLocale } from "./film-locales.ts";

type QuestionCopy = {
  askAbout: (configuration: string) => string;
  ascendant: string;
  house: (number: number) => string;
  position: (subject: string, sign?: string, house?: string) => string;
  lord: (house: string, position: string) => string;
  aspect: (planet: string, house: string) => string;
  mansion: (name: string, pada?: number) => string;
  period: (planet: string, start: string, end: string) => string;
};

const copyByLocale: Record<FilmLocale, QuestionCopy> = {
  en: {
    askAbout: (subject) => `How does ${subject} affect me?`,
    ascendant: "my Ascendant",
    house: (number) => `House ${number}`,
    position: (subject, sign, house) => [subject, sign, house].filter(Boolean).join(" in "),
    lord: (house, position) => `the placement of the ruler of ${house} (${position})`,
    aspect: (planet, house) => `the aspect from ${planet} to ${house}`,
    mansion: (name, pada) => pada ? `${name}, pada ${pada}` : name,
    period: (planet, start, end) => `the ${planet} period from ${start} to ${end}`,
  },
  es: {
    askAbout: (subject) => `¿Cómo me afecta ${subject}?`,
    ascendant: "mi ascendente",
    house: (number) => `casa ${number}`,
    position: (subject, sign, house) => [subject, sign, house].filter(Boolean).join(" en "),
    lord: (house, position) => `la posición del regente de la ${house} (${position})`,
    aspect: (planet, house) => `el aspecto de ${planet} a la ${house}`,
    mansion: (name, pada) => pada ? `${name}, pada ${pada}` : name,
    period: (planet, start, end) => `el período de ${planet} del ${start} al ${end}`,
  },
  fr: {
    askAbout: (subject) => `Quel effet ${subject} peut avoir sur moi ?`,
    ascendant: "mon ascendant",
    house: (number) => `maison ${number}`,
    position: (subject, sign, house) => subject + (sign ? ` en ${sign}` : "") + (house ? ` dans la ${house}` : ""),
    lord: (house, position) => `la position du maître de la ${house} (${position})`,
    aspect: (planet, house) => `l’aspect de ${planet} à la ${house}`,
    mansion: (name, pada) => pada ? `${name}, pada ${pada}` : name,
    period: (planet, start, end) => `la période de ${planet} du ${start} au ${end}`,
  },
  ja: {
    askAbout: (subject) => `${subject}は私にどのような影響を与えますか？`,
    ascendant: "アセンダント",
    house: (number) => `第${number}ハウス`,
    position: (subject, sign, house) => [sign, house, subject].filter(Boolean).join("の"),
    lord: (house, position) => `${house}の支配星の配置（${position}）`,
    aspect: (planet, house) => `${planet}から${house}へのアスペクト`,
    mansion: (name, pada) => pada ? `${name}の第${pada}パーダ` : name,
    period: (planet, start, end) => `${planet}の時期（${start}〜${end}）`,
  },
  ko: {
    askAbout: (subject) => `${subject}의 영향은 제게 어떻게 나타나나요?`,
    ascendant: "상승궁",
    house: (number) => `${number}하우스`,
    position: (subject, sign, house) => sign || house ? `${[sign, house].filter(Boolean).join(" · ")}에 있는 ${subject}` : subject,
    lord: (house, position) => `${house} 주인 행성의 위치(${position})`,
    aspect: (planet, house) => `${planet}에서 ${house}(으)로 향하는 애스펙트`,
    mansion: (name, pada) => pada ? `${name}의 ${pada}번째 파다` : name,
    period: (planet, start, end) => `${planet}의 시기(${start}~${end})`,
  },
  vi: {
    askAbout: (subject) => `${subject} ảnh hưởng đến tôi như thế nào?`,
    ascendant: "Cung Mọc",
    house: (number) => `Nhà ${number}`,
    position: (subject, sign, house) => subject + (sign ? ` ở ${sign}` : "") + (house ? ` tại ${house}` : ""),
    lord: (house, position) => `Vị trí của chủ tinh ${house} (${position})`,
    aspect: (planet, house) => `Góc chiếu từ ${planet} đến ${house}`,
    mansion: (name, pada) => pada ? `${name}, pada ${pada}` : name,
    period: (planet, start, end) => `Giai đoạn ${planet} từ ${start} đến ${end}`,
  },
  zh: {
    askAbout: (subject) => `${subject}会对我有什么影响？`,
    ascendant: "上升点",
    house: (number) => `第${number}宫`,
    position: (subject, sign, house) => sign || house ? `${subject}落在${[sign, house].filter(Boolean).join("、")}` : subject,
    lord: (house, position) => `${house}宫主星的位置（${position}）`,
    aspect: (planet, house) => `${planet}对${house}形成的相位`,
    mansion: (name, pada) => pada ? `${name}第${pada}分位` : name,
    period: (planet, start, end) => `${planet}运势周期（${start}至${end}）`,
  },
};

export function filmReadingQuestion(reading: FilmReading, chart: FilmChartPayload) {
  const locale = filmLocale(chart.locale);
  const copy = copyByLocale[locale];
  const sign = (value: string | undefined) => value && filmSignName(value, locale);
  const planet = (value: string) => filmPlanetName(value, locale);
  const { target } = reading;
  const body = chart.bodies.find(({ id }) => id === target.bodyId);
  const house = target.houseNumber === undefined ? undefined : copy.house(target.houseNumber);

  const configuration = () => {
    switch (target.kind) {
      case "overview": {
        const chartName = filmLabels(locale).chartMode[chart.mode];
        return locale === "en" ? `my ${chartName}` : chartName;
      }
      case "ascendant":
        return copy.position(copy.ascendant, sign(chart.ascendant?.sign));
      case "body": {
        if (!body) break;
        const bodyName = planet(body.planet);
        const mansion = body.nakshatra?.split(" (")[0];
        if (reading.ruleScene === "PLANET_NAKSHATRA" && mansion) {
          return copy.position(bodyName, copy.mansion(mansion, body.pada));
        }
        const placement = copy.position(bodyName, sign(body.sign), body.houseNumber ? copy.house(body.houseNumber) : undefined);
        const ruledHouse = reading.leadTarget?.houseNumber ?? target.houseNumber;
        return reading.ruleScene === "HOUSE_LORD" && ruledHouse ? copy.lord(copy.house(ruledHouse), placement) : placement;
      }
      case "house": {
        const row = chart.houses?.find(({ number }) => number === target.houseNumber);
        if (house) return copy.position(house, sign(row?.sign));
        break;
      }
      case "aspect": {
        const source = body?.planet ?? chart.aspects?.find(({ id }) => id === target.id)?.sourcePlanet;
        if (house && source) return copy.aspect(planet(source), house);
        break;
      }
      case "period": {
        const period = chart.lifePeriods?.[Number(target.id) - 1];
        if (period) return copy.period(planet(period.planet), period.start, period.end);
        break;
      }
      case "nakshatra":
        return copy.mansion(reading.label);
    }
    return reading.label;
  };
  return copy.askAbout(configuration());
}
