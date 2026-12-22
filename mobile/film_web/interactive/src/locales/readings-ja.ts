import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `第${number}ハウス`;

export default {
  copy: {
    groups: {
      overview: "チャートの概要", ascendant: "アセンダント", planets: "惑星",
      periods: "人生の章", houses: "ハウス", allHouses: "12ハウス", signs: "12星座", aspects: "アスペクト",
    },
    overview: {
      title: "星空を映す地図",
      placements: (count) => `${count}個の天体配置`,
      reference: (date) => `基準日 ${date}`,
      description: (count) => `あなたの出生図には${count}個の天体配置があります。惑星を選ぶと、その星座とハウスが惑星のテーマにどのように表れるかを確認できます。`,
      rising: (sign) => `出生時のアセンダントは${sign}でした。`,
      unverified: "出生時刻を確認すると、アセンダント、ハウス、人生の時期を表示できます。",
    },
    title: {
      planet: (planet, sign) => `${sign}の${planet}`,
      ascendant: (sign) => `${sign}のアセンダント`,
      house: (label, sign) => sign ? `${sign}の${label}` : label,
      aspect: (planet, label) => `${planet}から${label}へのアスペクト`,
      period: (planet) => `${planet}の時期`,
    },
    house,
    quarter: (number) => `${number}クォーター`,
    weight: (count) => `${count}ハウス`,
    strength: (value) => `強さ：${({ strong: "強い", moderate: "中程度", weak: "弱い", full: "全体", partial: "部分的" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `人生の章 ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone) => standalone
      ? `${planet}は${sign}${degree ? `の${degree}` : ""}にあります${number ? `。${house(number)}にも位置しています` : ""}。`
      : `${sign}の${planet}${number ? `（${house(number)}）` : ""}`,
    planetMeaning: (subject, manner, houseTheme) =>
      `「${subject}」というテーマは、${manner}ことで表れます${houseTheme ? `。特に${houseTheme}に関わる事柄で表れます` : ""}。`,
    ascendantPosition: (sign, degree) => `生まれたとき、${sign}が地平線に昇っていました${degree ? `（${degree}）` : ""}。`,
    ascendantMeaning: (manner) => `新しい状況では、あなたは${manner}傾向があります。`,
    ascendantMansion: (mansion, quarter, theme) =>
      `アセンダントは${mansion}${quarter ? `の${quarter}` : ""}にあります${theme ? `。この月宿は${theme}と結びついています` : ""}。`,
    signMeaning: (sign, manner) => `占星術では、${sign}は惑星のテーマを、${manner}ことで表すサインです。`,
    houseMeaning: (title, theme) => `${title}が扱うテーマは${theme}です。`,
    occupants: (names, _count, aspect) => `${aspect ? "受け側のハウス" : "このハウス"}に位置する惑星：${names}。`,
    emptyHouse: "このハウスに惑星はありません。",
    unlistedPlanets: "表示する惑星はありません",
    ruler: (planet, number, occupiedHouse) =>
      `このハウスの支配星は${planet}です${occupiedHouse ? occupiedHouse === number ? `。同じ${house(number)}に位置しています` : `。${house(occupiedHouse)}に位置しています` : ""}。`,
    aspect: (source, target, count) =>
      `${source}は${count ? `${count}番目の` : ""}アスペクトを${target}に及ぼします。`,
    aspectMeaning: (planetTheme, houseTheme) => `このつながりは${planetTheme}と${houseTheme}を結びます。`,
    period: (planet, vedic, start, end) =>
      `${planet}の${vedic ? "ダシャー" : "主要な時期"}は${start}から${end}まで続きます。`,
    periodMeaning: (theme) => `この章では${theme}に焦点が当たります。`,
    periodPlacement: (placement) => `出生図では、${placement}`,
  },
  vocabulary: {
    planets: [
      "自分らしさと活力", "感情と帰属意識", "学びとコミュニケーション", "人間関係と価値観",
      "意欲と行動", "成長と学び", "責任と境界線", "自立と変化", "想像力と直感",
      "力と変容", "新しい経験と野心", "手放すことと内省",
    ],
    houses: [
      "自分らしさ、活力、個人の方向性", "価値観、家族、言葉、資源", "コミュニケーション、きょうだい、実践的な技能",
      "家庭、家族、心の安定", "創造性、恋愛、遊び、学び", "日々の仕事、健康習慣、奉仕",
      "パートナーシップ、顧客、合意", "共有資産と変容", "信念、高等教育、長い旅",
      "キャリア、社会的な役割、達成", "友人、コミュニティ、長期的な目標", "休息、ひとりの時間、支出、終わり",
    ],
    signs: [
      "まず一歩を踏み出す", "着実に築き上げる", "問いを立て、考えを比べる",
      "慣れ親しみ、安心できるものを大切にする", "大切なことを率直に表現する", "実践的な段階に分けて進める",
      "それぞれのニーズを考慮する", "表面の奥を見つめる", "知っている範囲を越えて探求する",
      "目標を定めて計画を立てる", "慣例的なやり方に疑問を投げかける", "直感に従い、心に浮かぶイメージを探る",
    ],
    periods: [
      "自分らしく輝くこと", "感情と居場所", "学びとコミュニケーション", "愛情と自己価値",
      "勇気と行動", "成長と知恵", "規律と忍耐", "野心と新しい経験", "答えを求めて内面に向かうこと",
    ],
    ascendantMansions: [
      "行動力と素早い反応", "責任と節目", "見極めと洗練", "養育と着実な成長", "好奇心と意味の探求",
      "探求と変化", "再生と本質への回帰", "思いやりと安定した基盤", "洞察と統合",
      "伝統と存在感", "創造性と喜び", "約束と相互支援", "技術と実践的な技能",
      "デザインと表現", "自立と適応力", "集中と節目の達成", "つながりと協働",
      "責任と明確な境界線", "探求と根本的な変化", "信念と推進力", "忍耐と完遂",
      "傾聴と学び", "リズムと参加", "研究と回復", "強さと信念", "安定と広い視野", "導きと移行",
    ],
  },
} satisfies ReadingTranslation;
