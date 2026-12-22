// ALU testbench. Run with: make sim M=alu
#include <cstdint>
#include <cstdio>

#include "Valu.h"
#include "verilated.h"
#include "verilated_vcd_c.h"

// Must match rtl/core/alu_pkg.sv
enum Op { ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU };

struct Test {
    const char *name;
    Op op;
    uint32_t a, b, expected;
};

static const Test tests[] = {
    // name              op   a           b           expected
    {"add small",        ADD, 2,          3,          5},
    {"add wraps",        ADD, 0xFFFFFFFF, 1,          0},
    {"sub small",        SUB, 9,          4,          5},
    {"sub goes negative", SUB, 0,         1,          0xFFFFFFFF},
    // TODO: add tests for each operation as you write it. Work out the expected
    // value by hand, and try edge cases: 0, 0xFFFFFFFF, 0x80000000, shift by 31.
    {"sll 1",    SLL,  1,          1,  2},
    {"sll 31",   SLL,  1,          31, 0x80000000},
    {"srl 32",   SRL,  8,          32, 8},
    {"sra neg",  SRA,  0x80000000, 4,  0xF8000000},
    {"slt neg",  SLT,  0xFFFFFFFF, 1,  1},
    {"sltu big", SLTU, 0xFFFFFFFF, 1,  0},
};

int main() {
    Verilated::traceEverOn(true);
    Valu dut;
    VerilatedVcdC waves;
    dut.trace(&waves, 9);
    waves.open("waves.vcd");

    int failures = 0;
    uint64_t time = 0;

    for (const Test &t : tests) {
        dut.op = t.op;
        dut.a = t.a;
        dut.b = t.b;
        dut.eval();  // no clock, so one eval() settles the output
        waves.dump(time);
        time += 10;

        if (dut.result != t.expected) {
            printf("  wrong: %-18s a=%08x b=%08x got=%08x expected=%08x\n",
                   t.name, t.a, t.b, (uint32_t)dut.result, t.expected);
            failures++;
        }
    }

    waves.dump(time);  // keeps the last test visible in GTKWave
    waves.close();
    printf("%d of %d tests failed\n", failures, (int)(sizeof(tests) / sizeof(tests[0])));
    return failures ? 1 : 0;
}
