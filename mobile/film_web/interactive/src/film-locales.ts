const languages = ["en", "es", "fr", "ja", "ko", "vi", "zh"] as const;
export type FilmLocale = typeof languages[number];

export function supportedFilmLocale(value: string): FilmLocale | undefined {
  const base = value.trim().toLowerCase().split(/[-_]/)[0];
  return languages.find((language) => language === base);
}

export const filmLocale = (value: string): FilmLocale => supportedFilmLocale(value) ?? "en";

type FilmLabels = {
  voice: string;
  opening: string;
  overview: string;
  periods: string;
  outro: string;
  overviewFilm: string;
  pending: string;
  retry: string;
  unavailable: string;
  preparing: string;
  play: string;
  withoutVoice: string;
  pause: string;
};

const labels: Record<FilmLocale, FilmLabels> = {
  en: {
    voice: "Voice",
    opening: "Opening", overview: "Your nature", periods: "Your current periods", outro: "Explore further",
    overviewFilm: "Film Overview", pending: "Preparing film…", retry: "Retry film", unavailable: "Film requires a verified chart.",
    preparing: "Preparing narration…", play: "Play film", withoutVoice: "Play without narration", pause: "Pause film",
  },
  es: {
    voice: "Voz",
    opening: "Apertura", overview: "Tu forma de ser", periods: "Tus periodos actuales", outro: "Sigue explorando",
    overviewFilm: "Resumen de la película", pending: "Preparando la película…", retry: "Volver a intentar", unavailable: "La película requiere una carta natal verificada.",
    preparing: "Preparando la narración…", play: "Ver película", withoutVoice: "Ver sin narración", pause: "Pausar película",
  },
  fr: {
    voice: "Voix",
    opening: "Ouverture", overview: "Votre personnalité", periods: "Vos périodes actuelles", outro: "Pour aller plus loin",
    overviewFilm: "Aperçu du film", pending: "Préparation du film…", retry: "Réessayer", unavailable: "Le film nécessite un thème natal vérifié.",
    preparing: "Préparation de la narration…", play: "Voir le film", withoutVoice: "Voir sans narration", pause: "Mettre en pause",
  },
  ja: {
    voice: "音声",
    opening: "オープニング", overview: "あなたの本質", periods: "今の運気の流れ", outro: "さらに深く知る",
    overviewFilm: "フィルムの概要", pending: "フィルムを準備中…", retry: "もう一度試す", unavailable: "フィルムには出生時刻の確認が必要です。",
    preparing: "ナレーションを準備中…", play: "フィルムを再生", withoutVoice: "ナレーションなしで再生", pause: "一時停止",
  },
  ko: {
    voice: "음성",
    opening: "오프닝", overview: "당신의 고유한 성향", periods: "현재의 흐름", outro: "더 깊이 알아보기",
    overviewFilm: "필름 개요", pending: "필름을 준비하는 중…", retry: "다시 시도", unavailable: "필름을 보려면 출생 시간이 확인되어야 합니다.",
    preparing: "내레이션을 준비하는 중…", play: "필름 재생", withoutVoice: "내레이션 없이 재생", pause: "일시 정지",
  },
  vi: {
    voice: "Giọng đọc",
    opening: "Mở đầu", overview: "Chân dung của bạn", periods: "Các giai đoạn hiện tại", outro: "Khám phá thêm",
    overviewFilm: "Film Tổng quan", pending: "Đang tạo phim…", retry: "Thử tạo phim lại", unavailable: "Cần lá số đã xác minh để tạo phim.",
    preparing: "Đang chuẩn bị lời dẫn…", play: "Phát phim", withoutVoice: "Phát không lời dẫn", pause: "Tạm dừng",
  },
  zh: {
    voice: "旁白",
    opening: "开场", overview: "你的性格底色", periods: "你当前的行运阶段", outro: "继续探索",
    overviewFilm: "影片概览", pending: "正在准备影片…", retry: "重新尝试", unavailable: "观看影片需要已验证的出生星盘。",
    preparing: "正在准备旁白…", play: "播放影片", withoutVoice: "无旁白播放", pause: "暂停影片",
  },
};

export const filmLabels = (locale: string) => labels[filmLocale(locale)];
