/*
 *  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
 *
 *  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 */

#include <fcntl.h>
#include <poll.h>
#include <stdbool.h>
#include <stdint.h>
#include <termios.h>
#include <unistd.h>

static struct termios termios_original;
static int wakeup_fd[2] = {-1, -1};

void terminal_initialize(void) {
    // Initialization code here

    int flags;

    if (pipe(wakeup_fd) != 0) {
        wakeup_fd[0] = -1;
        wakeup_fd[1] = -1;

        return;
    }

    flags = fcntl(wakeup_fd[0], F_GETFL, 0);
    fcntl(wakeup_fd[0], F_SETFL, flags | O_NONBLOCK);
    flags = fcntl(wakeup_fd[0], F_GETFD, 0);
    fcntl(wakeup_fd[0], F_SETFD, flags | FD_CLOEXEC);

    flags = fcntl(wakeup_fd[1], F_GETFL, 0);
    fcntl(wakeup_fd[1], F_SETFL, flags | O_NONBLOCK);
    flags = fcntl(wakeup_fd[1], F_GETFD, 0);
    fcntl(wakeup_fd[1], F_SETFD, flags | FD_CLOEXEC);

    if (!isatty(STDIN_FILENO)) {
        return;
    }

    if (tcgetattr(STDIN_FILENO, &termios_original) != 0) {
        return;
    }

    struct termios termios_new = termios_original;

    termios_new.c_iflag &=
      ~(ICRNL | INLCR | IGNCR | IXON | IXANY | ISTRIP | IGNBRK | BRKINT | PARMRK);
    termios_new.c_lflag &=
      ~(ICANON | ECHO | ECHOE | ECHOK | ECHONL | ISIG | IEXTEN);
    termios_new.c_cflag &= ~(CSIZE | PARENB);
    termios_new.c_cflag |= CS8;
    termios_new.c_cc[VMIN]  = 0;
    termios_new.c_cc[VTIME] = 0;

    tcsetattr(STDIN_FILENO, TCSAFLUSH, &termios_new);
}

void terminal_finalize(void) {
    // Finalization code here

    close(wakeup_fd[0]);
    wakeup_fd[0] = -1;
    close(wakeup_fd[1]);
    wakeup_fd[1] = -1;

    if (isatty(STDIN_FILENO)) {
        tcsetattr(STDIN_FILENO, TCSAFLUSH, &termios_original);
    }
}

void terminal_shutdown(void) {
   const uint8_t byte = 1;
   write(wakeup_fd[1], &byte, 1);
}

void terminal_input_poll(uint8_t *code, bool *timeout, bool *shutdown)
{
    struct pollfd fds[2] = {0};

    *timeout = false;
    *shutdown = false;

    fds[0].fd = STDIN_FILENO;
    fds[0].events = POLLIN;
    fds[1].fd = wakeup_fd[0];
    fds[1].events = POLLIN;

    poll(fds, 2, -1);

    if (fds[1].revents & POLLIN) {
        // Handle wakeup_fd input

        *shutdown = true;
    }

    if (fds[0].revents & POLLIN) {
        // Handle input from STDIN

        read(STDIN_FILENO, code, 1);

        poll(fds, 1, 50);

        if (!(fds[0].revents & POLLIN)) {
            *timeout = true;
        }
    }
}