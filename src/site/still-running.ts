/** How to get back to the prompt from programs that Ctrl+C doesn't end. */
const LEAVE: Record<string, string> = {
  less: "q",
  man: "q",
  more: "q",
  top: "q",
  nano: "Ctrl+X",
  vi: "Escape and :q!",
  sudo: "exit",
  su: "exit",
  ssh: "exit",
  tmux: "exit",
};

/** For a command that can't be typed into the terminal now, because something is running there. */
export const stillRunning = (name: string): string =>
  name === "the last command" ? "The last command isn't finished: it may be waiting for an answer. Ctrl+C stops it." : `“${name}” is still running in the terminal. Leave it first with ${LEAVE[name] ?? "Ctrl+C"}.`;
