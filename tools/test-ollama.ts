import { chatWithOllama } from './ollama';

chatWithOllama('Reply with exactly: Ollama connection works.')
  .then((reply) => process.stdout.write(`${reply}\n`))
  .catch((error: unknown) => {
    process.stderr.write(`${error instanceof Error ? error.message : error}\n`);
    process.exitCode = 1;
  });
