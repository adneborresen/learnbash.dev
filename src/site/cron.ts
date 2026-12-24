// Reads a line of a crontab: what it means in words, when it runs next and
// which usual mistake is in it. The rules are those of cronie and Debian's cron.

export interface CronJob {
  /** The five time fields; undefined for @reboot. */
  schedule?: Schedule;
  /** The fields as written, for the table. */
  fields: string[];
  command: string;
}

export interface Schedule {
  minutes: number[];
  hours: number[];
  days: number[];
  months: number[];
  /** 0 is Sunday. */
  weekdays: number[];
  /** Whether both fields of the day must fit (one of them starts with *), or either is enough. */
  bothDays: boolean;
}

const MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const WEEKDAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
const FIELDS: Array<{ name: string; from: number; to: number; names?: string[] }> = [
  { name: "minute", from: 0, to: 59 },
  { name: "hour", from: 0, to: 23 },
  { name: "day of the month", from: 1, to: 31 },
  { name: "month", from: 1, to: 12, names: MONTHS },
  { name: "day of the week", from: 0, to: 7, names: WEEKDAYS },
];
export const FIELD_NAMES = FIELDS.map((f) => f.name);

const SHORTCUTS: Record<string, string> = {
  "@yearly": "0 0 1 1 *", "@annually": "0 0 1 1 *", "@monthly": "0 0 1 * *", "@weekly": "0 0 * * 0",
  "@daily": "0 0 * * *", "@midnight": "0 0 * * *", "@hourly": "0 * * * *",
};

const range = (from: number, to: number, step = 1) => Array.from({ length: Math.max(0, Math.floor((to - from) / step) + 1) }, (_, i) => from + i * step);

/** The values of one field, or what's wrong with it. */
function readField(text: string, n: number): number[] | string {
  const { name, from, to, names } = FIELDS[n];
  const values = new Set<number>();
  const value = (s: string): number | undefined => {
    if (/^\d{1,4}$/.test(s)) return Number(s);
    const i = names?.findIndex((w) => w.slice(0, 3).toLowerCase() === s.toLowerCase()) ?? -1;
    return i < 0 ? undefined : i + from;
  };
  for (const part of text.split(",")) {
    if (part.includes("~")) return `"${part}" stands for a random ${name}. Only some versions of cron know that (cronie does, Debian's doesn't).`;
    const m = /^(\*|[A-Za-z0-9]+)(?:-([A-Za-z0-9]+))?(?:\/(\d{1,3}))?$/.exec(part);
    if (!m || (m[1] === "*" && m[2])) return `"${text}" isn't something that can stand for the ${name}.`;
    const [, first, last, step] = m;
    const a = first === "*" ? from : value(first);
    const b = first === "*" ? (n === 4 ? 6 : to) : last === undefined ? a : value(last);
    if (a === undefined || b === undefined) return `"${part}" isn't something that can stand for the ${name}.`;
    if (a < from || b > to || a > to) return `The ${name} goes from ${from} to ${to}, so "${part}" isn't possible.`;
    if (step !== undefined && Number(step) === 0) return `A step of 0 isn't possible.`;
    const end = n === 4 ? 6 : to;
    if (b < a) {
      const size = end - from + 1;
      const instead =
        n === 4 && a === 7
          ? `0-${b}${step ? `/${step}` : ""}` // Sunday as the first day is 0
          : step !== undefined
            ? range(a, b + size, Number(step)).map((v) => from + ((v - from) % size)).join(",")
            : [[a, end], [from, b]].map(([x, y]) => (x === y ? x : `${x}-${y}`)).join(",");
      return `"${part}" goes past the end and begins again. Only some versions of cron understand that. Written like this, it works everywhere: ${instead}`;
    }
    if (step !== undefined && first !== "*" && last === undefined) return `A step needs a range or * in front of it: ${n === 4 && a === 7 ? 0 : first}-${end}/${step} or */${step}`;
    for (const v of range(a, b, Number(step ?? 1))) values.add(n === 4 && v === 7 ? 0 : v);
  }
  return [...values].sort((x, y) => x - y);
}

/** A line of a crontab, or a sentence that says what's wrong with it. */
export function parseCron(line: string): CronJob | string {
  const text = line.trim();
  if (text === "") return "Type the five time fields, for example: 30 8 * * 1-5";
  if (text.startsWith("#")) return "A line that begins with # is a comment. cron ignores it.";
  if (/^[A-Za-z_]\w*\s*=/.test(text)) return "This line sets a variable for all jobs below it, such as PATH or MAILTO. It has no schedule.";
  if (text.startsWith("@")) {
    const [, word, command] = /^(\S+)\s*([\s\S]*)$/.exec(text)!;
    if (word === "@reboot") return { fields: [], command };
    const fields = Object.hasOwn(SHORTCUTS, word) ? SHORTCUTS[word].split(" ") : undefined;
    if (!fields) return `cron doesn't know ${word}. There are @reboot, @hourly, @daily, @weekly, @monthly and @yearly.`;
    return { fields, command, schedule: schedule(fields) as Schedule };
  }
  const words = text.split(/\s+/);
  if (words.length < 5) return `A schedule has five fields: ${FIELD_NAMES.join(", ")}. ${words.length === 1 ? "Here is only one" : `Here are only ${words.length}`}.`;
  const other = foreign(text);
  if (other) return other;
  const fields = words.slice(0, 5);
  const command = new RegExp(`^(?:\\S+\\s+){5}([\\s\\S]*)$`).exec(`${text} `)![1].trim();
  const parsed = schedule(fields);
  return typeof parsed === "string" ? parsed : { fields, command, schedule: parsed };
}

/**
 * A schedule for Quartz or Spring (seconds first), or for AWS (the year last):
 * both write ? in one of the two day fields. Says how cron writes it, if it can.
 */
function foreign(line: string): string | undefined {
  const words = line.replace(/^cron\((.*)\)$/, "$1").trim().split(/\s+/);
  const mark = words.slice(0, 7).indexOf("?");
  if (words.length < 6 || mark < 2 || mark > 5) return undefined;
  const seconds = mark === 3 || mark === 5;
  // Without a year in the sixth place, it's a line for cron with a "?" in it by mistake.
  if (!seconds && !/^[\d*,/-]+$/.test(words[5])) return undefined;
  const about = `This is a schedule for ${seconds ? "Quartz or Spring, with the seconds in front" : "AWS, with the year at the end"}. cron has neither ${seconds ? "seconds" : "years"} nor "?".`;

  const fields = words.slice(seconds ? 1 : 0, seconds ? 6 : 5).map((f) => (f === "?" ? "*" : f));
  const special = /[LW]/i.test(fields[2]) ? fields[2] : /[L#]/i.test(fields[4]) ? fields[4] : undefined;
  if (special) return `${about} And cron has no L, W or #, so "${special}" can't be written in a crontab. Let the job run on every day that may be the right one, and check the date in the script.`;

  // Quartz and AWS count the weekdays from 1, Spring from 0 as cron does.
  const zero = /(^|[,-])0/.test(fields[4]);
  const week = zero ? { from: 0, to: 6 } : { from: 1, to: 7 };
  // 5/15 there is "from 5 on, every 15". cron wants to know the end as well.
  const parts = (field: string, change: (part: string) => string) => field.split(",").map(change).join(",");
  const steps = (field: string, n: number) => {
    const { from, to } = n === 4 ? week : FIELDS[n];
    return parts(field, (part) => part.replace(/^(\d+)\/(\d+)$/, (_, first, step) => `${Number(first) === from ? "*" : `${first}-${to}`}/${step}`));
  };
  const ours = fields.map(steps);
  const untouched = ours[4];
  if (!zero) ours[4] = parts(ours[4], (part) => part.replace(/^([1-7])(?:-([1-7]))?(?!\d)/, (_, a, b) => (b ? `${a - 1}-${b - 1}` : `${a - 1}`)));
  const spring = parts(fields[4], (part) => part.replace(/^(\d)\/(\d+)$/, "$1-7/$2"));
  const counting =
    zero || (seconds ? ours[4] === spring : ours[4] === untouched) ? "" : ` ${seconds ? "In Quartz" : "There"}, 1 is Sunday; for cron, it's Monday.${seconds ? ` (Spring counts like cron: if it's from there, the last field stays ${spring}.)` : ""}`;
  const problem = schedule(ours);
  return `${about}${counting} ${typeof problem === "string" ? problem : `Write: ${ours.join(" ")}`}`;
}

function schedule(fields: string[]): Schedule | string {
  const values: number[][] = [];
  for (const [n, field] of fields.entries()) {
    const v = readField(field, n);
    if (typeof v === "string") return v;
    values.push(v);
  }
  const [minutes, hours, days, months, weekdays] = values;
  return { minutes, hours, days, months, weekdays, bothDays: fields[2].startsWith("*") || fields[4].startsWith("*") };
}

const two = (n: number) => String(n).padStart(2, "0");
const time = (h: number, m: number) => `${two(h)}:${two(m)}`;
const and = (words: string[], word = "and") => (words.length < 2 ? words.join("") : `${words.slice(0, -1).join(", ")} ${word} ${words.at(-1)}`);
/** A long regular list is shortened: 0, 7, 14, … and 56. */
const some = (words: string[]) => (words.length > 7 ? `${words.slice(0, 3).join(", ")}, … and ${words.at(-1)}` : and(words));
const evenly = (v: number[]) => v.every((x, i) => i === 0 || x - v[i - 1] === v[1] - v[0]);
const list = (v: number[], text: (n: number) => string) => (evenly(v) ? some : and)(v.map(text));
const nth = (n: number) => `${n}${n % 10 === 1 && n !== 11 ? "st" : n % 10 === 2 && n !== 12 ? "nd" : n % 10 === 3 && n !== 13 ? "rd" : "th"}`;
const inARow = (v: number[]) => v.length > 2 && v.at(-1)! - v[0] === v.length - 1;
/** The step, if the values are evenly spread over the whole circle (every 15 minutes: 0, 15, 30, 45). */
const every = (v: number[], size: number) => (v.length > 1 && size % v.length === 0 && v.every((x, i) => x === v[0] + (i * size) / v.length) ? size / v.length : undefined);

function describeTime({ minutes, hours }: Schedule): string {
  const step = every(minutes, 60);
  const allDay = hours.length === 24;
  const minuteText = minutes.length === 1 ? `at minute ${minutes[0]}` : `at the minutes ${list(minutes, String)}`;
  if (minutes.length === 60 || (step !== undefined && minutes[0] === 0)) {
    const often = minutes.length === 60 ? "Every minute" : `Every ${step} minutes`;
    if (allDay) return often;
    if (hours.length === 1 || inARow(hours)) return `${often} from ${time(hours[0], 0)} to ${time(hours.at(-1)!, minutes.at(-1)!)}`;
    return `${often} in the hours that begin at ${and(hours.map((h) => time(h, 0)))}`;
  }
  if (allDay) return minutes.length === 1 && minutes[0] === 0 ? "Every hour, on the hour" : `Every hour ${minuteText}`;
  if (hours.length * minutes.length <= 6) return `At ${and(hours.flatMap((h) => minutes.map((m) => time(h, m))))}`;
  const hourStep = every(hours, 24);
  if (minutes.length === 1) {
    const from = `from ${time(hours[0], minutes[0])} to ${time(hours.at(-1)!, minutes[0])}`;
    if (hourStep !== undefined) return `Every ${hourStep} hours, ${from}`;
    if (inARow(hours)) return `Every hour ${from}`;
    return `At ${and(hours.map((h) => time(h, minutes[0])))}`;
  }
  const hourText = inARow(hours) ? `from ${two(hours[0])} to ${two(hours.at(-1)!)}` : and(hours.map(two));
  return `${minuteText[0].toUpperCase()}${minuteText.slice(1)} of the hours ${hourText}`;
}

function describeDays({ days, months, weekdays, bothDays }: Schedule): string {
  // 1-31 without a star, together with a weekday: one of the two always fits.
  const always = !bothDays && (days.length === 31 || weekdays.length === 7);
  const allDays = always || days.length === 31;
  const allWeekdays = always || weekdays.length === 7;
  // Monday first, so that a weekend is "Saturday and Sunday".
  const week = weekdays.map((d) => (d + 6) % 7).sort((a, b) => a - b);
  const name = (d: number) => WEEKDAYS[(d + 1) % 7];
  const weekText = week.length === 1 ? `every ${name(week[0])}` : inARow(week) ? `from ${name(week[0])} to ${name(week.at(-1)!)}` : `on ${and(week.map(name))}`;
  const monthText = inARow(months) ? `from ${MONTHS[months[0] - 1]} to ${MONTHS[months.at(-1)! - 1]}` : `in ${and(months.map((m) => MONTHS[m - 1]))}`;
  const everyMonth = months.length === 12;
  const dayText = `${inARow(days) ? `from the ${nth(days[0])} to the ${nth(days.at(-1)!)}` : `on the ${list(days, nth)}`} of ${everyMonth ? "every month" : inARow(months) ? "each month" : and(months.map((m) => MONTHS[m - 1]))}`;
  const inMonths = everyMonth ? "" : ` ${monthText}`;
  if (allDays && allWeekdays) return everyMonth ? "every day" : `every day${inMonths}`;
  if (allDays) return `${weekText}${inMonths}`;
  const daysInMonths = everyMonth || !inARow(months) ? dayText : `${dayText}${inMonths}`;
  if (allWeekdays) return daysInMonths;
  return bothDays
    ? `${daysInMonths}, but only ${week.length === 1 ? `if it is a ${name(week[0])}` : `if it is a ${and(week.map(name), "or")}`}`
    : `${daysInMonths}, and also ${week.length === 1 ? "on " : ""}${weekText}${inMonths}`;
}

/** The schedule as a sentence, e.g. "At 08:30 from Monday to Friday." */
export function describeCron(job: CronJob): string {
  if (!job.schedule) return "Once, each time the machine starts.";
  const when = describeTime(job.schedule);
  const days = describeDays(job.schedule);
  if (days === "every day" && when.startsWith("Every")) return `${when}.`;
  return `${when}${when.includes("from") ? "," : ""} ${days}.`;
}

/**
 * The next times it runs, after `from`. Everything is clock time without a
 * zone, held in the UTC fields of a Date.
 */
export function nextRuns(job: CronJob, from: Date, count: number): Date[] {
  const s = job.schedule;
  const runs: Date[] = [];
  if (!s) return runs;
  const day = new Date(Date.UTC(from.getUTCFullYear(), from.getUTCMonth(), from.getUTCDate()));
  // The calendar repeats every 400 years: a day that isn't in there never comes.
  const end = Date.UTC(from.getUTCFullYear() + 400, from.getUTCMonth(), from.getUTCDate());
  for (; day.getTime() <= end && runs.length < count; day.setUTCDate(day.getUTCDate() + 1)) {
    while (!s.months.includes(day.getUTCMonth() + 1)) day.setUTCMonth(day.getUTCMonth() + 1, 1);
    const dayFits = s.days.includes(day.getUTCDate());
    const weekdayFits = s.weekdays.includes(day.getUTCDay());
    if (!(s.bothDays ? dayFits && weekdayFits : dayFits || weekdayFits)) continue;
    for (const h of s.hours) {
      for (const m of s.minutes) {
        const run = new Date(day.getTime() + (h * 60 + m) * 60_000);
        if (run > from && runs.length < count) runs.push(run);
      }
    }
  }
  return runs;
}

/** Values as systemd writes them: * for all, 0/15 for steps, 9..17 for ranges. It knows no steps for weekdays. */
function forSystemd(values: number[], from: number, to: number, show: (v: number) => string): string {
  const size = to - from + 1;
  if (values.length === size) return "*";
  const step = values[1] - values[0];
  if (to !== 6 && step > 1 && values[0] === from && values.length > 2 && values.at(-1)! + step > to && values.every((v, i) => v === from + i * step)) {
    // Where the step doesn't divide the whole (00/5 for the hours, 01/7 for the days), systemd 255
    // (Ubuntu 24.04) leaves out the first one when the next larger unit begins, but not with 00..23/5.
    return size % step === 0 ? `${show(from)}/${step}` : `${show(from)}..${show(to)}/${step}`;
  }
  const parts: string[] = [];
  for (let i = 0; i < values.length; ) {
    let last = i;
    while (values[last + 1] === values[last] + 1) last++;
    if (last - i < 2) last = i;
    parts.push(last === i ? show(values[i]) : `${show(values[i])}..${show(values[last])}`);
    i = last + 1;
  }
  return parts.join(",");
}

/** The same schedule for a systemd timer: OnCalendar=, once or twice. Not for @reboot. */
export function onCalendar({ schedule: s }: CronJob): string[] {
  if (!s) return [];
  const two = (v: number) => String(v).padStart(2, "0");
  const every = s.minutes.length === 60 && s.hours.length === 24;
  const time = every ? "*:*:00" : `${forSystemd(s.hours, 0, 23, two)}:${forSystemd(s.minutes, 0, 59, two)}:00`;
  // There, the week begins on Monday.
  const week = s.weekdays.map((d) => (d + 6) % 7).sort((a, b) => a - b);
  const weekdays = forSystemd(week, 0, 6, (d) => WEEKDAYS[(d + 1) % 7].slice(0, 3));
  const line = (days: string, week: string) => `${week === "*" ? "" : `${week} `}*-${forSystemd(s.months, 1, 12, two)}-${days} ${time}`;
  const days = forSystemd(s.days, 1, 31, two);
  // cron takes either of the two days, one line of systemd wants both.
  return s.bothDays ? [line(days, weekdays)] : [line(days, "*"), line("*", weekdays)];
}

/** What often goes wrong with a line like this one. */
export function cronWarnings(job: CronJob): string[] {
  const warnings: string[] = [];
  const s = job.schedule;
  const { fields, command } = job;
  if (s) {
    if (nextRuns(job, new Date(Date.UTC(2024, 0, 1)), 1).length === 0) warnings.push("It never runs: there is no such day.");
    if (fields[0] === "*" && s.hours.length < 24) {
      warnings.push(`It runs every minute of ${s.hours.length === 1 ? "that hour, 60 times" : "those hours, 60 times in each"}. For once an hour, put a number in the first field: 0 ${fields.slice(1).join(" ")}`);
    }
    for (const [n, size, unit, next] of [[0, 60, "minutes", "hour"], [1, 24, "hours", "day"]] as const) {
      const step = /^\*\/(\d+)$/.exec(fields[n])?.[1];
      if (step && Number(step) < size && size % Number(step) !== 0) {
        const last = (n === 0 ? s.minutes : s.hours).at(-1)!;
        warnings.push(`Not exactly every ${step} ${unit}: it counts from 0 again every ${next}, so between ${last} and 0 there are only ${size - last}.`);
      } else if (step && Number(step) >= size) {
        warnings.push(`A step of ${step} is larger than the field, so only 0 is left: it is the same as 0.`);
      }
    }
    if (!s.bothDays) {
      warnings.push("Both the day of the month and the day of the week are given. cron then runs the job when either of them fits, not only when both do.");
    }
    if (s.bothDays && s.days.length < 31 && s.weekdays.length < 7) warnings.push("Because one of the two day fields begins with *, both of them must fit.");
  }
  const day = "(?:sun|mon|tue|wed|thu|fri|sat)";
  if (s && new RegExp(`^(?:[\\d*/,?-]+|${day}(?:[-,]${day})*)\\s`, "i").test(`${command} `)) warnings.push("The command begins with something that looks like another time field. A crontab has five of them, without seconds or a year.");
  if (/^root\s/.test(command)) warnings.push("A user name in front of the command belongs only into /etc/crontab and the files in /etc/cron.d. In the list that crontab -e opens, cron would look for a program called root.");
  if (/(?<!\\)%/.test(command)) warnings.push("cron takes a % for the end of the line. Write \\% instead, or put the command into a script.");
  // After "cd FOLDER &&", ./ is that folder.
  const here = /(^|[\s;&|(])\.\//.exec(command);
  if ((here && !/(^|[;&|("'])\s*cd\s/.test(command.slice(0, here.index + 1))) || /^(bash|sh|python3?|node|php|perl|ruby)\s+(?![-/~$])\S+\.\w+/.test(command)) {
    warnings.push("cron starts in the home folder, not in the folder of your script. Write the whole path.");
  }
  if (/&>/.test(command.replace(/'[^']*'|"[^"]*"/g, ""))) warnings.push("cron runs the command with sh, and there &> doesn't mean the same as in Bash. Write > FILE 2>&1.");
  if (/2>&1\s*>>?\s*[^&\s]/.test(command)) warnings.push("The two redirections are the wrong way round: the errors don't go to the file. Write >> FILE 2>&1.");
  return warnings;
}
