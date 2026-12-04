import { filmLocale, type FilmLocale } from "./film-locales";

type Labels = {
  sky: string;
  chart: string;
  now: string;
  dateTime: string;
  options: string;
  chooseTime: string;
  timeline: string;
  play: string;
  pause: string;
  speed: string;
  exact: string;
  interpolated: string;
  loading: string;
  failed: string;
  retained: string;
  invalidTime: string;
  retry: string;
  planet: string;
  latitude: string;
  distance: string;
  direct: string;
  retrograde: string;
};

const labels: Record<FilmLocale, Labels> = {
  en: {
    sky: "Sky", chart: "Birth chart", now: "Now", dateTime: "Local date and time", options: "Time and celestial bodies",
    chooseTime: "Go", timeline: "Sky timeline", play: "Play", pause: "Pause", speed: "1 day/s",
    exact: "Calculated", interpolated: "Interpolated", loading: "Loading sky positions…",
    failed: "Couldn’t load sky positions.", retained: "Couldn’t load new positions. The loaded range is still available.",
    invalidTime: "Choose a valid local time in the supported years (1800–2399).",
    retry: "Retry", planet: "Celestial body", latitude: "Latitude", distance: "Distance",
    direct: "Direct", retrograde: "Retrograde",
  },
  vi: {
    sky: "Bầu trời", chart: "Lá số", now: "Bây giờ", dateTime: "Ngày giờ địa phương", options: "Ngày giờ và thiên thể",
    chooseTime: "Xem", timeline: "Dòng thời gian bầu trời", play: "Phát", pause: "Tạm dừng", speed: "1 ngày/giây",
    exact: "Tính trực tiếp", interpolated: "Nội suy", loading: "Đang tải vị trí thiên thể…",
    failed: "Chưa tải được vị trí thiên thể.", retained: "Chưa tải được vị trí mới. Bạn vẫn có thể xem đoạn đã tải.",
    invalidTime: "Chọn giờ địa phương hợp lệ trong khoảng năm 1800–2399.",
    retry: "Thử lại", planet: "Thiên thể", latitude: "Vĩ độ", distance: "Khoảng cách",
    direct: "Thuận hành", retrograde: "Nghịch hành",
  },
  es: {
    sky: "Cielo", chart: "Carta natal", now: "Ahora", dateTime: "Fecha y hora locales", options: "Fecha, hora y cuerpos celestes",
    chooseTime: "Ir", timeline: "Cronología del cielo", play: "Reproducir", pause: "Pausar", speed: "1 día/s",
    exact: "Calculado", interpolated: "Interpolado", loading: "Cargando posiciones celestes…",
    failed: "No se pudieron cargar las posiciones.", retained: "No se pudieron cargar las nuevas posiciones. El intervalo anterior sigue disponible.",
    invalidTime: "Elige una hora local válida entre 1800 y 2399.",
    retry: "Reintentar", planet: "Cuerpo celeste", latitude: "Latitud", distance: "Distancia",
    direct: "Directo", retrograde: "Retrógrado",
  },
  fr: {
    sky: "Ciel", chart: "Thème natal", now: "Maintenant", dateTime: "Date et heure locales", options: "Date, heure et astres",
    chooseTime: "Afficher", timeline: "Chronologie du ciel", play: "Lire", pause: "Pause", speed: "1 jour/s",
    exact: "Calculé", interpolated: "Interpolé", loading: "Chargement des positions célestes…",
    failed: "Impossible de charger les positions.", retained: "Les nouvelles positions sont indisponibles. La période chargée reste accessible.",
    invalidTime: "Choisissez une heure locale valide entre 1800 et 2399.",
    retry: "Réessayer", planet: "Corps céleste", latitude: "Latitude", distance: "Distance",
    direct: "Direct", retrograde: "Rétrograde",
  },
  ja: {
    sky: "星空", chart: "出生図", now: "現在", dateTime: "現地の日付と時刻", options: "日時と天体",
    chooseTime: "表示", timeline: "星空のタイムライン", play: "再生", pause: "一時停止", speed: "1日/秒",
    exact: "計算値", interpolated: "補間値", loading: "天体の位置を読み込み中…",
    failed: "天体の位置を読み込めませんでした。", retained: "新しい位置を読み込めませんでした。読み込み済みの範囲は表示できます。",
    invalidTime: "1800年から2399年の有効な現地時刻を選択してください。",
    retry: "再試行", planet: "天体", latitude: "黄緯", distance: "距離",
    direct: "順行", retrograde: "逆行",
  },
  ko: {
    sky: "하늘", chart: "출생 차트", now: "지금", dateTime: "현지 날짜 및 시간", options: "날짜, 시간 및 천체",
    chooseTime: "보기", timeline: "하늘 타임라인", play: "재생", pause: "일시 정지", speed: "1일/초",
    exact: "계산값", interpolated: "보간값", loading: "천체 위치를 불러오는 중…",
    failed: "천체 위치를 불러올 수 없습니다.", retained: "새 위치를 불러올 수 없습니다. 이미 불러온 구간은 계속 볼 수 있습니다.",
    invalidTime: "1800년부터 2399년 사이의 유효한 현지 시간을 선택하세요.",
    retry: "다시 시도", planet: "천체", latitude: "황위", distance: "거리",
    direct: "순행", retrograde: "역행",
  },
  zh: {
    sky: "星空", chart: "出生星盘", now: "现在", dateTime: "当地日期和时间", options: "日期、时间和天体",
    chooseTime: "查看", timeline: "星空时间轴", play: "播放", pause: "暂停", speed: "1 天/秒",
    exact: "计算值", interpolated: "插值", loading: "正在加载天体位置…",
    failed: "无法加载天体位置。", retained: "无法加载新位置，仍可查看已加载的时段。",
    invalidTime: "请选择 1800 至 2399 年之间的有效当地时间。",
    retry: "重试", planet: "天体", latitude: "黄纬", distance: "距离",
    direct: "顺行", retrograde: "逆行",
  },
};

export const skyLabels = (locale: string) => labels[filmLocale(locale)];
