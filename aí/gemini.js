const { GoogleGenerativeAI } = require("@google/generative-ai");
async function suggestStorePlan(prompt, context={}) {
  if (!process.env.GEMINI_API_KEY) throw new Error("GEMINI_API_KEY não configurada.");
  const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);
  const model = genAI.getGenerativeModel({ model: process.env.GEMINI_MODEL || "gemini-2.0-flash" });
  const result = await model.generateContent(
    `Você é consultor de e-commerce para Discord. Gere uma proposta JSON, sem executar ações. ` +
    `Formato: {"summary":string,"categories":string[],"channels":string[],"roles":string[],"messages":string[]}. ` +
    `Contexto atual: ${JSON.stringify(context)}. Solicitação: ${String(prompt).slice(0,3000)}`
  );
  const text = result.response.text();
  const cleaned = text.replace(/^```(?:json)?/i,"").replace(/```$/,"").trim();
  try { return JSON.parse(cleaned); } catch { return { summary: text, categories: [], channels: [], roles: [], messages: [] }; }
}
module.exports = { suggestStorePlan };
