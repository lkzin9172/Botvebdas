require("dotenv").config();
const { REST, Routes } = require("discord.js");
const { commands } = require("../src/commands");
(async()=>{
  const rest=new REST({version:"10"}).setToken(process.env.DISCORD_TOKEN);
  const route=process.env.DISCORD_GUILD_ID
    ? Routes.applicationGuildCommands(process.env.DISCORD_CLIENT_ID,process.env.DISCORD_GUILD_ID)
    : Routes.applicationCommands(process.env.DISCORD_CLIENT_ID);
  await rest.put(route,{body:commands.map(c=>c.toJSON())});
  console.log(`Registrados ${commands.length} comandos.`);
})().catch(e=>{console.error(e);process.exit(1);});
