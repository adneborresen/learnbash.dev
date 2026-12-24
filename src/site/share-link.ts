// A script inside a link: compressed and put after the "#", which browsers
// don't send to the server. Nothing is stored anywhere.

async function through(bytes: Uint8Array, stream: CompressionStream | DecompressionStream, limit = Infinity): Promise<Uint8Array> {
  const reader = new Blob([bytes as BlobPart]).stream().pipeThrough(stream as unknown as ReadableWritablePair<Uint8Array, Uint8Array>).getReader();
  const chunks: Uint8Array[] = [];
  let size = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.length;
    if (size > limit) throw new Error("too large");
    chunks.push(value);
  }
  const out = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) {
    out.set(chunk, at);
    at += chunk.length;
  }
  return out;
}

const PREFIX = "script=";
/** In bytes. Long links break in chats and mail; scripts for sharing are short. */
export const MAX_SCRIPT = 50_000;

/** The fragment of a link to this script; undefined if it's too long for one. */
export async function toFragment(script: string): Promise<string | undefined> {
  const bytes = new TextEncoder().encode(script);
  if (bytes.length > MAX_SCRIPT) return undefined;
  const packed = await through(bytes, new CompressionStream("deflate-raw"));
  let binary = "";
  for (const b of packed) binary += String.fromCharCode(b);
  return `#${PREFIX}${btoa(binary).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "")}`;
}

/** The script in a link's fragment; undefined if there is none (or it's damaged). */
export async function fromFragment(fragment: string): Promise<string | undefined> {
  const text = fragment.replace(/^#/, "");
  if (!text.startsWith(PREFIX)) return undefined;
  try {
    const binary = atob(text.slice(PREFIX.length).replaceAll("-", "+").replaceAll("_", "/"));
    const unpacked = await through(Uint8Array.from(binary, (c) => c.charCodeAt(0)), new DecompressionStream("deflate-raw"), MAX_SCRIPT);
    return new TextDecoder("utf-8", { fatal: true }).decode(unpacked);
  } catch {
    return undefined;
  }
}
