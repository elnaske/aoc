import std.stdio;
import std.algorithm;
import std.file;
import std.conv;
import std.string;

void main() {
    string input = readText("input.txt");
    string[3] lines = input.splitLines;

    string seed = lines[0].split(" ")[1];
    uint pwStart = to!uint(lines[1].split(" ")[2]) - 1; // Original is 1-indexed
    uint pwLen = to!uint(lines[2].split(" ")[2]);

    uint pwEnd = pwStart + pwLen; // Not inclusive

    uint currIdx = 0;
    uint currLen = 1;
    string pw = seed;

    while (currLen < pwEnd) {
	pw ~= pw[currIdx .. currIdx+currLen].dup.reverse;

	currIdx += 1;
	currLen += 1;
    }

    writeln(pw[pwStart .. pwEnd]);
}

