(* Splitting the input string into a nested list of start-end pairs of ints,
   e.g. [[11,22], [95-115], ...]*)
let parse_input input = 
    let split_ranges x = String.split_on_char ',' x in
    let parse_range x = List.map int_of_string (String.split_on_char '-' x) in
    List.map parse_range (split_ranges input)

(* Getting a range of integers from i to j (inclusive).
   Adapted from https://stackoverflow.com/questions/243864/what-is-the-ocaml-idiom-equivalent-to-pythons-range-function *)
let expand_range pair = 
    let range i j = 
        let rec aux n acc = 
            if n < i then acc else aux (n-1) (n :: acc)
        in aux j [] in
    range (List.nth pair 0) (List.nth pair 1)

(* An ID is valid if it consists of some sequence of digits repeated twice.
   This means we can check if the first half of a number's digits are the same as the second half.
   We can also immediately rule out any number with an odd number of digits. *)
let is_valid id = 
    let rec count_digits id = if id < 10 then 1 else 1 + count_digits (id / 10) in
    let num_digits = count_digits id in

    if (num_digits mod 2 = 0)
        then 
            let rec pow x n = if n = 0 then 1 else x * pow x (n-1) in
            let x = pow 10 (num_digits / 2) in
            id / x = id mod x
        else
            false

(* This is essentially a brute force approach where we construct a list of
   all IDs from the ranges we're given, and check each one to see if it's valid. *)
let main = 
    let raw_input = String.trim (In_channel.with_open_text "input.txt" In_channel.input_all) in

    let ranges = parse_input raw_input in
    let ids = List.concat_map expand_range ranges in
    let valid_ids = List.filter is_valid ids in
    let res = List.fold_left (+) 0 valid_ids in

    print_endline (string_of_int res)
