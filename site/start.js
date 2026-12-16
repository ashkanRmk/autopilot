const buttons = document.querySelectorAll('.switch button');
const install = document.querySelector('#install');
const claude = install.textContent;
const codex = `codex plugin marketplace add ashkanRmk/autopilot
codex plugin add engineering-autopilot@engineering-autopilot`;

buttons.forEach((button, index) => {
  button.onclick = () => {
    buttons.forEach(item => item.setAttribute('aria-pressed', String(item === button)));
    install.textContent = index ? codex : claude;
    const command = index ? '$autopilot' : '/autopilot';
    document.querySelector('#command').textContent = command;
    document.querySelector('.status').textContent = command + ' status';
    document.querySelector('.resume').textContent = command + ' resume';
    document.querySelectorAll('.copy').forEach(item => item.textContent = 'Copy');
  };
});

for (const button of document.querySelectorAll('.copy')) {
  button.onclick = async () => {
    const block = button.nextElementSibling;
    try {
      await navigator.clipboard.writeText(block.textContent);
      button.textContent = 'Copied ✓';
    } catch {
      window.getSelection().selectAllChildren(block);
      button.textContent = 'Copy manually';
    }
    setTimeout(() => button.textContent = 'Copy', 2200);
  };
}
