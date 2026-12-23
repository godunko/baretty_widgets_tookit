//
//  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
//
//  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//

#include <fcntl.h>
#include <poll.h>
#include <stdbool.h>
#include <stdint.h>
#include <termios.h>
#include <unistd.h>

static struct termios termios_original;
static int wakeup_fd[2] = {-1, -1};
static const uint8_t * volatile output_buffer;
static volatile size_t output_length;
static bool output_pending;

void terminal_initialize(void) {
    int flags;

    //  Create a pipe for waking up the terminal input/output poll loop.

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

    //  Set the terminal output to non-blocking mode.

    flags = fcntl(STDOUT_FILENO, F_GETFL, 0);
    fcntl(STDOUT_FILENO, F_SETFL, flags | O_NONBLOCK);

    //  Backup terminal discipline settings, and reset terminal discipline
    //  settings to raw mode if the standard input is a terminal.

    if (!isatty(STDIN_FILENO)) {
        return;
    }

    if (tcgetattr(STDIN_FILENO, &termios_original) != 0) {
        return;
    }

    struct termios termios_new = termios_original;

    //  Reset terminal discipline to raw mode. Note, both input and output
    //  streams will be affected.
    cfmakeraw(&termios_new);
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

void terminal_output(const uint8_t *buffer, size_t length) {
    const uint8_t byte = 2;

    output_buffer = buffer;
    output_length = length;
    write(wakeup_fd[1], &byte, 1);
}

void terminal_io_poll(uint8_t *code, bool *has_code, bool *timeout,
                      bool *shutdown, bool *output_finished)
{
    struct pollfd fds[3] = {0};

    *has_code = false;
    *timeout = false;
    *shutdown = false;
    *output_finished = false;

    fds[0].fd = STDIN_FILENO;
    fds[0].events = POLLIN;
    fds[1].fd = wakeup_fd[0];
    fds[1].events = POLLIN;
    fds[2].fd = STDOUT_FILENO;
    fds[2].events = POLLOUT;

    poll(fds, output_pending ? 3 : 2, -1);

    if (fds[1].revents & POLLIN) {
        //  Handle wakeup events

        uint8_t bytes[1];
        read(wakeup_fd[0], bytes, 1);

        if (bytes[0] == 1) {
            *shutdown = true;

        } else if (bytes[0] == 2) {
            output_pending = true;
        }
    }

    if (fds[0].revents & POLLIN) {
        //  Handle input from STDIN

        *has_code = read(STDIN_FILENO, code, 1) == 1;

        if (*has_code) {
            poll(fds, 1, 50);

            if (!(fds[0].revents & POLLIN)) {
                *timeout = true;
            }
        }
    }

    if (output_pending && fds[2].revents & POLLOUT) {
        //  Handle output to STDOUT

        write(STDOUT_FILENO, output_buffer, output_length);

        output_pending = false;
        *output_finished = true;
    }
}
