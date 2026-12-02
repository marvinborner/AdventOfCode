from collections import Counter

waypoints = "roygbv"


def part1(program):
    position = 0
    for instruction in program:
        step = waypoints.index(instruction)
        offset = position % len(waypoints)
        position += (step - offset) % 6 or 6
    return position


def part2(program):
    maxDistance = 6 * len(program)
    difference = 0
    for instruction in program:
        step = waypoints.index(instruction)
        offset = step % len(waypoints)
        difference = max(difference, offset)
    return maxDistance - difference


program = list(open("input").read().strip())
print(part1(program))
print(part2(program))
