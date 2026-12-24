// File permissions in their three spellings: a number (755), letters
// (rwxr-xr-x) and words. For the permissions calculator and the explainer.

/** setuid, setgid and the sticky bit, and where `ls -l` shows them. */
const SPECIAL = [
  { bit: 0o4000, x: 0o100, at: 2, letter: "s" },
  { bit: 0o2000, x: 0o010, at: 5, letter: "s" },
  { bit: 0o1000, x: 0o001, at: 8, letter: "t" },
];

export type Target = "file" | "folder";

/** "755", "4755", "rwxr-xr-x" or the first column of `ls -l`, also with the rest of its line. */
export function parseMode(text: string): { mode: number; target?: Target } | undefined {
  const word = text.trim().split(/\s+/)[0];
  if (/^[0-7]{3,4}$/.test(word)) return { mode: parseInt(word, 8) };
  const m = /^([-dlbcps])?([r-][w-][xsS-][r-][w-][xsS-][r-][w-][xtT-])[+.@]?$/.exec(word);
  if (!m) return undefined;
  let mode = 0;
  [...m[2]].forEach((c, i) => {
    if (c !== "-" && c !== "S" && c !== "T") mode |= 0o400 >> i;
  });
  for (const { bit, at } of SPECIAL) if (/[sStT]/.test(m[2][at])) mode |= bit;
  return { mode, target: m[1] === "d" ? "folder" : m[1] === "-" ? "file" : undefined };
}

export const octal = (mode: number) => mode.toString(8).padStart(3, "0");

export function letters(mode: number): string {
  const all = [..."rwxrwxrwx"].map((c, i) => (mode & (0o400 >> i) ? c : "-"));
  for (const { bit, x, at, letter } of SPECIAL) if (mode & bit) all[at] = mode & x ? letter : letter.toUpperCase();
  return all.join("");
}

const and = (words: string[]) => (words.length < 2 ? words.join("") : `${words.slice(0, -1).join(", ")} and ${words.at(-1)}`);

function may(bits: number, target: Target): string {
  if (target === "folder") {
    // w only works together with x, and r alone shows nothing but the names.
    if (bits === 0) return "may not see or open anything in it";
    if (!(bits & 1)) return bits & 4 ? "may only see the names in it, not open anything" : "may do nothing with it, because x is missing";
    const can = [bits & 4 ? "list it" : "", "enter it", bits & 2 ? "create, rename and delete files in it" : ""].filter(Boolean);
    return `may ${and(can)}${bits & 4 ? "" : ", but not list what is there"}`;
  }
  const can = [bits & 4 ? "read" : "", bits & 2 ? "change" : "", bits & 1 ? "run" : ""].filter(Boolean);
  return can.length ? `may ${and(can)} it` : "may do nothing with it";
}

/** What the permissions mean, one sentence for each group of people, those with the same rights together. */
export function describeMode(mode: number, target: Target = "file"): string[] {
  const [owner, group, others] = [6, 3, 0].map((shift) => may((mode >> shift) & 7, target));
  const sentences =
    owner === group && group === others
      ? [mode & 0o777 ? `Everyone ${owner}.` : "Nobody may do anything with it, except root."]
      : group === others
        ? [`The owner ${owner}.`, `The group and everyone else ${group}.`]
        : owner === group
          ? [`The owner and the group ${owner}.`, `Everyone else ${others}.`]
          : [`The owner ${owner}.`, `The group ${group}.`, `Everyone else ${others}.`];
  if (target === "file") {
    // The owner's x doesn't matter here, only whether somebody may run it. For setgid, it's the group's x that switches it on.
    if (mode & 0o4000) sentences.push(mode & 0o111 ? "The program runs with the rights of the file's owner, whoever starts it (setuid). Linux ignores that for scripts." : "The s does nothing as long as nobody may run it.");
    if (mode & 0o2000) sentences.push(mode & 0o010 ? "The program runs with the rights of the file's group (setgid). Linux ignores that for scripts." : "The s does nothing without the group's x.");
  } else if (mode & 0o2000) sentences.push("New files in it belong to the folder's group (setgid).");
  if (mode & 0o1000 && target === "folder") sentences.push("Files in it can only be deleted or renamed by their owner, the folder's owner or root (sticky bit).");
  return sentences;
}

/** What is unusual or dangerous about these permissions. */
export function modeWarnings(mode: number, target: Target = "file"): string[] {
  const warnings: string[] = [];
  const [owner, group, others] = [6, 3, 0].map((shift) => (mode >> shift) & 7);
  // In a folder, w does nothing without x, and with the sticky bit it's only for one's own files.
  if (target === "folder" ? (others & 3) === 3 && !(mode & 0o1000) : others & 2) {
    warnings.push(
      target === "folder"
        ? "Every user and every program on the machine may delete the files in it. If several people need the folder, give it to a group (770, or 2770)."
        : "Every user and every program on the machine may change this file. If somebody needs it, give the file to them or to a group with chown instead.",
    );
  }
  if (target === "folder" && [owner, group, others].some((b) => b & 6 && !(b & 1))) {
    warnings.push("A folder without x can't be entered, whatever else is allowed. Folders usually need x wherever they have r.");
  }
  if (target === "file" && [owner, group, others].some((b) => b & 1 && !(b & 4))) {
    warnings.push("Whoever has x without r can start a compiled program, but not a script: Bash has to read it.");
  }
  if ((~owner & (group | others)) !== 0) warnings.push("The owner may do less than somebody else. Linux only looks at the first group that fits, so for the owner, the other two don't count.");
  return warnings;
}

/** What chmod does with an argument such as 755, u+x or go=rX. Undefined if it isn't one that can be put into words. */
export function describeChmod(arg: string): string | undefined {
  if (/^[0-7]{3,4}$/.test(arg)) return `For a file, that means: ${describeMode(parseInt(arg, 8)).map((s) => s.replace(/\.$/, "").replace(/^T/, "t").replace(/^E/, "e")).join("; ")}.`;
  const sentences: string[] = [];
  for (const part of arg.split(",")) {
    const m = /^([ugoa]*)([-+=])([rwxXst]*)$/.exec(part);
    if (!m) return undefined;
    const [, people, sign, rights] = m;
    if (rights === "s" && people === "g" && sign === "+") sentences.push("New files in the folder will belong to the folder's group.");
    else if (rights === "t" && sign === "+") sentences.push("In the folder, everybody will only be able to delete their own files.");
    else if (/[st]/.test(rights)) return undefined;
    else {
      const who = people === "" || people.includes("a") ? "everyone" : and([...new Set(people)].map((p) => ({ u: "the owner", g: "the group", o: "everyone else" })[p]!));
      // Without a letter for the people, the umask counts. It's nearly always one that keeps only the w from the others.
      const umask = people === "" && rights.includes("w");
      const verbs = [rights.includes("r") ? "read" : "", rights.includes("w") && !umask ? "change" : "", rights.includes("x") ? "run" : ""].filter(Boolean);
      const what = and([verbs.length ? `${and(verbs)} it${rights.includes("x") ? " (for a folder: enter it)" : ""}` : "", rights.includes("X") ? "enter folders" : ""].filter(Boolean));
      if (umask) {
        sentences.push(
          sign === "-"
            ? `Takes away from ${what ? `everyone the permission to ${what} and from ` : ""}the owner the permission to change it.`
            : `${sign === "+" ? "Also allows" : "Allows"} ${what ? `everyone to ${what} and ` : ""}the owner to change it${sign === "=" ? ", and nothing else" : ""}.`,
          `Usually only the owner: without a letter in front, chmod follows the umask. For everyone, write a${part}.`,
        );
      } else if (sign === "=") sentences.push(rights === "" ? `Takes every permission away from ${who}.` : `Allows ${who} to ${what}, and nothing else.`);
      else if (rights === "") return undefined;
      else sentences.push(sign === "+" ? `Also allows ${who} to ${what}.` : `Takes away from ${who} the permission to ${what}.`);
    }
  }
  return sentences.join(" ");
}
