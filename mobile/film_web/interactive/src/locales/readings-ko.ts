import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `제${number}하우스`;
const topic = (word: string) => {
  const last = word.charCodeAt(word.length - 1);
  const hasFinalConsonant = last >= 0xac00 && last <= 0xd7a3 && (last - 0xac00) % 28 !== 0;
  return `${word}${hasFinalConsonant ? "은" : "는"}`;
};

export default {
  copy: {
    groups: {
      overview: "차트 개요", ascendant: "상승궁", planets: "행성",
      periods: "인생의 장", houses: "하우스", allHouses: "12개 하우스", signs: "황도 12궁", aspects: "어스펙트",
    },
    overview: {
      title: "하늘을 담은 지도",
      placements: (count) => `행성 배치 ${count}개`,
      reference: (date) => `기준일 ${date}`,
      description: (count) => `출생 차트에는 행성 배치가 ${count}개 있습니다. 행성을 선택하면 별자리와 하우스가 그 행성의 주제를 어떻게 드러내는지 살펴볼 수 있습니다.`,
      rising: (sign) => `태어났을 때 상승궁은 ${sign}였습니다.`,
      unverified: "출생 시간을 확인하면 상승궁, 하우스, 인생의 시기를 볼 수 있습니다.",
    },
    title: {
      planet: (planet, sign) => `${sign}의 ${planet}`,
      ascendant: (sign) => `${sign} 상승궁`,
      house: (label, sign) => sign ? `${sign}에 있는 ${label}` : label,
      aspect: (planet, label) => `${planet}에서 ${label}으로 향하는 어스펙트`,
      period: (planet) => `${planet}의 시기`,
    },
    house,
    quarter: (number) => `${number}번째 파다`,
    weight: (count) => `${count}개 하우스`,
    strength: (value) => `강도: ${({ strong: "강함", moderate: "보통", weak: "약함", full: "전체", partial: "부분" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `인생의 장 ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone) => standalone
      ? `${topic(planet)} ${sign}${degree ? ` ${degree}` : ""}에 있습니다${number ? `. ${house(number)}에도 위치합니다` : ""}.`
      : `${sign}의 ${planet}${number ? `(${house(number)})` : ""}`,
    planetMeaning: (subject, manner, houseTheme) =>
      `${subject}의 주제는 ${manner} 드러납니다${houseTheme ? `. 특히 ${houseTheme} 관련 영역에서 두드러집니다` : ""}.`,
    ascendantPosition: (sign, degree) => `태어났을 때 ${sign}가 동쪽 지평선에 떠 있었습니다${degree ? ` (${degree})` : ""}.`,
    ascendantMeaning: (manner) => `새로운 상황에서는 ${manner} 대처하는 경향이 있습니다.`,
    ascendantMansion: (mansion, quarter, theme) =>
      `상승점은 ${mansion}${quarter ? ` ${quarter}` : ""}에 있습니다${theme ? `. 이 나크샤트라와 연관된 주제는 ${theme}입니다` : ""}.`,
    signMeaning: (sign, manner) => `점성술에서는 ${sign}의 상징이 행성의 주제를 ${manner} 표현하는 것과 연결됩니다.`,
    houseMeaning: (title, theme) => `${title}에 해당하는 주제는 ${theme}입니다.`,
    occupants: (names, _count, aspect) => `${aspect ? "받는 하우스" : "이 하우스"}에 위치한 행성: ${names}.`,
    emptyHouse: "이 하우스에는 행성이 없습니다.",
    unlistedPlanets: "표시된 행성이 없습니다",
    ruler: (planet, number, occupiedHouse) =>
      `이 하우스의 주인 행성은 ${planet}입니다${occupiedHouse ? occupiedHouse === number ? `. 같은 ${house(number)}에 위치합니다` : `. ${house(occupiedHouse)}에 위치합니다` : ""}.`,
    aspect: (source, target, count) =>
      `${source}에서 ${target}으로 ${count ? `제${count}하우스 ` : ""}어스펙트가 향합니다.`,
    aspectMeaning: (planetTheme, houseTheme) => `이 어스펙트는 ${planetTheme}과 ${houseTheme}을 연결합니다.`,
    period: (planet, vedic, start, end) =>
      `${planet}의 ${vedic ? "다샤" : "주요 시기"}는 ${start}부터 ${end}까지 이어집니다.`,
    periodMeaning: (theme) => `이 시기에는 ${theme}에 초점이 맞춰집니다.`,
    periodPlacement: (placement) => `출생 차트에서 ${placement}`,
  },
  vocabulary: {
    planets: [
      "정체성과 활력", "감정과 소속감", "배움과 소통", "관계와 가치관",
      "추진력과 행동", "성장과 배움", "책임과 경계", "독립과 변화", "상상력과 직관",
      "힘과 변화", "새로운 경험과 야망", "놓아주기와 내면 성찰",
    ],
    houses: [
      "정체성, 활력, 개인의 방향성", "가치관, 가족, 말, 자원", "소통, 형제자매, 실용 기술",
      "집, 가족, 정서적 안정", "창의성, 연애, 놀이, 배움", "일상 업무, 건강 습관, 봉사",
      "파트너십, 고객, 합의", "공유 자원과 변화", "신념, 고등 교육, 먼 여행",
      "커리어, 사회적 역할, 성취", "친구, 공동체, 장기 목표", "휴식, 고독, 지출, 마무리",
    ],
    signs: [
      "먼저 한 걸음을 내딛는 방식으로", "차근차근 쌓아 가는 방식으로", "질문하고 생각을 비교하는 방식으로",
      "익숙하고 안전하다고 느끼는 것에 주의를 기울이는 방식으로", "중요한 것을 솔직하게 표현하는 방식으로",
      "실용적인 단계로 나누어 접근하는 방식으로", "각자의 필요를 저울질하는 방식으로",
      "표면 아래를 들여다보는 방식으로", "이미 아는 것 너머를 탐색하는 방식으로",
      "목표를 정하고 계획을 세우는 방식으로", "익숙한 방식에 의문을 제기하는 방식으로",
      "직관을 따르거나 떠오르는 이미지를 탐색하는 방식으로",
    ],
    periods: [
      "자신의 빛을 드러내기", "감정과 소속감", "배움과 소통", "사랑과 자기 가치",
      "용기와 행동", "성장과 지혜", "절제와 인내", "야망과 새로운 경험", "답을 찾기 위해 내면을 들여다보기",
    ],
    ascendantMansions: [
      "주도성과 빠른 반응", "책임과 전환점", "분별과 다듬음", "돌봄과 꾸준한 성장", "호기심과 의미 탐색",
      "질문과 변화", "새로움과 본질로의 회귀", "배려와 든든한 기반", "통찰과 통합",
      "유산과 존재감", "창의성과 즐거움", "헌신과 상호 지원", "장인 정신과 실용 기술",
      "설계와 표현", "독립성과 적응력", "집중과 이정표 달성", "연결과 협력",
      "책임과 분명한 경계", "탐구와 근본적인 변화", "확신과 추진력", "인내와 완성",
      "경청과 배움", "리듬과 참여", "연구와 회복", "강렬함과 원칙", "안정감과 관점", "안내와 전환",
    ],
  },
} satisfies ReadingTranslation;
