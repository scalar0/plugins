#ifndef LABEL_H
#define LABEL_H

#include <stddef.h>

typedef struct Label Label;

enum {
    LABEL_OK = 0,
    LABEL_INVALID = 1,
    LABEL_TOO_SMALL = 2,
};

/*
 * Copy a NUL-terminated UTF-8 string into a new label.
 * An empty string is valid.
 * Return NULL if text is null or its bytes before the terminator are invalid UTF-8.
 * A non-null text must give readable, unchanged bytes through the terminator in one allocation.
 * The byte count including the terminator must fit in PTRDIFF_MAX.
 * The caller can change or release text after this call returns.
 */
Label *label_new(const char *text);

/*
 * Copy the text and its NUL terminator into out.
 * Return LABEL_INVALID if label or out is null.
 * Otherwise, return LABEL_TOO_SMALL if capacity is smaller than the byte count including the terminator.
 * On error, leave out unchanged.
 * On success, write only the text and its terminator and return LABEL_OK.
 * A non-null label must remain live for the call and come from label_new.
 * A non-null out must provide capacity writable bytes that do not overlap the label's storage.
 */
int label_read(const Label *label, char *out, size_t capacity);

/*
 * Release a label from label_new exactly once after its last use.
 * If label is null, return.
 */
void label_free(Label *label);

#endif
