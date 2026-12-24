In uart.c, line 24 uses a while loop check for uart_status unfinish and UART_STATUS_TX_READY, so the core keep polling until the UART transmit FIFO have available space.

Line 26 uses mmio_write32 to write one character to base address plus txdata space.

Since the UART devider divider = 67, transmitting one character takes 670 cycles. However, the core continues executing instructions while waiting.

When divider = 8 sending ten character, UART waiting time = 10 * 80 = 800
Other time = 41658 - 800 = 40858

When divider = 67, UART waiting time = 10 * 670 = 6700
Cycle = UART waiting time + Other time = 6700 + 40858 = 47558

Therefore, I predict that the core will wait for 0 hardware stall cycles, and cycles will be equal to instret about 47558 cycle.