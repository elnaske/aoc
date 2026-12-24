#define _GNU_SOURCE
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

// Critical observation: all IDs are three digits long + newline
#define LINE_LEN 5 // 3 digits + \n + null terminator
#define NUM_IDS 1000

inline bool contains(size_t *arr, size_t len, size_t id) {
  for (size_t i = 0; i < len; i++) {
    if (arr[i] == id)
      return true;
  }
  return false;
}

int main(int argc, char **argv) {
  if (argc != 2) {
    fprintf(stderr, "Usage: %s <file>\n", argv[0]);
    return -1;
  }

  FILE *f = fopen(argv[1], "r");
  if (!f) {
    perror("fopen");
    return -1;
  }

  // We could do counts[900] and subtract 100 from the id when we index,
  // but this is simpler and also works with the example, where the ids
  // are only two digits.
  size_t counts[NUM_IDS] = {0};
  char line_buf[LINE_LEN] = {0};

  while (fgets(line_buf, sizeof(line_buf), f)) {
    line_buf[3] = 0; // replace \n with null terminator

    uint16_t id = atoi(line_buf);

    counts[id] += 1;
  }

  fclose(f);

  // We COULD sort the counts to find the three most common IDs,
  // but that would be O(n logn).
  // Doing a linear scan three times instead is O(n), so it's "better" :))).
  size_t least_freq_ids[3] = {0}; // This assumes 0 is not a valid ID
  size_t least_freq_cnts[3] = {SIZE_MAX, SIZE_MAX, SIZE_MAX};

  for (size_t n_least = 0; n_least < 3; n_least++) {
    for (size_t id = 0; id < NUM_IDS; id++) {
      if (counts[id] > 0 && counts[id] < least_freq_cnts[n_least] &&
          !contains(least_freq_ids, 3, id)) {
        least_freq_ids[n_least] = id;
        least_freq_cnts[n_least] = counts[id];
      }
    }
  }

  size_t res = 1;
  for (size_t i = 0; i < 3; i++) {
    res *= least_freq_ids[i];
  }

  printf("%ld\n", res);

  return 0;
}
