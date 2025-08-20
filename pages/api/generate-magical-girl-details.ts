// pages/api/generate-magical-girl-details.ts
import { generateWithAI, GenerationConfig } from '../../lib/ai';
import { z } from 'zod';
import { getRandomFlowers } from '../../lib/random-choose-hana-name';
// import { saveToD1 } from '../../lib/d1';
import { getLogger } from '../../lib/logger';

const log = getLogger('api-gen-details');

export const config = {
  runtime: 'edge',
};

// 定义基于问卷的魔法少女详细信息生成 schema
const MagicalGirlDetailsSchema = z.object({
  codename: z.string().describe(`代号：魔法少女对应的一种花的名字，根据性格、理念匹配合适的花语对应的花名。可以从我提供的花名中选取最合适的一个，也可以生成一个其他的更合适的花名。`),
  appearance: z.object({
    outfit: z.string().describe("魔法少女变身后的服装和饰品的详细描述，50字左右"),
    accessories: z.string().describe("变身后的饰品细节描述，50字左右"),
    colorScheme: z.string().describe("参考问卷生成主要色调和配色方案"),
    overallLook: z.string().describe("整体外观风格，包括发色、瞳色、发型、体型、服饰和神态表情，60字左右")
  }),
  magicConstruct: z.object({
    name: z.string().describe("魔装的名字"),
    form: z.string().describe("魔装的具体形态和外观"),
    basicAbilities: z.array(z.string()).describe("魔装的基本能力列表，2-3个核心能力"),
    description: z.string().describe("魔装的详细描述和特色")
  }),
  wonderlandRule: z.object({
    name: z.string().describe("奇境规则的名称"),
    description: z.string().describe("奇境规则的具体内容和效果"),
    tendency: z.string().describe("规则的倾向类型"),
    activation: z.string().describe("规则激活的条件或方式")
  }),
  blooming: z.object({
    name: z.string().describe("繁开状态魔装名"),
    evolvedAbilities: z.array(z.string()).describe("繁开后的进化能力，2-3个强化能力"),
    evolvedForm: z.string().describe("繁开后的魔装形态变化"),
    evolvedOutfit: z.string().describe("繁开后的魔法少女衣装样式"),
    powerLevel: z.string().describe("繁开状态的力量等级描述")
  }),
  analysis: z.object({
    personalityAnalysis: z.string().describe("基于问卷回答的性格分析"),
    abilityReasoning: z.string().describe("能力设定的推理过程和依据"),
    coreTraits: z.array(z.string()).describe("核心性格特征，3-4个关键词"),
    predictionBasis: z.string().describe("预测的主要依据和逻辑"),
    // 新增：角色背景故事
    background: z.object({
        belief: z.string().describe("角色的核心理念、信条或愿望，描述角色为何而战，支撑角色行动的内在动力。"),
        bonds: z.string().describe("角色的情感、羁绊，描述角色与他人（特别是在问卷中出现的人）之间的关系，以及这段关系如何影响了角色，羁绊会如何影响其成长的旅途。")
    }).describe("角色的背景故事，用以丰富角色的立体形象与人物弧光，体现角色的信念与感情。")
  }),
  // 新增：仅供系统使用的隐藏强度参数（对标DND，禁止在对外展示的字段中泄露）
  internal: z.object({
    hiddenStats: z.object({
      dndAbilityScores: z.object({
        STR: z.number().int().min(3).max(18).describe("力量 (3-18)"),
        DEX: z.number().int().min(3).max(18).describe("敏捷 (3-18)"),
        CON: z.number().int().min(3).max(18).describe("体质 (3-18)"),
        INT: z.number().int().min(3).max(18).describe("智力 (3-18)"),
        WIS: z.number().int().min(3).max(18).describe("感知 (3-18)"),
        CHA: z.number().int().min(3).max(18).describe("魅力 (3-18)")
      }).describe("DND六维能力值，仅供内部强度评估使用"),
      combatProfile: z.object({
        offense: z.number().int().min(1).max(10).describe("进攻 1-10"),
        defense: z.number().int().min(1).max(10).describe("防御 1-10"),
        control: z.number().int().min(1).max(10).describe("控制 1-10"),
        mobility: z.number().int().min(1).max(10).describe("机动 1-10"),
        utility: z.number().int().min(1).max(10).describe("辅助 1-10")
      }).describe("简化战斗画像评分，用于快速比较强弱，不得外显"),
      derived: z.object({
        combatRating: z.number().min(0).max(100).describe("综合战力评分 0-100"),
        preferredRange: z.enum(['melee', 'mid', 'ranged', 'mixed']).describe("偏好作战距离"),
        notes: z.string().describe("用于内部推演的注记，不得外显")
      }).describe("推导出的作战偏好与评分")
    })
  }).describe("内部隐藏参数，仅供系统进行强度评估与战斗推演使用。严禁在对外展示的文本中出现任何DND术语或数值。")
})

type MagicalGirlDetails = z.infer<typeof MagicalGirlDetailsSchema>;


// 配置详细信息生成
const magicalGirlDetailsConfig: GenerationConfig<MagicalGirlDetails, string[]> = {
  systemPrompt: `你是魔法国度的妖精，通过问卷结果分析某人成为魔法少女后的能力。请严格按照JSON schema格式返回结果。

核心概念：
- 魔装：本相魔力具现的能力，如泡泡机可制造幻象泡泡、防护泡泡等
- 奇境规则：魔装能力的规则升华，如"戳破泡泡立即无效化"或"沾到泡泡被戳破会受伤"
- 繁开：魔装二段进化，外观和能力都会改变
- 角色背景：包含信念(为何而战)和羁绊(重要关系)

请基于问卷回答生成结果，注意：
1. 花名可从提供列表选择或生成更合适的
2. 隐藏强度参数仅供系统使用，不得外显
3. 所有数值和DND术语只能在internal字段中出现`,
  temperature: 0.8,
  promptBuilder: (answers: string[]) => {
    const questionAnswerPairs = answers.map((answer, index) => `Q${index + 1}: "${answer}"`
    ).join('\n')
    const flowers = getRandomFlowers();
    return `问卷回答：${questionAnswerPairs}\n可选花名：${flowers}`
  },
  schema: MagicalGirlDetailsSchema,
  taskName: "生成魔法少女详细信息",
  maxTokens: 8192,
}

// 处理器重构：
// 移除了队列和速率限制系统。该系统基于内存，在Serverless/Edge环境中无法正确共享状态，
// 导致功能失效并错误地拦截了前端的轮询请求。
// 现在，请求将直接、异步地调用AI生成函数。
async function handler(
  req: Request
): Promise<Response> {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' }
    });
  }

  const { answers } = await req.json();

  if (!answers || !Array.isArray(answers) || answers.length === 0) {
    return new Response(JSON.stringify({ error: 'Answers array is required' }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' }
    });
  }

  // 验证每个答案不超过120字
  for (const answer of answers) {
    if (typeof answer !== 'string' || answer.trim().length === 0) {
      return new Response(JSON.stringify({ error: 'All answers must be non-empty strings' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      });
    }
    if (answer.length > 120) {
      return new Response(JSON.stringify({ error: 'Each answer must not exceed 120 characters' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      });
    }
  }

  try {
    // 直接调用AI生成，不再入队
    const magicalGirlDetails = await generateWithAI(answers, magicalGirlDetailsConfig);

    // 异步保存到D1数据库，不阻塞对用户的响应
    // const saveData = {
    //   ...magicalGirlDetails,
    //   answers: answers
    // };

    // // 在Edge环境中，可以使用executionContext.waitUntil来确保异步任务完成
    // const executionContext = (req as any).context;
    // if (executionContext && typeof executionContext.waitUntil === 'function') {
    //   executionContext.waitUntil(saveToD1(saveData));
    // } else {
    //   // 在非Edge环境中，直接调用（不等待完成）
    //   saveToD1(saveData).catch(err => log.error('保存到D1失败（非阻塞）', err));
    // }

    return new Response(JSON.stringify(magicalGirlDetails), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    });
  } catch (error) {
    log.error('生成魔法少女详细信息失败', { error, answersLength: answers?.length });
    const errorMessage = error instanceof Error ? error.message : '服务器内部错误';
    return new Response(JSON.stringify({ error: '生成失败，当前服务器可能正忙，请稍后重试', message: errorMessage }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' }
    });
  }
}

export default handler;