import type { ReadingTranslation } from "../reading-copy";

const house = (number: number) => `第${number}宫`;

export default {
  copy: {
    groups: {
      overview: "星盘概览", ascendant: "上升点", planets: "行星",
      periods: "人生篇章", houses: "宫位", allHouses: "十二宫", signs: "黄道十二星座", aspects: "相位",
    },
    overview: {
      title: "星空地图",
      placements: (count) => `${count}个星体位置`,
      reference: (date) => `参考日期 ${date}`,
      description: (count) => `你的出生星盘中有${count}个星体位置。选择一颗行星，了解它所在的星座和宫位如何展现这颗行星的主题。`,
      rising: (sign) => `你出生时的上升星座是${sign}。`,
      unverified: "确认出生时间后，即可查看上升点、宫位和人生周期。",
    },
    title: {
      planet: (planet, sign) => `${sign}的${planet}`,
      ascendant: (sign) => `${sign}上升`,
      house: (label, sign) => sign ? `${sign}的${label}` : label,
      aspect: (planet, label) => `${planet}对${label}的相位`,
      period: (planet) => `${planet}周期`,
    },
    house,
    quarter: (number) => `第${number}足`,
    weight: (count) => `${count}宫`,
    strength: (value) => `强度：${({ strong: "强", moderate: "中等", weak: "弱", full: "完整", partial: "部分" } as Record<string, string>)[value.toLowerCase()] ?? value}`,
    lifeChapter: (number) => `人生篇章 ${number}`,
    placement: ({ planet, sign, degree, house: number }, standalone) => standalone
      ? `${planet}位于${sign}${degree ? ` ${degree}` : ""}${number ? `，落在${house(number)}` : ""}。`
      : `${sign}的${planet}${number ? `（${house(number)}）` : ""}`,
    planetMeaning: (subject, manner, houseTheme) =>
      `${subject}的主题会通过${manner}呈现${houseTheme ? `，尤其体现在${houseTheme}相关的事情上` : ""}。`,
    ascendantPosition: (sign, degree) => `你出生时，${sign}升至东方地平线${degree ? `（${degree}）` : ""}。`,
    ascendantMeaning: (manner) => `面对新情境时，你往往会${manner}。`,
    ascendantMansion: (mansion, quarter, theme) =>
      `上升点位于${mansion}${quarter ? `的${quarter}` : ""}${theme ? `，这一月宿与${theme}相关` : ""}。`,
    signMeaning: (sign, manner) => `在占星术中，${sign}象征通过${manner}来表达行星主题的方式。`,
    houseMeaning: (title, theme) => `${title}关联的主题是${theme}。`,
    occupants: (names, _count, aspect) => `${aspect ? "接收相位的宫位" : "此宫位"}中的行星：${names}。`,
    emptyHouse: "此宫位没有行星。",
    unlistedPlanets: "没有列出的行星",
    ruler: (planet, number, occupiedHouse) =>
      `此宫位的宫主星是${planet}${occupiedHouse ? occupiedHouse === number ? `，并落在同一宫位` : `，并落在${house(occupiedHouse)}` : ""}。`,
    aspect: (source, target, count) =>
      `${source}对${target}${count ? `形成第${count}宫` : "形成"}相位。`,
    aspectMeaning: (planetTheme, houseTheme) => `这一相位将${planetTheme}与${houseTheme}联系起来。`,
    period: (planet, vedic, start, end) =>
      `${planet}主宰的${vedic ? "达莎" : "主要周期"}从${start}持续至${end}。`,
    periodMeaning: (theme) => `这一篇章会让${theme}成为关注重点。`,
    periodPlacement: (placement) => `在你的出生星盘中，${placement}`,
  },
  vocabulary: {
    planets: [
      "自我认同与活力", "情感与归属感", "学习与沟通", "关系与价值观",
      "动力与行动", "成长与学习", "责任与界限", "独立与变化", "想象力与直觉",
      "力量与转化", "新体验与抱负", "放下与内省",
    ],
    houses: [
      "自我认同、活力与个人方向", "价值观、家庭、表达与资源", "沟通、兄弟姐妹与实用技能",
      "家、家庭与情感安全", "创造力、恋爱、玩乐与学习", "日常工作、健康习惯与服务",
      "伴侣关系、客户与协议", "共享资源与转化", "信念、高等教育与远行",
      "事业、公众角色与成就", "朋友、社群与长期目标", "休息、独处、支出与结束",
    ],
    signs: [
      "主动迈出第一步", "稳步积累", "提出问题并比较不同想法",
      "关注让自己感到熟悉和安心的事物", "坦率表达对自己重要的事情", "把事情拆解为切实可行的步骤",
      "权衡每个人的需求", "探究表象之下的事物", "探索已知范围之外的世界",
      "确定目标并制定计划", "质疑惯常的做法", "跟随直觉或探索脑海中的意象",
    ],
    periods: [
      "展现自己的光芒", "情感与归属感", "学习与沟通", "爱与自我价值",
      "勇气与行动", "成长与智慧", "自律与耐心", "抱负与新体验", "向内探寻答案",
    ],
    ascendantMansions: [
      "主动性与快速反应", "责任与人生关口", "辨别与精进", "滋养与稳步成长", "好奇心与意义探索",
      "探寻与变化", "更新并回归本质", "关怀与可靠的根基", "感知与融合",
      "传承与存在感", "创造力与享受", "承诺与彼此扶持", "技艺与实用技能",
      "设计与表达", "独立与适应力", "专注并达成里程碑", "联结与协作",
      "责任与清晰的界限", "探寻与根本性的变化", "信念与动力", "坚持与完成",
      "倾听与学习", "节奏与参与", "研究与修复", "强烈与原则", "稳定与视野", "引导与过渡",
    ],
  },
} satisfies ReadingTranslation;
