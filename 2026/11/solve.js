const fs = require("fs");
const lines = fs
  .readFileSync("input", "utf8")
  .trim()
  .split("\n")
  .map((line) => line.split(" = ")[1].split(" if "));

let acc = 2026;
for (const [instruction, ...condition] of lines) {
  if (condition.length > 0 && !eval(condition[0])) continue;
  acc = eval(instruction);
}
console.log(acc);
