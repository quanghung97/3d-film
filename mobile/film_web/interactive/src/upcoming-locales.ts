import { filmLocale, type FilmLocale } from "./film-locales";
import type { EventTiming } from "./upcoming-events";

type Labels = {
  upcoming: string;
  timing: Record<EventTiming, string>;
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
  illustration: string;
  speedUnit: string;
  magnifiedTrace: string;
  eclipse: Record<"Total" | "Partial" | "Annular" | "Hybrid", string>;
};

const labels: Record<FilmLocale, Labels> = {
  en: {
    upcoming: "Upcoming Events", back: "Back", topics: "Story topics", loading: "Loading events…",
    timing: { just_happened: "Already happened", ongoing: "Happening now", future: "Future" },
    empty: "No stories are available around this time.", failed: "Couldn’t load events for this time.",
    missingScene: "This story has no recorded scene time.", englishStory: "Story and narration in English",
    entry: "Entry", exact: "Exact", exit: "Exit", event: "Event",
    illustration: "Illustration", speedUnit: "°/day", magnifiedTrace: "Enlarged trail",
    eclipse: { Total: "Total", Partial: "Partial", Annular: "Annular", Hybrid: "Hybrid" },
  },
  vi: {
    upcoming: "Sự kiện sắp tới", back: "Quay lại", topics: "Chủ đề", loading: "Đang tải sự kiện…",
    timing: { just_happened: "Đã xảy ra", ongoing: "Đang xảy ra", future: "Tương lai" },
    empty: "Chưa có bài đọc quanh mốc này.", failed: "Chưa tải được sự kiện cho mốc này.",
    missingScene: "Bài đọc này chưa có mốc thiên văn để dựng phim.", englishStory: "Bài đọc và lời dẫn bằng tiếng Anh",
    entry: "Bắt đầu", exact: "Chính xác", exit: "Kết thúc", event: "Sự kiện",
    illustration: "Minh họa", speedUnit: "°/ngày", magnifiedTrace: "Vệt phóng đại",
    eclipse: { Total: "Toàn phần", Partial: "Một phần", Annular: "Hình khuyên", Hybrid: "Lai" },
  },
  es: {
    upcoming: "Próximos eventos", back: "Volver", topics: "Temas", loading: "Cargando eventos…",
    timing: { just_happened: "Ya ocurrió", ongoing: "En curso", future: "Futuro" },
    empty: "No hay lecturas cerca de esta fecha.", failed: "No se pudieron cargar los eventos.",
    missingScene: "La lectura no tiene un momento registrado para la escena.", englishStory: "Lectura y narración en inglés",
    entry: "Entrada", exact: "Exacto", exit: "Salida", event: "Evento",
    illustration: "Ilustración", speedUnit: "°/día", magnifiedTrace: "Trayectoria ampliada",
    eclipse: { Total: "Total", Partial: "Parcial", Annular: "Anular", Hybrid: "Híbrido" },
  },
  fr: {
    upcoming: "Événements à venir", back: "Retour", topics: "Sujets", loading: "Chargement des événements…",
    timing: { just_happened: "Déjà passé", ongoing: "En cours", future: "À venir" },
    empty: "Aucune lecture autour de cette date.", failed: "Impossible de charger les événements.",
    missingScene: "La lecture n’a pas de date de scène enregistrée.", englishStory: "Lecture et narration en anglais",
    entry: "Entrée", exact: "Exact", exit: "Sortie", event: "Événement",
    illustration: "Illustration", speedUnit: "°/jour", magnifiedTrace: "Trajectoire agrandie",
    eclipse: { Total: "Totale", Partial: "Partielle", Annular: "Annulaire", Hybrid: "Hybride" },
  },
  ja: {
    upcoming: "今後のイベント", back: "戻る", topics: "トピック", loading: "イベントを読み込み中…",
    timing: { just_happened: "発生済み", ongoing: "進行中", future: "今後" },
    empty: "この時刻付近のストーリーはありません。", failed: "イベントを読み込めませんでした。",
    missingScene: "シーンの時刻が記録されていません。", englishStory: "ストーリーとナレーションは英語です",
    entry: "開始", exact: "正確", exit: "終了", event: "イベント",
    illustration: "模式図", speedUnit: "°/日", magnifiedTrace: "軌跡を拡大",
    eclipse: { Total: "皆既", Partial: "部分", Annular: "金環", Hybrid: "金環皆既" },
  },
  ko: {
    upcoming: "다가오는 이벤트", back: "뒤로", topics: "주제", loading: "이벤트를 불러오는 중…",
    timing: { just_happened: "이미 발생", ongoing: "진행 중", future: "예정" },
    empty: "이 시점에 읽을 이야기가 없습니다.", failed: "이벤트를 불러오지 못했습니다.",
    missingScene: "이 이야기에는 장면 시각이 기록되어 있지 않습니다.", englishStory: "이야기와 내레이션은 영어로 제공됩니다",
    entry: "시작", exact: "정확", exit: "종료", event: "이벤트",
    illustration: "도식", speedUnit: "°/일", magnifiedTrace: "궤적 확대",
    eclipse: { Total: "개기", Partial: "부분", Annular: "금환", Hybrid: "혼성" },
  },
  zh: {
    upcoming: "即将发生的事件", back: "返回", topics: "主题", loading: "正在加载事件…",
    timing: { just_happened: "已发生", ongoing: "进行中", future: "未来" },
    empty: "此时段附近暂无解读。", failed: "无法加载此时段的事件。",
    missingScene: "这篇解读暂无已记录的场景时间。", englishStory: "解读和旁白均为英语",
    entry: "开始", exact: "精确", exit: "结束", event: "事件",
    illustration: "示意", speedUnit: "°/天", magnifiedTrace: "放大轨迹",
    eclipse: { Total: "全食", Partial: "偏食", Annular: "环食", Hybrid: "全环食" },
  },
};

export const upcomingLabels = (locale: string) => labels[filmLocale(locale)];
