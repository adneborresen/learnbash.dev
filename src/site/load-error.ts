/** Shows on the terminal's loading screen that something couldn't be loaded, with a button to try again. */
export function showLoadError(message = "Linux couldn't be loaded. Check your connection and try again."): void {
  document.getElementById("loading-text")!.textContent = message;
  document.getElementById("loading-progress")!.hidden = true;
  const retry = document.getElementById("retry")!;
  retry.hidden = false;
  retry.addEventListener("click", () => location.reload());
}
