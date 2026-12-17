const startup = document.getElementById('startup');
const retry = startup.querySelector('button');
retry.addEventListener('click', () => location.reload());
const timeout = setTimeout(() => {
  document.getElementById('message').textContent =
    'يستغرق فتح التطبيق وقتًا أطول من المعتاد. تحقّق من الاتصال بالإنترنت.';
  retry.hidden = false;
}, 35000);
window.addEventListener('flutter-first-frame', () => {
  clearTimeout(timeout);
  startup.remove();
}, { once: true });
