// Feedback: on exercise pages a thumb (and optional comment) after solving, and
// on all pages with content "Something wrong or confusing?".
import "./feedback-form.css";
import { FEEDBACK_LIMITS, type Feedback } from "../feedback/feedback.ts";
import { device } from "./usage-report.ts";

export const FEEDBACK_URL = "/api/feedback";

/** What is sent along with every message. */
export interface FeedbackContext {
  hints: number;
  lastCheck: string;
}

async function send(data: Feedback & { website?: string }): Promise<boolean> {
  try {
    const r = await fetch(FEEDBACK_URL, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(data),
    });
    return r.ok;
  } catch {
    return false;
  }
}

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

const showResult = (statusId: string, ok: boolean) => {
  $(statusId).textContent = ok ? "Thanks! Your feedback was sent." : "Sorry, that didn't work. Please try again later.";
};

/** The form "Something wrong or confusing?" of an exercise ("look-around") or a document ("commands/grep"). */
export function setUpReport(page: string, context?: () => FeedbackContext) {
  setUpForm("report-form", "report-text", async (comment, website) => {
    const ok = await send({ ...about(page, context), kind: "problem", comment, website });
    showResult("report-status", ok);
    return ok;
  });
}

function about(page: string, context?: () => FeedbackContext) {
  const { hints, lastCheck } = context?.() ?? {};
  return { challenge: page, hints, lastCheck: lastCheck?.slice(0, FEEDBACK_LIMITS.lastCheck) || undefined, device: device() };
}

export function setUpFeedback(challenge: string, context: () => FeedbackContext) {
  setUpReport(challenge, context);

  // After solving: one tap sends the rating; a comment can follow.
  let rating: Feedback["rating"];
  const thumbs = [...document.querySelectorAll<HTMLButtonElement>("#rate [data-rating]")];
  for (const thumb of thumbs) {
    thumb.addEventListener("click", async () => {
      rating = thumb.dataset.rating as Feedback["rating"];
      for (const t of thumbs) {
        t.setAttribute("aria-pressed", String(t === thumb));
        t.disabled = true;
      }
      $("rate-form").hidden = false;
      showResult("rate-status", await send({ ...about(challenge, context), kind: "rating", rating }));
    });
  }
  setUpForm("rate-form", "rate-comment", async (comment, website) => {
    const ok = await send({ ...about(challenge, context), kind: "comment", rating, comment, website });
    showResult("rate-status", ok);
    return ok;
  });
}

function setUpForm(formId: string, textId: string, submit: (comment: string, website: string) => Promise<boolean>) {
  const form = $<HTMLFormElement>(formId);
  const text = $<HTMLTextAreaElement>(textId);
  text.maxLength = FEEDBACK_LIMITS.comment;
  form.addEventListener("submit", async (e) => {
    e.preventDefault();
    if (text.value.trim() === "") return;
    const button = form.querySelector<HTMLButtonElement>("button[type=submit]")!;
    button.disabled = true;
    const website = form.querySelector<HTMLInputElement>("input[name=website]")?.value ?? "";
    if (await submit(text.value, website)) form.hidden = true;
    else button.disabled = false;
  });
}
