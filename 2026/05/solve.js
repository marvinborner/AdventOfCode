const fs = require("fs");
const buttons = fs
  .readFileSync("input", "utf8")
  .trim()
  .split(" ")
  .map((button) => button.slice(1, -1));

const press = (current) => (button) => {
  if (!Number.isNaN(+button)) return +`${current}${button}`;
  else if (button[0] === "*") return current * +button.slice(1);
  else if (button[0] === "/") return Math.floor(current / +button.slice(1));
  else if (button.indexOf("->") > 0)
    return +`${current}`.replaceAll(...button.split("->"));
  else if (button === "oct") return +current.toString(8);
  else if (button === "bksp") return Math.floor(current / 10);
  throw Error(`invalid ${button} operation on ${current}`);
};

const bfs = (safety) => {
  const todo = buttons.map((button) => [button, 0, 0]);
  const reachable = new Set([0]);

  for (let head = 0; head < todo.length; head++) {
    const [button, display, depth] = todo[head];
    const updatedDisplay = press(display)(button);
    if (safety({ depth, updatedDisplay }) || reachable.has(updatedDisplay))
      continue;
    reachable.add(updatedDisplay);

    for (const neighbor of buttons)
      todo.push([neighbor, updatedDisplay, depth + 1]);
  }
  return [...reachable].reduce((acc, cur) => acc + cur, 0);
};

console.log(bfs(({ depth }) => depth === 3));
console.log(bfs(({ updatedDisplay }) => updatedDisplay.toString().length > 4));
