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
  controls: string;
  ask: string;
  chartMode: Record<"vedic" | "western", string>;
  allReadings: string;
  mansions: Record<"vedic" | "western", string>;
  aspects: string;
  sound: string;
  credits: string;
  close: string;
  gestures: string;
  replay: string;
  previous: string;
  next: string;
  speed: string;
  showCaption: string;
  hideCaption: string;
  expandCaption: string;
  compactCaption: string;
  focusView: string;
  filmControls: string;
};

const labels: Record<FilmLocale, FilmLabels> = {
  en: {
    voice: "Voice",
    opening: "Opening", overview: "Your nature", periods: "Your current periods", outro: "Explore further",
    overviewFilm: "Film Overview", pending: "Preparing film…", retry: "Retry film", unavailable: "Film requires a verified chart.",
    preparing: "Preparing narration…", play: "Play film", withoutVoice: "Play without narration", pause: "Pause film",
    controls: "Film controls", ask: "Ask The Priest", chartMode: { vedic: "Vedic chart", western: "Western chart" },
    allReadings: "All readings", aspects: "Aspects", sound: "Sound effects", credits: "Model credits", close: "Close",
    mansions: { vedic: "Nakshatra", western: "Lunar Mansions" },
    gestures: "Drag to rotate · Pinch to zoom", replay: "Replay reading", previous: "Previous reading", next: "Next reading", speed: "Change reading speed",
    showCaption: "Show caption", hideCaption: "Hide caption", expandCaption: "Read full caption", compactCaption: "Show caption preview",
    focusView: "Focus on the scene", filmControls: "Show Film controls",
  },
  es: {
    voice: "Voz",
    opening: "Apertura", overview: "Tu forma de ser", periods: "Tus periodos actuales", outro: "Sigue explorando",
    overviewFilm: "Resumen de la película", pending: "Preparando la película…", retry: "Volver a intentar", unavailable: "La película requiere una carta natal verificada.",
    preparing: "Preparando la narración…", play: "Ver película", withoutVoice: "Ver sin narración", pause: "Pausar película",
    controls: "Controles de la película", ask: "Preguntar a The Priest", chartMode: { vedic: "Carta védica", western: "Carta occidental" },
    allReadings: "Todas las lecturas", aspects: "Aspectos", sound: "Efectos de sonido", credits: "Créditos de los modelos", close: "Cerrar",
    mansions: { vedic: "Nakshatra", western: "Mansiones lunares" },
    gestures: "Arrastra para girar · Pellizca para ampliar", replay: "Repetir lectura", previous: "Lectura anterior", next: "Siguiente lectura", speed: "Cambiar la velocidad de lectura",
    showCaption: "Mostrar el texto", hideCaption: "Ocultar el texto", expandCaption: "Leer el texto completo", compactCaption: "Ver el texto breve",
    focusView: "Centrar la vista en la escena", filmControls: "Mostrar los controles de la película",
  },
  fr: {
    voice: "Voix",
    opening: "Ouverture", overview: "Votre personnalité", periods: "Vos périodes actuelles", outro: "Pour aller plus loin",
    overviewFilm: "Aperçu du film", pending: "Préparation du film…", retry: "Réessayer", unavailable: "Le film nécessite un thème natal vérifié.",
    preparing: "Préparation de la narration…", play: "Voir le film", withoutVoice: "Voir sans narration", pause: "Mettre en pause",
    controls: "Commandes du film", ask: "Consulter The Priest", chartMode: { vedic: "Thème védique", western: "Thème occidental" },
    allReadings: "Toutes les lectures", aspects: "Aspects", sound: "Effets sonores", credits: "Crédits des modèles", close: "Fermer",
    mansions: { vedic: "Nakshatra", western: "Maisons lunaires" },
    gestures: "Glissez pour tourner · Pincez pour zoomer", replay: "Rejouer la lecture", previous: "Lecture précédente", next: "Lecture suivante", speed: "Modifier la vitesse de lecture",
    showCaption: "Afficher le texte", hideCaption: "Masquer le texte", expandCaption: "Lire le texte complet", compactCaption: "Afficher l’aperçu",
    focusView: "Se concentrer sur la scène", filmControls: "Afficher les commandes du film",
  },
  ja: {
    voice: "音声",
    opening: "オープニング", overview: "あなたの本質", periods: "今の運気の流れ", outro: "さらに深く知る",
    overviewFilm: "フィルムの概要", pending: "フィルムを準備中…", retry: "もう一度試す", unavailable: "フィルムには出生時刻の確認が必要です。",
    preparing: "ナレーションを準備中…", play: "フィルムを再生", withoutVoice: "ナレーションなしで再生", pause: "一時停止",
    controls: "フィルムの操作", ask: "The Priest に質問する", chartMode: { vedic: "インド占星術の出生図", western: "西洋占星術の出生図" },
    allReadings: "すべての解説", aspects: "アスペクト", sound: "効果音", credits: "モデルのクレジット", close: "閉じる",
    mansions: { vedic: "ナクシャトラ", western: "月の宿" },
    gestures: "ドラッグで回転 · ピンチで拡大・縮小", replay: "解説をもう一度再生", previous: "前の解説", next: "次の解説", speed: "再生速度を変更",
    showCaption: "解説を表示", hideCaption: "解説を非表示", expandCaption: "解説の全文を読む", compactCaption: "解説のプレビューを表示",
    focusView: "シーンに集中", filmControls: "フィルムの操作を表示",
  },
  ko: {
    voice: "음성",
    opening: "오프닝", overview: "당신의 고유한 성향", periods: "현재의 흐름", outro: "더 깊이 알아보기",
    overviewFilm: "필름 개요", pending: "필름을 준비하는 중…", retry: "다시 시도", unavailable: "필름을 보려면 출생 시간이 확인되어야 합니다.",
    preparing: "내레이션을 준비하는 중…", play: "필름 재생", withoutVoice: "내레이션 없이 재생", pause: "일시 정지",
    controls: "필름 조작", ask: "The Priest에게 질문하기", chartMode: { vedic: "베다 출생 차트", western: "서양 출생 차트" },
    allReadings: "모든 해설", aspects: "각 관계", sound: "효과음", credits: "모델 출처", close: "닫기",
    mansions: { vedic: "낙샤트라", western: "달의 별자리" },
    gestures: "끌어서 회전 · 손가락을 오므려 확대/축소", replay: "해설 다시 재생", previous: "이전 해설", next: "다음 해설", speed: "재생 속도 변경",
    showCaption: "해설 표시", hideCaption: "해설 숨기기", expandCaption: "해설 전문 읽기", compactCaption: "해설 미리보기",
    focusView: "장면에 집중", filmControls: "필름 조작 표시",
  },
  vi: {
    voice: "Giọng đọc",
    opening: "Mở đầu", overview: "Chân dung của bạn", periods: "Các giai đoạn hiện tại", outro: "Khám phá thêm",
    overviewFilm: "Film Tổng quan", pending: "Đang tạo phim…", retry: "Thử tạo phim lại", unavailable: "Cần lá số đã xác minh để tạo phim.",
    preparing: "Đang chuẩn bị lời dẫn…", play: "Phát phim", withoutVoice: "Phát không lời dẫn", pause: "Tạm dừng",
    controls: "Điều khiển Film", ask: "Hỏi The Priest", chartMode: { vedic: "Lá số Vệ Đà", western: "Lá số Tây phương" },
    allReadings: "Tất cả bài đọc", aspects: "Góc chiếu", sound: "Hiệu ứng âm thanh", credits: "Ghi công mô hình", close: "Đóng",
    mansions: { vedic: "Nakshatra", western: "Cung trăng" },
    gestures: "Kéo để xoay · Chụm để thu phóng", replay: "Đọc lại", previous: "Đoạn trước", next: "Đoạn tiếp theo", speed: "Đổi tốc độ đọc",
    showCaption: "Hiện lời bình", hideCaption: "Ẩn lời bình", expandCaption: "Đọc toàn bộ lời bình", compactCaption: "Thu gọn lời bình",
    focusView: "Tập trung vào cảnh", filmControls: "Hiện điều khiển Film",
  },
  zh: {
    voice: "旁白",
    opening: "开场", overview: "你的性格底色", periods: "你当前的行运阶段", outro: "继续探索",
    overviewFilm: "影片概览", pending: "正在准备影片…", retry: "重新尝试", unavailable: "观看影片需要已验证的出生星盘。",
    preparing: "正在准备旁白…", play: "播放影片", withoutVoice: "无旁白播放", pause: "暂停影片",
    controls: "影片控制", ask: "向 The Priest 提问", chartMode: { vedic: "吠陀出生星盘", western: "西洋出生星盘" },
    allReadings: "全部解读", aspects: "相位", sound: "音效", credits: "模型来源", close: "关闭",
    mansions: { vedic: "纳克沙特拉", western: "月宿" },
    gestures: "拖动旋转 · 双指缩放", replay: "重播解读", previous: "上一段解读", next: "下一段解读", speed: "更改播放速度",
    showCaption: "显示解读", hideCaption: "隐藏解读", expandCaption: "阅读完整解读", compactCaption: "显示解读预览",
    focusView: "专注场景", filmControls: "显示影片控制",
  },
};

export const filmLabels = (locale: string) => labels[filmLocale(locale)];
