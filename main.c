/*
 * Minimal main for N205 firmware
 * Outputs a message via QEMU UART (ns16550a at 0x10000000)
 * then verifies with a simple self-test.
 */

#define UART0_BASE 0x10000000

/* QEMU virt machine: ns16550a UART registers (8-bit offsets) */
#define UART_THR  0  /* Transmit Holding Register (write) */
#define UART_LSR  5  /* Line Status Register (read) */
#define UART_LSR_THRE (1 << 5)  /* Transmitter Holding Register Empty */

#define REG8(addr)  (*(volatile unsigned char *)(addr))
#define REG32(addr) (*(volatile unsigned int *)(addr))

static void uart_putc(char c)
{
    /* Wait until transmitter holding register is empty */
    while ((REG8(UART0_BASE + UART_LSR) & UART_LSR_THRE) == 0)
        ;
    REG8(UART0_BASE + UART_THR) = c;
}

static void uart_puts(const char *s)
{
    while (*s) {
        if (*s == '\n')
            uart_putc('\r');
        uart_putc(*s++);
    }
}

static int simple_test(void)
{
    volatile int a = 42;
    volatile int b = 58;
    volatile int c = a + b;

    if (c == 100)
        return 0;   /* pass */
    return -1;      /* fail */
}

int main(void)
{
    int result;

    uart_puts("\n");
    uart_puts("================================\n");
    uart_puts("  N205 Minimal Firmware\n");
    uart_puts("  Nuclei RV32IMAC (N205)\n");
    uart_puts("================================\n\n");

    uart_puts("Running self-test... ");
    result = simple_test();

    if (result == 0) {
        uart_puts("PASS\n");
    } else {
        uart_puts("FAIL\n");
        return 1;
    }

    uart_puts("\nFirmware completed. Entering idle loop.\n");

    while (1)
        __asm__ volatile ("wfi");

    return 0;
}
