# returns.py PROGRAM.spv...: each function kept apart that returns a structure hands it over by a parameter instead, as
# NVIDIA's Vulkan driver writes what a function returns over what one returned before, which is still read
import struct, sys
VOID, STRUCT, POINTER, SIGNATURE, FUNCTION, PARAMETER, CALL = 19, 30, 32, 33, 54, 55, 57  # Opcodes
VARIABLE, LOAD, STORE, LABEL, RETURN, RETURN_VALUE = 59, 61, 62, 248, 253, 254
DONT_INLINE, LOCAL = 2, 7  # A function's control, a variable's storage
def lines(words):  # Each instruction's opcode and operands, past the header
    at = 5
    while at < len(words):
        yield words[at] & 0xFFFF, words[at + 1:at + (words[at] >> 16)]
        at += words[at] >> 16
def handed(words):
    program, bound = [*lines(words)], words[3]
    def new():
        nonlocal bound
        bound += 1
        return bound - 1
    structs = {given[0] for op, given in program if op == STRUCT}
    void = next(given[0] for op, given in program if op == VOID)
    pointers = {given[2]: given[0] for op, given in program if op == POINTER and given[1] == LOCAL}
    signatures = {given[0]: given[2:] for op, given in program if op == SIGNATURE}
    kept = {given[1]: (given[0], signatures[given[3]]) for op, given in program
        if op == FUNCTION and given[2] & DONT_INLINE and given[0] in structs}  # Its structure and its parameters' types
    types, made = [], {}
    for returned, parameters in kept.values():
        if returned not in pointers:
            pointers[returned] = new()
            types.append((POINTER, (pointers[returned], LOCAL, returned)))
        if (key := (returned, parameters)) not in made:
            made[key] = new()
            types.append((SIGNATURE, (made[key], void, *parameters, pointers[returned])))
    out, first, inside, start = [], True, None, None
    for op, given in program:
        if op == FUNCTION:
            if first: out += types
            first, inside, start = False, kept.get(given[1]), None
            if inside: place, given = new(), (void, given[1], given[2], made[inside])
        elif op == LABEL and start is None:
            if inside: out.append((PARAMETER, (pointers[inside[0]], place)))
            start = len(out) + 1  # Where its variables stand
        elif op == RETURN_VALUE and inside:
            out.append((STORE, (place, *given)))
            op, given = RETURN, ()
        elif op == CALL and given[2] in kept:
            result, variable = given[1], new()
            out.insert(start, (VARIABLE, (pointers[given[0]], variable, LOCAL)))
            out.append((CALL, (void, new(), *given[2:], variable)))
            op, given = LOAD, (given[0], result, variable)
        out.append((op, given))
    return [*words[:3], bound, words[4], *(word for op, given in out
        for word in (len(given) + 1 << 16 | op, *given))]
for path in sys.argv[1:]:
    with open(path, 'rb') as file: data = file.read()
    words = handed(struct.unpack(f'<{len(data) // 4}I', data))
    with open(path, 'wb') as file: file.write(struct.pack(f'<{len(words)}I', *words))
