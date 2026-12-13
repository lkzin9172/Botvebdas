require("dotenv").config();
const { Client, GatewayIntentBits, Partials } = require("discord.js");
const { pool, migrate } = require("./src/database");
const { registerCommands } = require("./src/commands");
const { handleInteraction } = require("./src/interactions");
const { startExpiryWorker } = require("./src/licenses/worker");
const { logger } = require("./src/utils/logger");

const required = ["DISCORD_TOKEN", "DISCORD_CLIENT_ID", "DATABASE_URL", "OWNER_DISCORD_ID"];
for (const key of required) {
  if (!process.env[key]) throw new Error(`Variável obrigatória ausente: ${key}`);
}

const client = new Client({
  intents: [GatewayIntentBits.Guilds],
  partials: [Partials.Channel]
});

client.once("ready", async () => {
  logger.info(`Conectado como ${client.user.tag}`);
  await registerCommands(client);
  startExpiryWorker();
});

client.on("interactionCreate", async interaction => {
  try {
    await handleInteraction(interaction, client);
  } catch (error) {
    logger.error("Falha ao processar interação", error);
    const payload = { content: "❌ Ocorreu um erro interno. Tente novamente.", ephemeral: true };
    if (interaction.deferred || interaction.replied) await interaction.followUp(payload).catch(() => {});
    else await interaction.reply(payload).catch(() => {});
  }
});

(async () => {
  await migrate();
  await client.login(process.env.DISCORD_TOKEN);
})().catch(error => {
  logger.error("Falha na inicialização", error);
  process.exit(1);
});

process.on("SIGTERM", async () => {
  logger.info("Encerrando...");
  await pool.end();
  client.destroy();
  process.exit(0);
});
