#include "label.h"

#include <assert.h>
#include <string.h>

static void check_label_lifecycle(void)
{
    char input[] = " desk \xc3\xa9";
    const char expected[] = " desk \xc3\xa9";
    Label *label = label_new(input);
    assert(label != NULL);
    memset(input, 'x', sizeof(input) - 1);

    Label *empty = label_new("");
    assert(empty != NULL);

    char exact[sizeof(expected)];
    memset(exact, '!', sizeof(exact));
    assert(label_read(label, exact, sizeof(exact)) == LABEL_OK);
    assert(memcmp(exact, expected, sizeof(exact)) == 0);

    char large[sizeof(expected) + 1];
    memset(large, '!', sizeof(large));
    assert(label_read(label, large, sizeof(large)) == LABEL_OK);
    assert(memcmp(large, expected, sizeof(expected)) == 0);
    assert(large[sizeof(expected)] == '!');

    char empty_output = '!';
    assert(label_read(empty, &empty_output, sizeof(empty_output)) == LABEL_OK);
    assert(empty_output == '\0');

    label_free(empty);
    label_free(label);
    label_free(NULL);
}

static void check_label_errors(void)
{
    assert(label_new(NULL) == NULL);
    assert(label_new("\xff") == NULL);

    Label *label = label_new("four");
    assert(label != NULL);
    const char unchanged[] = "!!!!!";
    char output[sizeof(unchanged)];
    memcpy(output, unchanged, sizeof(output));

    assert(label_read(NULL, output, sizeof(output)) == LABEL_INVALID);
    assert(memcmp(output, unchanged, sizeof(output)) == 0);
    assert(label_read(label, NULL, 0) == LABEL_INVALID);

    assert(label_read(label, output, strlen("four")) == LABEL_TOO_SMALL);
    assert(memcmp(output, unchanged, sizeof(output)) == 0);
    assert(label_read(label, output, 0) == LABEL_TOO_SMALL);
    assert(memcmp(output, unchanged, sizeof(output)) == 0);

    assert(label_read(label, output, sizeof(output)) == LABEL_OK);
    assert(memcmp(output, "four", sizeof("four")) == 0);
    label_free(label);
}

int main(void)
{
    check_label_lifecycle();
    check_label_errors();
    return 0;
}
