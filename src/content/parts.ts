// The parts of the course, in order. A challenge's `module` names its part;
// the challenges of a part are numbered together (see docs/curriculum.md).
export const PARTS = [
  {
    id: "find-your-way",
    level: "Foundations",
    title: "Find your way and work with files",
    summary: "Move around, read files and safely create, copy, rename and delete them.",
  },
  {
    id: "incident",
    level: "Foundations",
    title: "Investigate an incident",
    summary: "Search logs, count and rank what you find, save a report and run a fix.",
  },
  {
    id: "clean-export",
    level: "Foundations",
    title: "Clean up a messy export",
    summary: "Compare, cut, filter, correct and sort text tables with small tools in a row.",
  },
  {
    id: "streams",
    level: "Foundations",
    title: "Control input and output",
    summary: "Separate errors from results, keep both, and feed commands from files and text.",
  },
  {
    id: "your-shell",
    level: "Foundations",
    title: "Make the shell work for you",
    summary: "Variables, command substitution, patterns, aliases, PATH, history and manual pages.",
  },
  {
    id: "first-scripts",
    level: "Scripting",
    title: "Write your first scripts",
    summary: "Turn commands into scripts that take arguments, make decisions and report failure.",
  },
  {
    id: "loops-functions",
    level: "Scripting",
    title: "Repeat work with loops and functions",
    summary: "Do the same for every file, line or number, and give a task a name.",
  },
  {
    id: "data-in-bash",
    level: "Scripting",
    title: "Strings, numbers and lists",
    summary: "Take text apart without other tools, format output, and keep lists and lookup tables.",
  },
  {
    id: "robust-scripts",
    level: "Scripting",
    title: "Scripts you can trust",
    summary: "Notice failures, clean up, handle options and awkward names, find bugs and test.",
  },
  {
    id: "many-files",
    level: "Power tools",
    title: "Find and process many files",
    summary: "Select files by type, size and age, and act on thousands of them safely.",
  },
  {
    id: "regex-sed-awk",
    level: "Power tools",
    title: "Patterns, sed and awk",
    summary: "Describe text with regular expressions, edit it with sed and summarise it with awk.",
  },
  {
    id: "processes",
    level: "Power tools",
    title: "Processes and jobs",
    summary: "See what runs, stop it the right way, and keep work going in the background.",
  },
  {
    id: "users-permissions",
    level: "Administration",
    title: "Users, groups and permissions",
    summary: "Decide who can read, change and run what, and use sudo with care.",
  },
  {
    id: "storage",
    level: "Administration",
    title: "Links, archives and disk space",
    summary: "Link, pack, compress, verify and synchronise files, and free a full disk.",
  },
  {
    id: "vi",
    level: "Administration",
    title: "Survive in vi",
    summary: "Get out of the editor that is on every server, then get some work done in it.",
  },
  {
    id: "servers",
    level: "Administration",
    title: "Work on a server",
    summary: "Logs, schedules, ports, web requests, JSON and SSH: the daily work on a server.",
  },
  {
    id: "projects",
    level: "Projects",
    title: "Build it yourself",
    summary: "Complete tools from a specification: bring together everything from the course.",
  },
] as const;

export type PartId = (typeof PARTS)[number]["id"];
