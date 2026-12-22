import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `Nhà ${number}`;

export default {
  copy: {
    groups: {
      overview: "TỔNG QUAN LÁ SỐ", ascendant: "CUNG MỌC", planets: "HÀNH TINH",
      periods: "CÁC GIAI ĐOẠN", houses: "CÁC NHÀ", allHouses: "12 NHÀ", signs: "12 CUNG HOÀNG ĐẠO", aspects: "GÓC CHIẾU",
    },
    overview: {
      title: "Tổng quan lá số",
      placements: (count) => `${count} vị trí thiên thể`,
      reference: (date) => `Ngày tham chiếu ${date}`,
      description: (count) => `Lá số của bạn có ${count} vị trí thiên thể. Hãy chọn một hành tinh để xem cung và nhà định hình cách năng lượng của hành tinh đó biểu hiện.`,
      rising: (sign) => `${sign} là Cung Mọc của bạn.`,
      unverified: "Xác minh giờ sinh để xem Cung Mọc, các nhà và các giai đoạn trong đời.",
    },
    title: {
      planet: (planet, sign) => `${planet} ở ${sign}`,
      ascendant: (sign) => `Cung Mọc ${sign}`,
      house: (label, sign) => sign ? `${label} ở ${sign}` : label,
      aspect: (planet, label) => `${planet} chiếu đến ${label}`,
      period: (planet) => `Giai đoạn ${planet}`,
    },
    house,
    quarter: (number) => `Phân đoạn ${number}`,
    weight: (count) => `${count} nhà`,
    strength: (value) => `Cường độ: ${({ strong: "mạnh", moderate: "trung bình", weak: "yếu", full: "toàn phần", partial: "một phần" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `GIAI ĐOẠN ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone) =>
      `${planet} ở ${sign}${degree ? ` tại ${degree}` : ""}${number ? ` trong ${house(number)}` : ""}${standalone ? "." : ""}`,
    planetMeaning: (subject, manner, houseTheme) =>
      `Năng lượng liên quan đến ${subject} được thể hiện khi bạn ${manner}${houseTheme ? `, nhất là trong những việc liên quan đến ${houseTheme}` : ""}.`,
    ascendantPosition: (sign, degree) => `Khi bạn chào đời, ${sign} đang mọc ở chân trời phía đông${degree ? ` tại ${degree}` : ""}.`,
    ascendantMeaning: (manner) => `Khi gặp tình huống mới, bạn thường ${manner}.`,
    ascendantMansion: (mansion, quarter, theme) =>
      `Cung Mọc nằm trong ${mansion}${quarter ? `, ${quarter.toLowerCase()}` : ""}${theme ? `, cung trăng gắn với ${theme}` : ""}.`,
    signMeaning: (sign, manner) => `Trong chiêm tinh, cung ${sign} thể hiện năng lượng hành tinh qua cách ${manner}.`,
    houseMeaning: (title, theme) => `${title} liên quan đến ${theme}.`,
    occupants: (names, _count, aspect) => `${names} nằm trong ${aspect ? "nhà nhận góc chiếu" : "nhà này"}.`,
    emptyHouse: "Nhà này không có hành tinh.",
    unlistedPlanets: "Không có hành tinh trong danh sách",
    ruler: (planet, number, occupiedHouse) =>
      `${planet} là chủ tinh của nhà này${occupiedHouse ? occupiedHouse === number ? " và cũng nằm ngay trong nhà này" : ` và nằm trong ${house(occupiedHouse)}` : ""}.`,
    aspect: (source, target, count) => `${source} tạo góc chiếu${count ? ` cách ${count} nhà` : ""} đến ${target}.`,
    aspectMeaning: (planetTheme, houseTheme) => `Góc chiếu này kết nối các chủ đề về ${planetTheme} với ${houseTheme}.`,
    period: (planet, vedic, start, end) => `${planet} chủ quản ${vedic ? "đại vận (Dasha)" : "giai đoạn chính"} này từ ${start} đến ${end}.`,
    periodMeaning: (theme) => `Trọng tâm của giai đoạn này là ${theme}.`,
    periodPlacement: (placement) => `Trong lá số của bạn, ${placement}`,
  },
  vocabulary: {
    planets: [
      "bản sắc và sức sống", "cảm xúc và cảm giác thuộc về", "học hỏi và giao tiếp",
      "các mối quan hệ và giá trị", "động lực và hành động", "phát triển và học hỏi",
      "trách nhiệm và ranh giới", "độc lập và thay đổi", "trí tưởng tượng và trực giác",
      "quyền lực và chuyển hóa", "trải nghiệm mới và khát vọng", "buông bỏ và chiêm nghiệm",
    ],
    houses: [
      "bản sắc, sức sống và định hướng cá nhân", "giá trị, gia đình, lời nói và nguồn lực",
      "giao tiếp, anh chị em và kỹ năng thực tế", "nhà cửa, gia đình và sự an toàn về cảm xúc",
      "sáng tạo, tình yêu, vui chơi và học hỏi", "công việc hằng ngày, thói quen chăm sóc sức khỏe và phục vụ",
      "quan hệ đối tác, khách hàng và thỏa thuận", "nguồn lực chung và chuyển hóa",
      "niềm tin, học vấn và những chuyến đi xa", "sự nghiệp, vai trò xã hội và thành tựu",
      "bạn bè, cộng đồng và mục tiêu dài hạn", "nghỉ ngơi, khoảng lặng, chi tiêu và kết thúc",
    ],
    signs: [
      "chủ động bước trước", "xây dựng từng bước vững chắc", "đặt câu hỏi và so sánh các ý tưởng",
      "chú ý điều quen thuộc và tạo cảm giác an toàn", "cởi mở bày tỏ điều mình coi trọng",
      "chia việc thành từng bước thiết thực", "cân nhắc nhu cầu của mỗi người",
      "tìm hiểu điều nằm sau bề mặt", "khám phá những điều vượt ra ngoài hiểu biết sẵn có",
      "chọn mục tiêu và lập kế hoạch", "đặt câu hỏi về cách làm quen thuộc",
      "lắng nghe trực giác hoặc khám phá một hình ảnh gợi lên trong tâm trí",
    ],
    periods: [
      "thể hiện bản thân", "cảm xúc và cảm giác thuộc về", "học hỏi và giao tiếp",
      "tình yêu và lòng tự trọng", "lòng can đảm và hành động", "phát triển và tích lũy trí tuệ",
      "kỷ luật và kiên nhẫn", "khát vọng và trải nghiệm mới", "nhìn vào bên trong để tìm câu trả lời",
    ],
    ascendantMansions: [
      "tính chủ động và phản ứng nhanh", "trách nhiệm và những ngưỡng chuyển tiếp",
      "sự phân định và tinh luyện", "nuôi dưỡng và phát triển ổn định",
      "tò mò và tìm kiếm ý nghĩa", "tìm hiểu và thay đổi",
      "đổi mới và trở về với điều thiết yếu", "chăm sóc và xây dựng nền tảng vững chắc",
      "nhận thức và dung hòa", "di sản và sự hiện diện",
      "sáng tạo và tận hưởng", "cam kết và hỗ trợ lẫn nhau",
      "tay nghề và kỹ năng thực tế", "thiết kế và biểu đạt", "độc lập và thích nghi",
      "tập trung và đạt từng cột mốc", "kết nối và hợp tác", "trách nhiệm và ranh giới rõ ràng",
      "tìm tòi và thay đổi từ gốc rễ", "niềm tin và đà tiến lên", "kiên trì và hoàn thành",
      "lắng nghe và học hỏi", "nhịp điệu và tham gia", "nghiên cứu và phục hồi",
      "mãnh liệt và nguyên tắc", "điềm tĩnh và tầm nhìn", "dẫn dắt và chuyển tiếp",
    ],
  },
} satisfies ReadingTranslation;
