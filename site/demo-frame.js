// Runs the demo inside the phone on wide screens. On small screens the link
// opens it full screen, where it fits better than in a frame.
const phone = document.getElementById('phone');
const start = document.getElementById('start');
const wide = matchMedia('(min-width: 900px)');

function startDemo() {
  if (phone.classList.contains('loading')) return;
  phone.classList.add('loading');
  start.firstElementChild.textContent = 'Loading the demo…';
  const frame = document.createElement('iframe');
  frame.src = 'demo/';
  frame.title = 'Live demo of the Lajur app';
  phone.querySelector('.screen').append(frame);
  frame.contentWindow.addEventListener('flutter-first-frame', show);
  frame.addEventListener('load', () => {
    frame.contentWindow.addEventListener('flutter-first-frame', show);
  });
  function show() {
    phone.classList.add('running');
  }
}

start.addEventListener('click', (event) => {
  if (!wide.matches) return;
  event.preventDefault();
  startDemo();
});

addEventListener('load', () => {
  if (wide.matches && !navigator.connection?.saveData) startDemo();
});
