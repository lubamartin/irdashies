import { loadAssetEnvironment } from './login';

const OLLAMA_HOST = 'https://ollama.com';
const OLLAMA_MODEL = 'glm-5.3-flash';

interface OllamaChatResponse {
  message?: { content?: string };
}

export async function chatWithOllama(prompt: string): Promise<string> {
  await loadAssetEnvironment();
  const key = process.env.OLLAMA_API_KEY;

  if (!key) {
    throw new Error(
      'Please provide OLLAMA_API_KEY in .env or the environment.'
    );
  }

  const response = await fetch(`${OLLAMA_HOST}/api/chat`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${key}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: OLLAMA_MODEL,
      messages: [{ role: 'user', content: prompt }],
      stream: false,
    }),
  });

  if (!response.ok) {
    throw new Error(`Ollama request failed: ${response.status}`);
  }

  const data = (await response.json()) as OllamaChatResponse;
  const content = data.message?.content;
  if (!content) throw new Error('Ollama returned no message content.');
  return content;
}
