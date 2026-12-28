import 'server-only';

export const runtime = 'nodejs';

async function handler(request: Request) {
  let body: { message?: string };
  try {
    body = await request.json();
  } catch {
    return Response.json({ error: 'Corpo da requisição inválido.' }, { status: 400 });
  }

  const userMessage = body.message || 'Olá, como você está?';

  const response = await fetch('http://localhost:11434/api/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: 'llama3.2:3b',
      messages: [{ role: 'user', content: userMessage }],
      stream: false,
    }),
  });

  if (!response.ok) {
    const errorText = await response.text();
    return Response.json(
      { error: `Ollama local respondeu ${response.status}: ${errorText}` },
      { status: response.status },
    );
  }

  const data = await response.json();
  return Response.json(data);
}

export const POST = handler;
