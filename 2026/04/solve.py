def bruteforce_instructions(barcode):
    for n in range(1, len(barcode) + 1):
        alright = True
        for i in range(n):
            if len(set(barcode[i::n]) - {"?"}) > 1:
                alright = False
                break
        if alright:
            return n
    return -1


part1 = 0
barcodes = [barcode.strip() for barcode in open("input").readlines()]
for barcode in barcodes:
    part1 += bruteforce_instructions(barcode)
print(part1)

barcode = "".join(barcodes)
part2 = bruteforce_instructions(barcode)
print(part2)
