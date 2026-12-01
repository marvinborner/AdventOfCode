from collections import Counter
from functools import reduce

res = reduce(
    lambda n, acc: n * acc,
    map(lambda x: int(x[0]), Counter(open("input").readlines()).most_common(3)),
)
print(res)

res = reduce(
    lambda n, acc: n * acc,
    map(
        lambda x: int(x[0]),
        Counter(open("input").readlines()).most_common()[: -3 - 1 : -1],
    ),
)
print(res)
