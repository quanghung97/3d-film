import { filmLocale, type FilmLocale } from "./film-locales";

type Labels = {
  upcoming: string;
  back: string;
  topics: string;
  loading: string;
  empty: string;
  failed: string;
  missingScene: string;
  englishStory: string;
  entry: string;
  exact: string;
  exit: string;
  event: string;
};

const labels: Record<FilmLocale, Labels> = {
  en: {
    upcoming: "Upcoming Events", back: "Back", topics: "Story topics", loading: "Loading events…",
    empty: "No stories are available around this time.", failed: "Couldn’t load events for this time.",
    missingScene: "This story has no recorded scene time.", englishStory: "Story and narration in English",
    entry: "Entry", exact: "Exact", exit: "Exit", event: "Event",
  },
  vi: {
    upcoming: "Sự kiện sắp tới", back: "Quay lại", topics: "Chủ đề", loading: "Đang tải sự kiện…",
    empty: "Chưa có bài đọc quanh mốc này.", failed: "Chưa tải được sự kiện cho mốc này.",
    missingScene: "Bài đọc này chưa có mốc thiên văn để dựng phim.", englishStory: "Bài đọc và lời dẫn bằng tiếng Anh",
    entry: "Bắt đầu", exact: "Chính xác", exit: "Kết thúc", event: "Sự kiện",
  },
  es: {
    upcoming: "Próximos eventos", back: "Volver", topics: "Temas", loading: "Cargando eventos…",
    empty: "No hay lecturas cerca de esta fecha.", failed: "No se pudieron cargar los eventos.",
    missingScene: "La lectura no tiene un momento registrado para la escena.", englishStory: "Lectura y narración en inglés",
    entry: "Entrada", exact: "Exacto", exit: "Salida", event: "Evento",
  },
  fr: {
    upcoming: "Événements à venir", back: "Retour", topics: "Sujets", loading: "Chargement des événements…",
    empty: "Aucune lecture autour de cette date.", failed: "Impossible de charger les événements.",
    missingScene: "La lecture n’a pas de date de scène enregistrée.", englishStory: "Lecture et narration en anglais",
    entry: "Entrée", exact: "Exact", exit: "Sortie", event: "Événement",
  },
  ja: {
    upcoming: "今後のイベント", back: "戻る", topics: "トピック", loading: "イベントを読み込み中…",
    empty: "この時刻付近のストーリーはありません。", failed: "イベントを読み込めませんでした。",
    missingScene: "シーンの時刻が記録されていません。", englishStory: "ストーリーとナレーションは英語です",
    entry: "開始", exact: "正確", exit: "終了", event: "イベント",
  },
  ko: {
    upcoming: "다가오는 이벤트", back: "뒤로", topics: "주제", loading: "이벤트를 불러오는 중…",
    empty: "이 시점에 읽을 이야기가 없습니다.", failed: "이벤트를 불러오지 못했습니다.",
    missingScene: "이 이야기에는 장면 시각이 기록되어 있지 않습니다.", englishStory: "이야기와 내레이션은 영어로 제공됩니다",
    entry: "시작", exact: "정확", exit: "종료", event: "이벤트",
  },
  zh: {
    upcoming: "即将发生的事件", back: "返回", topics: "主题", loading: "正在加载事件…",
    empty: "此时段附近暂无解读。", failed: "无法加载此时段的事件。",
    missingScene: "这篇解读暂无已记录的场景时间。", englishStory: "解读和旁白均为英语",
    entry: "开始", exact: "精确", exit: "结束", event: "事件",
  },
};

export const upcomingLabels = (locale: string) => labels[filmLocale(locale)];
