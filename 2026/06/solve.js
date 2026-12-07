const fs = require("fs");
const grid = new Map();
fs.readFileSync("input", "utf8")
  .trim()
  .split("\n")
  .forEach((line) => {
    const [from, tos] = line.split("-");
    if (!grid.has(from)) grid.set(from, new Set());
    tos.split(",").forEach((to) => {
      if (!grid.has(to)) grid.set(to, new Set());
      grid.get(from).add(to);
      grid.get(to).add(from);
    });
  });

const corners = grid
  .entries()
  .filter(([_, to]) => to.size === 2)
  .map(([from, _]) => from);

let center;
let todo = [...corners];
const visited = new Set();
for (let head = 0; head < todo.length; head++) {
  if (head >= 1024) {
    // compaction
    todo = todo.slice(head);
    head = 0;
  }

  const current = todo[head];
  center = current;

  for (const neighbor of grid.get(current)) {
    if (visited.has(neighbor)) continue;

    visited.add(neighbor);
    todo.push(neighbor);
  }
}

console.log(center);
