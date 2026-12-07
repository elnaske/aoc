type coord = int * int

type location = 
    | At of coord
    | From of (string * coord)
    | Between of (string * string)

let parse_coord s =
    match String.split_on_char ',' s with
    | x :: y :: _ -> (int_of_string x, int_of_string y)
    | _ -> failwith "Invalid input"

let parse_location line =
    let tokens = String.split_on_char ' ' line in

    let point, rem = 
        match tokens with
        | h :: t -> (h, t)
        | [] -> failwith "No tokens :(" in

    (* Skipping "is" *)
    let rem = List.tl rem in

    let loc = 
        match List.hd rem with
        | "at" -> At (parse_coord (List.nth rem 1))
        | "between" -> Between (List.nth rem 1, List.nth rem 3)
        | _ -> From (List.hd (List.rev rem), parse_coord (List.hd rem)) in

    (point, loc)

let rec fill_table table lines =
    if List.length lines > 0 then
        let k, v = List.hd lines in
        let _ = Hashtbl.add table k v in
        fill_table table (List.tl lines)

let main =
    let input = String.trim (In_channel.with_open_text "input.txt" In_channel.input_all) in
    let lines = String.split_on_char '\n' input in
    let parsed = List.map parse_location lines in

    let locations = Hashtbl.create (List.length lines) in
    let _ = fill_table locations parsed in


    let rec locate loc =
        match Hashtbl.find locations loc with
        | At (x, y) -> (x, y)
        | From (other, (x, y)) ->
                let x1, y1 = locate other in
                (x + x1, y + y1)
        | Between (a, b) ->
                let xa, ya = locate a in
                let xb, yb = locate b in
                ((xa + xb) / 2, (ya + yb) / 2) in

    let x, y = locate "SHOVEL" in
    let res = string_of_int x ^ "," ^ string_of_int y in

    print_endline res
