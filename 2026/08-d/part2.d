import std.stdio;
import std.algorithm;
import std.file;
import std.conv;
import std.string;

// This solution is based on https://github.com/JarroVGIT/aoc-rust-2026/blob/main/src/bin/08.rs
// Thank you, JarroVGIT, I couldn't have figured this out on my own.

ulong totalLenAtStepN(string seed, ulong n) {
    return seed.length + (n * (n + 1)) / 2;
}

void main() {
    string input = readText("input.txt");
    string[3] lines = input.splitLines;

    string seed = lines[0].split(" ")[1];
    ulong pwStart = to!ulong(lines[1].split(" ")[2]) - 1 + 100_000_000_000_000; // No brute-force here lol
    ulong pwLen = to!ulong(lines[2].split(" ")[2]);

    ulong pwEnd = pwStart + pwLen; // Not inclusive

    string pw = "";

    // Backtrack from each index to find the original character in seed and
    // construct the password
    for (ulong i = pwStart; i < pwEnd; i++) {
	ulong prevIdx = i;

	// Find where character i was copied from recursively (iteratively) until
	// we find the original in seed.
	while (prevIdx >= seed.length) {
	    // Find the step that produced this character
	    ulong n = 1;
	    for (; prevIdx >= totalLenAtStepN(seed, n); n++) {}

	    ulong charsAddedAtStepN = n;
	    
	    ulong totalLenBeforeStepN = totalLenAtStepN(seed, n) - charsAddedAtStepN;
	    // Get the character's index in the sequence added by step N
	    ulong nthSeqIdx = prevIdx - totalLenBeforeStepN;
	    // Characters are reversed before they're appended, so reverse the reversal
	    ulong nthSeqIdxRev = (charsAddedAtStepN - 1) - nthSeqIdx;
	    prevIdx = charsAddedAtStepN + nthSeqIdxRev - 1;
	}

	pw ~= seed[prevIdx];
    }

    writeln(pw);
}

