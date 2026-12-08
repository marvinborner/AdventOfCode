import math

seed, start, length = [
    line.strip().split(" ")[-1] for line in open("input").readlines()
]
start, length = int(start), int(length)

# Mitternachtsformel!!
steps = (
    math.floor((math.sqrt(1 + 8 * (start + length - len(seed))) - 1) / 2) + 1
)

part1 = seed
for step in range(steps * 10):
    part1 += part1[step : step * 2 + 1][::-1]
print(part1[start - 1 : start + length - 1])

# ---


def block(index):
    return math.floor((1 + math.sqrt(1 + 8 * (index - len(seed)))) / 2)


def block_start(block):
    return len(seed) + (block * (block - 1)) / 2


def block_offset(index):
    return index - block_start(block(index))


def origin(index):
    while index >= len(seed):
        index = 2 * block(index) - 2 - block_offset(index)
    return index


part2 = ""
offset = 100000000000000
for index in range(start + offset - 1, start + offset + length - 1):
    part2 += seed[math.floor(origin(index))]
print(part2)
