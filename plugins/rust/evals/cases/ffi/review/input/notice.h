#ifndef NOTICE_H
#define NOTICE_H

typedef struct NoticeHandle NoticeHandle;

/* Each call is synchronous. */

/*
 * Register a notice with a borrowed, read-only NUL-terminated label.
 * On success, the caller keeps label readable and unchanged until notice_unregister returns.
 * On failure, return null and use label only during this call.
 */
NoticeHandle *notice_register(const char *label);

/* Write a notice from a live registration. */
void notice_write(const NoticeHandle *handle);

/*
 * Release a live registration after its last use.
 * This call can read its registered label before it returns.
 */
void notice_unregister(NoticeHandle *handle);

/* Write a NUL-terminated label during this call only. */
void notice_write_once(const char *label);

#endif
